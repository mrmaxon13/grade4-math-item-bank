-- =====================================================================
-- Grade 4 Math Item Bank: sample data
-- Standards, misconceptions, 8 sample items, reviews, one test form and
-- simulated responses from 300 students so the statistics views have data.
-- =====================================================================

BEGIN;
SET search_path = itembank, public;

-- ---------------------------------------------------------------------
-- Curriculum (Common Core Grade 4; descriptions abbreviated)
-- ---------------------------------------------------------------------
INSERT INTO domains (code, name) VALUES
 ('4.OA',  'Operations & Algebraic Thinking'),
 ('4.NBT', 'Number & Operations in Base Ten'),
 ('4.NF',  'Number & Operations: Fractions'),
 ('4.MD',  'Measurement & Data'),
 ('4.G',   'Geometry');

INSERT INTO standards (code, domain_code, cluster, description) VALUES
 ('4.OA.A.1', '4.OA', 'A', 'Interpret a multiplication equation as a comparison'),
 ('4.OA.A.3', '4.OA', 'A', 'Solve multistep word problems with whole numbers, including remainders'),
 ('4.OA.B.4', '4.OA', 'B', 'Find factor pairs; recognize multiples; prime and composite numbers to 100'),
 ('4.OA.C.5', '4.OA', 'C', 'Generate and analyze number or shape patterns that follow a rule'),
 ('4.NBT.A.2','4.NBT','A', 'Read, write and compare multi-digit whole numbers'),
 ('4.NBT.A.3','4.NBT','A', 'Round multi-digit whole numbers to any place'),
 ('4.NBT.B.4','4.NBT','B', 'Add and subtract multi-digit whole numbers using the standard algorithm'),
 ('4.NBT.B.5','4.NBT','B', 'Multiply up to 4-digit by 1-digit numbers and two 2-digit numbers'),
 ('4.NBT.B.6','4.NBT','B', 'Divide up to 4-digit dividends by 1-digit divisors, with remainders'),
 ('4.NF.A.1', '4.NF', 'A', 'Explain and generate equivalent fractions'),
 ('4.NF.A.2', '4.NF', 'A', 'Compare two fractions with different numerators and denominators'),
 ('4.NF.B.3', '4.NF', 'B', 'Add and subtract fractions with like denominators'),
 ('4.NF.B.4', '4.NF', 'B', 'Multiply a fraction by a whole number'),
 ('4.NF.C.6', '4.NF', 'C', 'Use decimal notation for fractions with denominators 10 or 100'),
 ('4.NF.C.7', '4.NF', 'C', 'Compare two decimals to hundredths'),
 ('4.MD.A.2', '4.MD', 'A', 'Solve word problems involving distance, time, volume, mass and money'),
 ('4.MD.A.3', '4.MD', 'A', 'Apply area and perimeter formulas for rectangles'),
 ('4.MD.C.5', '4.MD', 'C', 'Understand angles and angle measurement'),
 ('4.G.A.1',  '4.G',  'A', 'Draw and identify points, lines, rays, angles, perpendicular and parallel lines'),
 ('4.G.A.2',  '4.G',  'A', 'Classify two-dimensional figures by their lines and angles');

INSERT INTO misconceptions (code, domain_code, description, example) VALUES
 ('FRAC_ADD_ACROSS',      '4.NF',  'Adds numerators and adds denominators',                  '1/8 + 3/8 = 4/16'),
 ('FRAC_BIGGER_DENOM',    '4.NF',  'Thinks a larger denominator means a larger fraction',   '3/8 > 3/4'),
 ('FRAC_DIFF_DENOM_NOCMP','4.NF',  'Believes fractions with different denominators cannot be compared', NULL),
 ('DEC_LONGER_LARGER',    '4.NF',  'Thinks a decimal with more digits is larger',           '0.25 > 0.3'),
 ('WRONG_OPERATION',      NULL,    'Uses the wrong operation',                              'adds instead of multiplying'),
 ('PARTIAL_PRODUCT_PLACE','4.NBT', 'Ignores place value in partial products',                '23 x 14: 92 + 23 = 115'),
 ('MULT_DIGIT_BY_DIGIT',  '4.NBT', 'Multiplies matching digits without regrouping',          '23 x 14 -> 2x1 | 3x4 = 212'),
 ('ROUND_TRUNCATE',       '4.NBT', 'Always rounds down by dropping digits',                  '4,682 -> 4,600'),
 ('ROUND_WRONG_PLACE',    '4.NBT', 'Rounds to the wrong place value',                        '4,682 to hundreds -> 5,000'),
 ('AREA_PERIM_CONFUSE',   '4.MD',  'Confuses area and perimeter',                            '6 x 4 = 24 for perimeter'),
 ('PERIM_TWO_SIDES',      '4.MD',  'Adds only two sides when finding perimeter',            '6 + 4 = 10'),
 ('DIV_REMAINDER_IGNORED','4.NBT', 'Ignores or mishandles the remainder in division',       NULL);

