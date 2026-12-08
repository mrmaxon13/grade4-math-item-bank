# Grade 4 Math Item Bank

A PostgreSQL database for storing, reviewing and analyzing Grade 4 math assessment items, aligned to the Common Core standards.

Each item records more than its question and answer:

- **Standards alignment**: domain, standard code (e.g. `4.NF.A.2`), Depth of Knowledge
- **Diagnostic distractors**: every wrong answer is tagged with the misconception it reveals (e.g. *adds numerators and denominators*)
- **Review workflow**: draft → in review → approved → retired, with approval rules enforced by the database
- **Version history**: a full snapshot of every edit; editing an approved item sends it back to review automatically
- **Item statistics**: p-value (difficulty), discrimination and distractor analysis computed from student responses
- **Quality flags**: items that are too hard, too easy, don't discriminate, or have a distractor that attracts stronger students than the key

## Data model

```mermaid
erDiagram
    domains ||--o{ standards : contains
    domains ||--o{ misconceptions : "relates to"
    standards ||--o{ items : "aligned to"
    users ||--o{ items : authors
    items ||--o{ item_options : has
    misconceptions ||--o{ item_options : "explains distractor"
    items ||--o{ item_media : has
    items ||--o{ item_tags : tagged
    tags ||--o{ item_tags : ""
    items ||--o{ item_versions : "history"
    items ||--o{ item_reviews : reviewed
    users ||--o{ item_reviews : reviews
    test_forms ||--o{ form_items : contains
    items ||--o{ form_items : "used in"
    students ||--o{ responses : answers
    items ||--o{ responses : receives
    item_options ||--o{ responses : "chosen in"
    items ||--o| item_embeddings : "optional (pgvector)"
```

| Table | Purpose |
|---|---|
| `domains`, `standards` | Common Core Grade 4 curriculum |
| `misconceptions` | Catalog of known student errors |
| `items` | The questions: stem, type, DOK, difficulty, status, explanation, source (human / AI) |
| `item_options` | Answer choices; distractors link to a misconception |
| `item_media`, `tags`, `item_tags` | Images (alt text required) and free-form tags |
| `item_versions` | JSON snapshot of each previous version |
| `item_reviews` | Reviewer decisions with a quality checklist |
| `test_forms`, `form_items` | Assembled tests; each form freezes the item version it used |
| `students`, `responses` | Anonymized students and their answers |
| `item_embeddings` | Vector embeddings for similarity search (only if pgvector is installed) |

| View | Purpose |
|---|---|
| `item_bank` | Main browse view: alignment, stats and quality flags per item |
| `item_stats` | Materialized view: responses, p-value, corrected point-biserial, median time |
| `distractor_analysis` | Choice rate and mean score of students choosing each option |

## Rules enforced by the database

- A multiple-choice item can't be approved unless it has 3+ options, exactly one key and an explanation.
- An item can't be approved without an approving review **of its current version**.
- Changing an item's content saves the old version, bumps the version number, and moves an approved item back to review.
- The correct answer can't be tagged with a misconception.

## Run it

```bash
createdb itembank
psql -d itembank -f schema.sql
psql -d itembank -f seed.sql
psql -d itembank -f queries.sql   # example queries
```

The seed data includes 20 standards, 12 misconceptions, 8 sample items and simulated responses from 300 students. Two items are deliberately weak, so the quality flags have something to find. After loading new responses, run `REFRESH MATERIALIZED VIEW itembank.item_stats;`.

## Where AI fits next

- **Item generation**: code computes the numbers and the correct answer; an LLM writes the context. Store the template and values in `items.generator_params` and set `source = 'ai_generated'`.
- **Auto-tagging**: an LLM suggests the standard, DOK and distractor misconceptions, and a reviewer confirms.
- **Duplicate detection**: embeddings in `item_embeddings` find near-identical items.
- **Natural-language search and test assembly** on top of the `item_bank` view.
