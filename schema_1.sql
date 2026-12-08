-- =====================================================================
-- Grade 4 Math Item Bank: PostgreSQL schema
-- ---------------------------------------------------------------------
-- Holds assessment items aligned to the Common Core Grade 4 standards,
-- together with distractors tagged by misconception, review workflow,
-- version history, test forms, student responses and item statistics.
--
-- Load order: schema.sql -> seed.sql -> (queries.sql has examples)
-- Requires PostgreSQL 14+. pgvector is optional (used for similarity search).
-- =====================================================================

BEGIN;

DROP SCHEMA IF EXISTS itembank CASCADE;
CREATE SCHEMA itembank;
SET search_path = itembank, public;

-- ---------------------------------------------------------------------
-- 1. Enumerated types
-- ---------------------------------------------------------------------
CREATE TYPE item_type      AS ENUM ('multiple_choice', 'multi_select', 'numeric_entry',
                                    'true_false', 'short_answer');
CREATE TYPE item_status    AS ENUM ('draft', 'in_review', 'approved', 'retired');
CREATE TYPE item_source    AS ENUM ('human', 'ai_generated', 'ai_assisted');
CREATE TYPE user_role      AS ENUM ('author', 'reviewer', 'admin');
CREATE TYPE review_outcome AS ENUM ('approve', 'revise', 'reject');
CREATE TYPE media_kind     AS ENUM ('image', 'svg', 'table', 'audio');

-- ---------------------------------------------------------------------
-- 2. Curriculum: domains and standards
-- ---------------------------------------------------------------------
CREATE TABLE domains (
    code        text PRIMARY KEY,                -- e.g. '4.NF'
    name        text NOT NULL                    -- e.g. 'Number & Operations: Fractions'
);

CREATE TABLE standards (
    code        text PRIMARY KEY,                -- e.g. '4.NF.A.2'
    domain_code text NOT NULL REFERENCES domains(code),
    cluster     text NOT NULL,                   -- e.g. 'A'
    grade       smallint NOT NULL DEFAULT 4 CHECK (grade BETWEEN 0 AND 12),
    description text NOT NULL
);

-- Known student errors. Distractors point here, which turns every
-- wrong answer into diagnostic information.
CREATE TABLE misconceptions (
    id          serial PRIMARY KEY,
    code        text UNIQUE NOT NULL,            -- e.g. 'FRAC_ADD_ACROSS'
    domain_code text REFERENCES domains(code),
    description text NOT NULL,
    example     text
);

-- ---------------------------------------------------------------------
-- 3. People
-- ---------------------------------------------------------------------
CREATE TABLE users (
    id          serial PRIMARY KEY,
    name        text NOT NULL,
    email       text UNIQUE NOT NULL,
    role        user_role NOT NULL DEFAULT 'author',
    created_at  timestamptz NOT NULL DEFAULT now()
);

-- Students are stored by an anonymous external reference only.
CREATE TABLE students (
    id           serial PRIMARY KEY,
    external_ref text UNIQUE NOT NULL,
    grade        smallint NOT NULL DEFAULT 4
);

-- ---------------------------------------------------------------------
-- 4. Items
-- ---------------------------------------------------------------------
CREATE TABLE items (
    id                 bigserial PRIMARY KEY,
    public_id          text UNIQUE NOT NULL,     -- stable human-readable ID, e.g. 'M4-NF-00012'
    standard_code      text NOT NULL REFERENCES standards(code),
    item_type          item_type NOT NULL,
    dok                smallint NOT NULL CHECK (dok BETWEEN 1 AND 4),     -- Depth of Knowledge
    author_difficulty  smallint NOT NULL CHECK (author_difficulty BETWEEN 1 AND 5),
    status             item_status NOT NULL DEFAULT 'draft',
    stem               text NOT NULL,            -- the question text
    correct_answer     text,                     -- required for numeric_entry / short_answer
    answer_tolerance   numeric CHECK (answer_tolerance >= 0),  -- numeric_entry only
    explanation        text,                     -- worked solution shown after answering
    source             item_source NOT NULL DEFAULT 'human',
    generator_params   jsonb,                    -- for AI/code-generated items: template + values
    version            integer NOT NULL DEFAULT 1,
    created_by         integer REFERENCES users(id),
    created_at         timestamptz NOT NULL DEFAULT now(),
    updated_at         timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT numeric_needs_answer CHECK (
        item_type NOT IN ('numeric_entry', 'short_answer') OR correct_answer IS NOT NULL),
    CONSTRAINT tolerance_only_numeric CHECK (
        answer_tolerance IS NULL OR item_type = 'numeric_entry')
);