INSERT INTO users (name, email, role) VALUES
 ('Ana Author',     'ana@example.org',  'author'),
 ('Rafael Reviewer','rafael@example.org','reviewer'),
 ('Item Generator Bot','generator@example.org','author');

INSERT INTO tags (name) VALUES
 ('word-problem'), ('computation'), ('visual-model'), ('money'), ('real-world'), ('vocabulary');

-- ---------------------------------------------------------------------
-- Items (inserted as drafts; they are approved after review further down)
-- ---------------------------------------------------------------------
INSERT INTO items (public_id, standard_code, item_type, dok, author_difficulty, stem,
                   correct_answer, answer_tolerance, explanation, source, generator_params, created_by)
VALUES
 ('M4-NF-00001', '4.NF.B.3', 'multiple_choice', 1, 2,
  'Maya ate 1/8 of a pizza. Her brother ate 3/8 of the same pizza. What fraction of the pizza did they eat altogether?',
  NULL, NULL,
  'The pieces are the same size (eighths), so add the numerators and keep the denominator: 1/8 + 3/8 = 4/8.',
  'human', NULL, 1),

 ('M4-NF-00002', '4.NF.A.2', 'multiple_choice', 2, 3,
  'Which statement is true?',
  NULL, NULL,
  'Both fractions have 3 parts, but fourths are bigger pieces than eighths, so 3/4 > 3/8.',
  'human', NULL, 1),

 ('M4-NBT-00001', '4.NBT.B.5', 'multiple_choice', 1, 3,
  'What is 23 × 14?',
  NULL, NULL,
  '23 × 4 = 92 and 23 × 10 = 230. Add the partial products: 92 + 230 = 322.',
  'human', NULL, 1),

 ('M4-NBT-00002', '4.NBT.A.3', 'multiple_choice', 1, 2,
  'Round 4,682 to the nearest hundred.',
  NULL, NULL,
  'Look at the tens digit, 8. Because 8 is 5 or more, round the hundreds up: 4,682 → 4,700.',
  'human', NULL, 1),

 ('M4-MD-00001', '4.MD.A.3', 'multiple_choice', 2, 2,
  'A garden is shaped like a rectangle. It is 6 meters long and 4 meters wide. What is the perimeter of the garden?',
  NULL, NULL,
  'Perimeter is the distance around: 6 + 4 + 6 + 4 = 20 meters.',
  'human', NULL, 1),

 ('M4-NF-00003', '4.NF.C.7', 'multiple_choice', 2, 3,
  'Which decimal is the greatest?',
  NULL, NULL,
  'Compare tenths first: 0.3 has 3 tenths, which is more than 0.25 (2 tenths), 0.205 (2 tenths) and 0.09 (0 tenths).',
  'human', NULL, 1),

 ('M4-NBT-00003', '4.NBT.B.6', 'numeric_entry', 2, 3,
  'A baker packs 156 muffins into boxes. Each box holds 6 muffins. How many boxes does the baker fill?',
  '26', 0,
  '156 ÷ 6 = 26, because 6 × 26 = 156.',
  'ai_generated',
  '{"template":"div_equal_groups_v1","dividend":156,"divisor":6,"context":"bakery","answer_verified_by":"python"}',
  3),

 ('M4-OA-00001', '4.OA.B.4', 'true_false', 1, 1,
  'True or false: 7 is a factor of 42.',
  NULL, NULL,
  '7 × 6 = 42, so 7 is a factor of 42.',
  'human', NULL, 1);

