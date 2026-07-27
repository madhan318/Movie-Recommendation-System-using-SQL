-- =====================================================================
-- File: 15_performance_optimization.sql
-- Purpose: Demonstrate query optimization using EXPLAIN, before and
--          after indexing. Indexes themselves live in schema/03_indexes.sql
--          and are already applied by the time you run this file in
--          the recommended execution order - so run the "before" block
--          against a fresh copy of the schema without 03_indexes.sql
--          applied to see the real contrast.
-- =====================================================================

USE movie_recommendation_db;

-- ---------------------------------------------------------------------
-- Scenario: searching movies by title and filtering by release_year,
-- the two most common lookup patterns in the app.
-- ---------------------------------------------------------------------

-- STEP 1 - "BEFORE": drop the relevant indexes temporarily to see a
-- full table scan in the query plan.
ALTER TABLE Movies DROP INDEX idx_movies_title;
ALTER TABLE Movies DROP INDEX idx_movies_release_year;

EXPLAIN
SELECT movie_id, title, release_year
FROM Movies
WHERE title LIKE 'The%'
  AND release_year > 2015;
-- Expect: type = ALL (full table scan), key = NULL, rows scanned ~= table size

-- STEP 2 - "AFTER": re-create the indexes and re-run the same query.
CREATE INDEX idx_movies_title        ON Movies(title);
CREATE INDEX idx_movies_release_year ON Movies(release_year);

EXPLAIN
SELECT movie_id, title, release_year
FROM Movies
WHERE title LIKE 'The%'
  AND release_year > 2015;
-- Expect: type = range, key = idx_movies_title (leading-anchor LIKE can use
-- the index; a leading wildcard '%The%' cannot), rows scanned drops sharply.

-- ---------------------------------------------------------------------
-- Scenario: joining Ratings to Movies for the "top rated movies" query.
-- ---------------------------------------------------------------------
EXPLAIN
SELECT m.title, AVG(r.rating)
FROM Movies m
JOIN Ratings r ON r.movie_id = m.movie_id
GROUP BY m.movie_id, m.title
HAVING AVG(r.rating) > 4;
-- With idx_ratings_movie_id in place, MySQL can use an index lookup
-- for the join instead of a nested-loop full scan of Ratings.

-- ---------------------------------------------------------------------
-- Notes on query optimization applied throughout this project:
-- 1. Every foreign key column is indexed (automatically by InnoDB, or
--    explicitly for composite/junction tables) so JOINs avoid full scans.
-- 2. Columns used in WHERE / ORDER BY on large tables (Movies.title,
--    Movies.release_year, Ratings.rating_date, Watch_History.watched_on)
--    have dedicated indexes.
-- 3. avg_rating / total_ratings are denormalized cache columns on
--    Movies, maintained by triggers, so "top rated" queries avoid
--    aggregating the full Ratings table on every read.
-- 4. LIKE '%text%' (leading wildcard) cannot use a B-tree index -
--    prefer LIKE 'text%' where the access pattern allows it, or a
--    full-text index (FULLTEXT) if free-text search becomes a
--    first-class feature.
-- 5. Composite covering indexes should be considered for repeated
--    multi-column filters as the dataset grows (e.g. (release_year,
--    language) if that combination is queried frequently together).
-- ---------------------------------------------------------------------
