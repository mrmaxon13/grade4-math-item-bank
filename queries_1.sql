-- =====================================================================
-- Grade 4 Math Item Bank: example queries
-- =====================================================================
SET search_path = itembank, public;

-- 1. Browse the bank: every item with alignment, stats and quality flags
SELECT public_id, standard_code, item_type, dok, status, n_responses, p_value, discrimination, flags
FROM item_bank
ORDER BY public_id;

-- 2. Find approved fraction items at DOK 2 or higher
SELECT public_id, standard_code, dok, stem_preview
FROM item_bank
WHERE domain = '4.NF' AND status = 'approved' AND dok >= 2;

-- 3. Full-text search on question wording
SELECT public_id, stem
FROM items
WHERE to_tsvector('english', stem) @@ plainto_tsquery('english', 'rectangle perimeter');

-- 4. Items that need attention (statistically flagged)
SELECT public_id, p_value, discrimination, flags
FROM item_bank
WHERE cardinality(flags) > 0;

-- 5. Distractor analysis for one item: which misconceptions are students showing?
SELECT label, text, is_correct, misconception, times_chosen, choice_rate, mean_score_of_choosers
FROM distractor_analysis
WHERE item_id = (SELECT id FROM items WHERE public_id = 'M4-NBT-00001')
ORDER BY label;

-- 6. Most common misconceptions across the whole bank
SELECT m.code, m.description, count(*) AS times_shown
FROM responses r
JOIN item_options o   ON o.id = r.chosen_option_id
JOIN misconceptions m ON m.id = o.misconception_id
GROUP BY m.code, m.description
ORDER BY times_shown DESC;

-- 7. Coverage: how many approved items exist for each standard (gaps show up as 0)
SELECT s.code, s.description, count(i.id) FILTER (WHERE i.status = 'approved') AS approved_items
FROM standards s
LEFT JOIN items i ON i.standard_code = s.code
GROUP BY s.code, s.description
ORDER BY s.code;

-- 8. Assemble a quiz: up to 2 approved, unflagged items per standard in 4.NF and 4.NBT,
--    preferring items with good discrimination
WITH ranked AS (
    SELECT b.*, row_number() OVER (PARTITION BY standard_code
                                   ORDER BY discrimination DESC NULLS LAST) AS rn
    FROM item_bank b
    WHERE status = 'approved' AND domain IN ('4.NF', '4.NBT') AND cardinality(flags) = 0
)
SELECT public_id, standard_code, p_value, discrimination
FROM ranked WHERE rn <= 2
ORDER BY standard_code;

-- 9. One student's diagnostic report: what they missed and why
SELECT i.public_id, i.standard_code, r.is_correct, m.description AS likely_misconception
FROM responses r
JOIN items i ON i.id = r.item_id
LEFT JOIN item_options o   ON o.id = r.chosen_option_id
LEFT JOIN misconceptions m ON m.id = o.misconception_id
WHERE r.student_id = (SELECT id FROM students WHERE external_ref = 'S0001')
ORDER BY i.public_id;

-- 10. Version history: edit an approved item and watch it go back to review
UPDATE items SET stem = 'What is the product of 23 and 14?'
WHERE public_id = 'M4-NBT-00001';

SELECT public_id, version, status FROM items WHERE public_id = 'M4-NBT-00001';
SELECT version, snapshot->>'stem' AS old_stem, changed_at
FROM item_versions WHERE item_id = (SELECT id FROM items WHERE public_id = 'M4-NBT-00001');

-- 11. The approval rule in action: this fails, because version 2 has no approving review
-- UPDATE items SET status = 'approved' WHERE public_id = 'M4-NBT-00001';
