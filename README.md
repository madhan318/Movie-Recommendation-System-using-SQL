# 🎬 Movie Recommendation Database System

A complete, production-ready MySQL 8.0 project simulating a real-world
movie streaming platform (Netflix / Prime Video / IMDb style). It
models users, movies, directors, actors, genres, ratings, watch
history, and favorites, and layers on analytical, recommendation, and
reporting SQL on top of a properly normalized (3NF) schema.

## Project Folder Structure

```
movie_recommendation_db/
├── README.md
├── schema/
│   ├── 01_create_database.sql       -- CREATE DATABASE + session setup
│   ├── 02_create_tables.sql         -- All 11 tables, PK/FK/CHECK/UNIQUE
│   └── 03_indexes.sql               -- Performance indexes
├── data/
│   └── 04_insert_data.sql           -- Realistic, interconnected sample data
├── queries/
│   ├── 05_basic_queries.sql         -- Beginner SELECT/WHERE/ORDER BY
│   ├── 06_intermediate_queries.sql  -- JOIN, GROUP BY, HAVING
│   ├── 07_advanced_queries.sql      -- All JOIN types, CTEs, window fns, sets
│   └── 08_recommendation_queries.sql-- Recommendation-engine style queries
├── views/
│   └── 09_views.sql                 -- 5 reusable reporting views
├── procedures/
│   └── 10_stored_procedures.sql     -- 5 stored procedures
├── functions/
│   └── 11_functions.sql             -- 3 reusable scalar functions
├── triggers/
│   └── 12_triggers.sql              -- 6 triggers (validation + automation)
├── transactions/
│   └── 13_transactions.sql          -- COMMIT / ROLLBACK / SAVEPOINT demos
├── reports/
│   └── 14_reports.sql               -- 8 business-facing reports
├── performance/
│   └── 15_performance_optimization.sql -- EXPLAIN before/after indexing
└── docs/
    ├── ER_diagram.md                -- Mermaid ER diagram
    ├── relationships.md             -- Relationship & normalization notes
    ├── interview_questions.md       -- 20 project-based interview questions
    └── future_enhancements.md       -- AI/ML, BI, and scaling roadmap
```

## Requirements
- MySQL **8.0+** (uses window functions, recursive CTEs, and
  `CHECK` constraint enforcement, all of which need MySQL 8.0).
- A MySQL client (CLI, MySQL Workbench, DBeaver, etc.).

## Setup & Usage

Run the scripts **in order**. Each file is idempotent for its own
objects (`DROP ... IF EXISTS` / `CREATE OR REPLACE` where applicable),
so the whole project can be rebuilt from scratch safely.

### Option A — Command line
```bash
mysql -u root -p < schema/01_create_database.sql
mysql -u root -p < schema/02_create_tables.sql
mysql -u root -p < schema/03_indexes.sql
mysql -u root -p < data/04_insert_data.sql
mysql -u root -p < views/09_views.sql
mysql -u root -p < procedures/10_stored_procedures.sql
mysql -u root -p < functions/11_functions.sql
mysql -u root -p < triggers/12_triggers.sql
```

Then explore interactively:
```bash
mysql -u root -p movie_recommendation_db < queries/05_basic_queries.sql
mysql -u root -p movie_recommendation_db < queries/06_intermediate_queries.sql
mysql -u root -p movie_recommendation_db < queries/07_advanced_queries.sql
mysql -u root -p movie_recommendation_db < queries/08_recommendation_queries.sql
mysql -u root -p movie_recommendation_db < reports/14_reports.sql
```

Run `transactions/13_transactions.sql` and
`performance/15_performance_optimization.sql` statement-by-statement in
a client (not piped) so you can inspect results and `EXPLAIN` output
between steps.

### Option B — MySQL Workbench / DBeaver
Open each `.sql` file in the order above and execute the full script
(⌘/Ctrl+Shift+Enter or "Execute all"), one file at a time.

## Sample Data Volumes
| Table | Rows |
|---|---|
| Users | 100 |
| Movies | 150 |
| Directors | 30 |
| Actors | 80 |
| Genres | 20 |
| Movie_Genres | ~310 (1-3 genres/movie) |
| Movie_Actors | ~680 (3-6 cast members/movie) |
| Ratings | 600 (unique user-movie pairs) |
| Watch_History | 1,000 |
| Favorites | 250 (unique user-movie pairs) |

Data is generated programmatically (Faker + seeded RNG) so every
foreign key reference is valid and the dataset is fully interconnected.

## Key Design Decisions
- **3NF normalization** throughout, with two explicitly documented
  denormalized cache columns (`Movies.avg_rating`, `Movies.total_ratings`)
  maintained automatically by triggers for read performance - see
  `docs/relationships.md` for the full rationale.
- **Cascading deletes** on all dependent child tables (ratings, watch
  history, favorites, junction tables); `RESTRICT` on
  `Movies.director_id` to protect catalogue integrity.
- **Defense in depth**: both declarative constraints (`CHECK`, `UNIQUE`)
  and triggers enforce business rules like the 1-5 rating range and
  one-rating-per-user-per-movie.
- **Recommendation logic** is implemented as pure SQL (genre-affinity
  matching, simplified collaborative filtering via shared-rating
  similarity, trending/hidden-gem/binge-watch analytics) so the whole
  engine is inspectable and portable - see
  `queries/08_recommendation_queries.sql`.

## Interview Prep & Roadmap
See `docs/interview_questions.md` for 20 questions this project is
designed to prepare you for, and `docs/future_enhancements.md` for how
this schema would evolve toward AI-powered recommendations,
collaborative/content-based filtering, sentiment analysis, and BI
dashboard integration.