CREATE INDEX items_standard_idx ON items (standard_code);
CREATE INDEX items_status_idx   ON items (status);
CREATE INDEX items_stem_fts_idx ON items USING gin (to_tsvector('english', stem));

-- Answer choices for multiple_choice / multi_select / true_false.
CREATE TABLE item_options (
    id               bigserial PRIMARY KEY,
    item_id          bigint NOT NULL REFERENCES items(id) ON DELETE CASCADE,
    label            char(1) NOT NULL,           -- 'A', 'B', 'C', 'D'
    position         smallint NOT NULL,
    text             text NOT NULL,
    is_correct       boolean NOT NULL DEFAULT false,
    misconception_id integer REFERENCES misconceptions(id),
    rationale        text,                       -- why a student would pick this
    UNIQUE (item_id, label),
    UNIQUE (item_id, position),
    CONSTRAINT key_has_no_misconception CHECK (NOT (is_correct AND misconception_id IS NOT NULL))
);

CREATE TABLE item_media (
    id        bigserial PRIMARY KEY,
    item_id   bigint NOT NULL REFERENCES items(id) ON DELETE CASCADE,
    kind      media_kind NOT NULL,
    uri       text NOT NULL,
    alt_text  text NOT NULL                      -- required for accessibility
);

CREATE TABLE tags (
    id    serial PRIMARY KEY,
    name  text UNIQUE NOT NULL                   -- e.g. 'word-problem', 'money', 'visual-model'
);

CREATE TABLE item_tags (
    item_id bigint  NOT NULL REFERENCES items(id) ON DELETE CASCADE,
    tag_id  integer NOT NULL REFERENCES tags(id)  ON DELETE CASCADE,
    PRIMARY KEY (item_id, tag_id)
);

-- Full snapshot of an item (with its options) every time its content changes.
CREATE TABLE item_versions (
    item_id     bigint  NOT NULL REFERENCES items(id) ON DELETE CASCADE,
    version     integer NOT NULL,
    snapshot    jsonb   NOT NULL,
    changed_at  timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (item_id, version)
);

-- Human review. checks holds a checklist, e.g.
-- {"math_correct":true,"single_key":true,"reading_level_ok":true,"bias_free":true}
CREATE TABLE item_reviews (
    id           bigserial PRIMARY KEY,
    item_id      bigint  NOT NULL REFERENCES items(id) ON DELETE CASCADE,
    item_version integer NOT NULL,
    reviewer_id  integer NOT NULL REFERENCES users(id),
    outcome      review_outcome NOT NULL,
    checks       jsonb NOT NULL DEFAULT '{}',
    comments     text,
    reviewed_at  timestamptz NOT NULL DEFAULT now()
);