-- Options: (public_id, label, text, is_correct, misconception code, rationale)
INSERT INTO item_options (item_id, label, position, text, is_correct, misconception_id, rationale)
SELECT i.id, v.label, v.pos, v.txt, v.ok, m.id, v.why
FROM (VALUES
 ('M4-NF-00001','A',1,'4/16', false,'FRAC_ADD_ACROSS',  'Added the numerators and the denominators'),
 ('M4-NF-00001','B',2,'4/8',  true, NULL,               NULL),
 ('M4-NF-00001','C',3,'3/64', false,'WRONG_OPERATION',  'Multiplied instead of adding'),
 ('M4-NF-00001','D',4,'2/8',  false,'WRONG_OPERATION',  'Subtracted instead of adding'),

 ('M4-NF-00002','A',1,'3/8 > 3/4', false,'FRAC_BIGGER_DENOM',    'Thinks 8 > 4 means eighths are bigger'),
 ('M4-NF-00002','B',2,'3/4 > 3/8', true, NULL,                   NULL),
 ('M4-NF-00002','C',3,'3/4 = 3/8', false,'FRAC_BIGGER_DENOM',    'Looks only at the equal numerators'),
 ('M4-NF-00002','D',4,'They cannot be compared because the denominators are different',
                                   false,'FRAC_DIFF_DENOM_NOCMP', NULL),

 ('M4-NBT-00001','A',1,'322', true, NULL,                    NULL),
 ('M4-NBT-00001','B',2,'115', false,'PARTIAL_PRODUCT_PLACE', '92 + 23: treated the 1 in 14 as ones'),
 ('M4-NBT-00001','C',3,'212', false,'MULT_DIGIT_BY_DIGIT',   '2×1 and 3×4 written side by side'),
 ('M4-NBT-00001','D',4,'37',  false,'WRONG_OPERATION',       'Added 23 + 14'),

 ('M4-NBT-00002','A',1,'4,600', false,'ROUND_TRUNCATE',    'Dropped the last two digits'),
 ('M4-NBT-00002','B',2,'4,700', true, NULL,                NULL),
 ('M4-NBT-00002','C',3,'5,000', false,'ROUND_WRONG_PLACE', 'Rounded to the nearest thousand'),
 ('M4-NBT-00002','D',4,'4,680', false,'ROUND_WRONG_PLACE', 'Rounded to the nearest ten'),

 ('M4-MD-00001','A',1,'24 meters', false,'AREA_PERIM_CONFUSE', 'Found the area instead'),
 ('M4-MD-00001','B',2,'20 meters', true, NULL,                 NULL),
 ('M4-MD-00001','C',3,'10 meters', false,'PERIM_TWO_SIDES',    'Added only the length and width'),

 ('M4-NF-00003','A',1,'0.25',  false,'DEC_LONGER_LARGER', 'Thinks 25 > 3'),
 ('M4-NF-00003','B',2,'0.3',   true, NULL,                NULL),
 ('M4-NF-00003','C',3,'0.09',  false,'DEC_LONGER_LARGER', 'Thinks 9 > 3'),
 ('M4-NF-00003','D',4,'0.205', false,'DEC_LONGER_LARGER', 'Thinks 205 > 3'),

 ('M4-OA-00001','A',1,'True',  true, NULL, NULL),
 ('M4-OA-00001','B',2,'False', false,NULL, NULL)
) AS v(pid, label, pos, txt, ok, mcode, why)
JOIN items i ON i.public_id = v.pid
LEFT JOIN misconceptions m ON m.code = v.mcode;

INSERT INTO item_tags (item_id, tag_id)
SELECT i.id, t.id
FROM (VALUES
 ('M4-NF-00001','word-problem'), ('M4-NF-00001','real-world'),
 ('M4-NBT-00001','computation'), ('M4-NBT-00002','computation'),
 ('M4-MD-00001','word-problem'), ('M4-MD-00001','real-world'),
 ('M4-NBT-00003','word-problem'),('M4-NBT-00003','real-world'),
 ('M4-OA-00001','vocabulary')
) AS v(pid, tag)
JOIN items i ON i.public_id = v.pid
JOIN tags t  ON t.name = v.tag;

-- ---------------------------------------------------------------------
-- Review and approve. M4-NF-00003 is left in review to show the workflow.
-- ---------------------------------------------------------------------
INSERT INTO item_reviews (item_id, item_version, reviewer_id, outcome, checks, comments)
SELECT id, version, 2, 'approve',
       '{"math_correct":true,"single_key":true,"reading_level_ok":true,"bias_free":true}',
       'Looks good.'