-- ---------------------------------------------------------------------
-- 5. Test forms and responses
-- ---------------------------------------------------------------------
CREATE TABLE test_forms (
    id          serial PRIMARY KEY,
    title       text NOT NULL,
    purpose     text,                            -- 'quiz', 'unit test', 'diagnostic' ...
    created_by  integer REFERENCES users(id),
    created_at  timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE form_items (
    form_id      integer NOT NULL REFERENCES test_forms(id) ON DELETE CASCADE,
    item_id      bigint  NOT NULL REFERENCES items(id),
    item_version integer NOT NULL,               -- frozen: later edits don't change a form
    position     smallint NOT NULL,
    PRIMARY KEY (form_id, item_id),
    UNIQUE (form_id, position)
);

CREATE TABLE responses (
    id               bigserial PRIMARY KEY,
    form_id          integer REFERENCES test_forms(id),
    item_id          bigint  NOT NULL REFERENCES items(id),
    item_version     integer NOT NULL,
    student_id       integer NOT NULL REFERENCES students(id),
    chosen_option_id bigint REFERENCES item_options(id),
    response_text    text,                       -- for numeric / short answer
    is_correct       boolean NOT NULL,
    response_ms      integer CHECK (response_ms >= 0),
    answered_at      timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX responses_item_idx    ON responses (item_id);
CREATE INDEX responses_student_idx ON responses (student_id);

-- ---------------------------------------------------------------------
-- 6. Triggers: timestamps, version history, approval rules
-- ---------------------------------------------------------------------

-- JSON snapshot of an item and its options.
CREATE FUNCTION item_snapshot(p_item_id bigint) RETURNS jsonb
LANGUAGE sql STABLE AS $$
    SELECT to_jsonb(i) || jsonb_build_object(
             'options', COALESCE((SELECT jsonb_agg(to_jsonb(o) ORDER BY o.position)
                                  FROM item_options o WHERE o.item_id = i.id), '[]'::jsonb))
    FROM items i WHERE i.id = p_item_id;
$$;

-- Save the old version and bump the number whenever content changes.
CREATE FUNCTION trg_items_before_update() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
    NEW.updated_at := now();
    IF (NEW.stem, NEW.correct_answer, NEW.explanation, NEW.standard_code, NEW.item_type)
       IS DISTINCT FROM
       (OLD.stem, OLD.correct_answer, OLD.explanation, OLD.standard_code, OLD.item_type) THEN
        INSERT INTO item_versions (item_id, version, snapshot)
        VALUES (OLD.id, OLD.version, item_snapshot(OLD.id))
        ON CONFLICT DO NOTHING;
        NEW.version := OLD.version + 1;
        -- edited content must be reviewed again
        IF OLD.status = 'approved' THEN NEW.status := 'in_review'; END IF;
    END IF;
    RETURN NEW;
END $$;

CREATE TRIGGER items_before_update BEFORE UPDATE ON items
FOR EACH ROW EXECUTE FUNCTION trg_items_before_update();

-- An item can only be approved if it is structurally complete.
CREATE FUNCTION trg_items_check_approval() RETURNS trigger
LANGUAGE plpgsql AS $$
DECLARE
    n_options int;
    n_keys    int;
BEGIN
    IF NEW.status <> 'approved' THEN RETURN NEW; END IF;

    SELECT count(*), count(*) FILTER (WHERE is_correct)
      INTO n_options, n_keys
      FROM item_options WHERE item_id = NEW.id;

    IF NEW.item_type = 'multiple_choice' AND (n_options < 3 OR n_keys <> 1) THEN
        RAISE EXCEPTION 'Item % cannot be approved: multiple choice needs 3+ options and exactly 1 key (has % options, % keys)',
            NEW.public_id, n_options, n_keys;
    ELSIF NEW.item_type = 'true_false' AND (n_options <> 2 OR n_keys <> 1) THEN
        RAISE EXCEPTION 'Item % cannot be approved: true/false needs 2 options and 1 key', NEW.public_id;
    ELSIF NEW.item_type = 'multi_select' AND (n_options < 4 OR n_keys < 2) THEN
        RAISE EXCEPTION 'Item % cannot be approved: multi-select needs 4+ options and 2+ keys', NEW.public_id;
    ELSIF NEW.explanation IS NULL THEN
        RAISE EXCEPTION 'Item % cannot be approved without an explanation', NEW.public_id;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM item_reviews r
                   WHERE r.item_id = NEW.id AND r.item_version = NEW.version
                     AND r.outcome = 'approve') THEN
        RAISE EXCEPTION 'Item % (v%) cannot be approved without an approving review of this version',
            NEW.public_id, NEW.version;
    END IF;
    RETURN NEW;
END $$;

CREATE TRIGGER items_check_approval
BEFORE INSERT OR UPDATE OF status ON items
FOR EACH ROW EXECUTE FUNCTION trg_items_check_approval();

-- ---------------------------------------------------------------------
-- 7. Item statistics (classical test theory)
-- ---------------------------------------------------------------------
-- p_value        = proportion of students who answered correctly
-- discrimination = corrected point-biserial: correlation between getting
--                  this item right and the student's score on all OTHER items
CREATE MATERIALIZED VIEW item_stats AS
WITH student_totals AS (
    SELECT student_id, count(*) AS n, sum(is_correct::int) AS correct
    FROM responses GROUP BY student_id
), r AS (
    SELECT resp.item_id,
           resp.is_correct::int AS c,
           (st.correct - resp.is_correct::int)::numeric / NULLIF(st.n - 1, 0) AS rest_score,
           resp.response_ms
    FROM responses resp JOIN student_totals st USING (student_id)
)
SELECT item_id,
       count(*)                                        AS n_responses,
       round(avg(c), 3)                                AS p_value,
       round(corr(c, rest_score)::numeric, 3)          AS discrimination,
       percentile_cont(0.5) WITHIN GROUP (ORDER BY response_ms)::int AS median_ms
FROM r
GROUP BY item_id;

CREATE UNIQUE INDEX item_stats_item_idx ON item_stats (item_id);

-- How often each option was chosen, and how strong the students choosing it were.
-- A distractor chosen by stronger students than the key usually means the item is flawed.
CREATE VIEW distractor_analysis AS
WITH student_totals AS (
    SELECT student_id, avg(is_correct::int) AS overall FROM responses GROUP BY student_id
)
SELECT o.item_id,
       o.label,
       o.text,
       o.is_correct,
       m.code                                          AS misconception,
       count(r.id)                                     AS times_chosen,
       round(count(r.id)::numeric
             / NULLIF(sum(count(r.id)) OVER (PARTITION BY o.item_id), 0), 3) AS choice_rate,
       round(avg(st.overall), 3)                       AS mean_score_of_choosers
FROM item_options o
LEFT JOIN misconceptions m ON m.id = o.misconception_id
LEFT JOIN responses r       ON r.chosen_option_id = o.id
LEFT JOIN student_totals st ON st.student_id = r.student_id
GROUP BY o.item_id, o.id, o.label, o.text, o.is_correct, m.code;

-- One row per item with alignment, stats and quality flags: the main browse view.
CREATE VIEW item_bank AS
SELECT i.id,
       i.public_id,
       d.code  AS domain,
       i.standard_code,
       i.item_type,
       i.dok,
       i.author_difficulty,
       i.status,
       i.version,
       i.source,
       left(i.stem, 120) AS stem_preview,
       s.n_responses,
       s.p_value,
       s.discrimination,
       ARRAY_REMOVE(ARRAY[
           CASE WHEN s.n_responses >= 30 AND s.p_value < 0.20         THEN 'too_hard'       END,
           CASE WHEN s.n_responses >= 30 AND s.p_value > 0.95         THEN 'too_easy'       END,
           CASE WHEN s.n_responses >= 30 AND s.discrimination < 0.20  THEN 'low_discrimination' END,
           CASE WHEN EXISTS (
                SELECT 1 FROM distractor_analysis da
                WHERE da.item_id = i.id AND NOT da.is_correct
                  AND da.times_chosen >= 5
                  AND da.mean_score_of_choosers > (SELECT k.mean_score_of_choosers
                                                   FROM distractor_analysis k
                                                   WHERE k.item_id = i.id AND k.is_correct
                                                   LIMIT 1))                    THEN 'distractor_beats_key' END
       ], NULL) AS flags
FROM items i
JOIN standards st ON st.code = i.standard_code
JOIN domains d    ON d.code = st.domain_code
LEFT JOIN item_stats s ON s.item_id = i.id;

-- ---------------------------------------------------------------------
-- 8. Optional: embeddings for similarity search / duplicate detection
-- ---------------------------------------------------------------------
-- Created only if the pgvector extension is installed on the server.
DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM pg_available_extensions WHERE name = 'vector') THEN
        CREATE EXTENSION IF NOT EXISTS vector;
        CREATE TABLE itembank.item_embeddings (
            item_id    bigint PRIMARY KEY REFERENCES itembank.items(id) ON DELETE CASCADE,
            model      text NOT NULL,
            embedding  vector(1024) NOT NULL,
            created_at timestamptz NOT NULL DEFAULT now()
        );
        CREATE INDEX item_embeddings_hnsw ON itembank.item_embeddings
            USING hnsw (embedding vector_cosine_ops);
        RAISE NOTICE 'pgvector found: item_embeddings table created';
    ELSE
        RAISE NOTICE 'pgvector not installed: skipping item_embeddings (install it to enable similarity search)';
    END IF;
END $$;

COMMIT;