FROM items WHERE public_id <> 'M4-NF-00003';

INSERT INTO item_reviews (item_id, item_version, reviewer_id, outcome, checks, comments)
SELECT id, version, 2, 'revise',
       '{"math_correct":true,"single_key":true,"reading_level_ok":true,"bias_free":true}',
       'Three distractors share one misconception; replace one with a different error.'
FROM items WHERE public_id = 'M4-NF-00003';

UPDATE items SET status = 'approved' WHERE public_id <> 'M4-NF-00003';
UPDATE items SET status = 'in_review' WHERE public_id = 'M4-NF-00003';

-- ---------------------------------------------------------------------
-- A test form and simulated responses
-- ---------------------------------------------------------------------
INSERT INTO test_forms (title, purpose, created_by)
VALUES ('Grade 4 Mixed Review, Form A', 'diagnostic', 1);

INSERT INTO form_items (form_id, item_id, item_version, position)
SELECT 1, id, version, row_number() OVER (ORDER BY public_id)
FROM items WHERE status = 'approved';

INSERT INTO students (external_ref)
SELECT 'S' || lpad(g::text, 4, '0') FROM generate_series(1, 300) g;

-- Simulate answers with a simple item response model:
--   P(correct) = 1 / (1 + exp(-1.7 * a * (ability - b)))
-- b = difficulty, a = discrimination. Two items are deliberately weak so
-- the quality flags have something to find:
--   M4-MD-00001 has a = 0.1 (barely related to ability -> low discrimination)
--   M4-OA-00001 has b = -3.5 (almost everyone gets it -> too easy)
DO $$
DECLARE
    s      record;
    fi     record;
    theta  float8;
    a      float8;
    b      float8;
    p      float8;
    ok     boolean;
    opt    bigint;
BEGIN
    PERFORM setseed(0.42);
    FOR s IN SELECT id FROM itembank.students ORDER BY id LOOP
        -- ability ~ Normal(0, 1) via Box-Muller
        theta := sqrt(-2 * ln(1 - random())) * cos(2 * pi() * random());
        FOR fi IN
            SELECT i.id, i.public_id, i.item_type, i.correct_answer, i.version
            FROM itembank.form_items f JOIN itembank.items i ON i.id = f.item_id
            WHERE f.form_id = 1 ORDER BY f.position
        LOOP
            a := CASE fi.public_id WHEN 'M4-MD-00001' THEN 0.1 ELSE 1.0 END;
            b := CASE fi.public_id
                    WHEN 'M4-NF-00001'  THEN -0.8
                    WHEN 'M4-NF-00002'  THEN  0.3
                    WHEN 'M4-NBT-00001' THEN  0.5
                    WHEN 'M4-NBT-00002' THEN -0.5
                    WHEN 'M4-MD-00001'  THEN  0.0
                    WHEN 'M4-NBT-00003' THEN  0.6
                    WHEN 'M4-OA-00001'  THEN -3.5
                    ELSE 0 END;
            p  := 1 / (1 + exp(-1.7 * a * (theta - b)));
            ok := random() < p;

            IF fi.item_type = 'numeric_entry' THEN
                INSERT INTO itembank.responses (form_id, item_id, item_version, student_id,
                                                response_text, is_correct, response_ms)
                VALUES (1, fi.id, fi.version, s.id,
                        CASE WHEN ok THEN fi.correct_answer
                             ELSE (ARRAY['25','24','27','162','150'])[1 + floor(random()*5)::int] END,
                        ok, (20000 + random()*60000)::int);
            ELSE
                SELECT o.id INTO opt
                FROM itembank.item_options o
                WHERE o.item_id = fi.id AND o.is_correct = ok
                ORDER BY random() LIMIT 1;

                INSERT INTO itembank.responses (form_id, item_id, item_version, student_id,
                                                chosen_option_id, is_correct, response_ms)
                VALUES (1, fi.id, fi.version, s.id, opt, ok, (8000 + random()*45000)::int);
            END IF;
        END LOOP;
    END LOOP;
END $$;

REFRESH MATERIALIZED VIEW item_stats;

COMMIT;
