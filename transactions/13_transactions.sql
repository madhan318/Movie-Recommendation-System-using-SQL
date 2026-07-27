-- =====================================================================
-- File: 13_transactions.sql
-- Purpose: Demonstrate COMMIT, ROLLBACK, and SAVEPOINT usage
-- =====================================================================

USE movie_recommendation_db;

-- ---------------------------------------------------------------------
-- Example 1: COMMIT - a successful multi-step operation
-- Add a new user and their first rating as one atomic unit of work.
-- ---------------------------------------------------------------------
START TRANSACTION;

INSERT INTO Users (first_name, last_name, email, country, date_joined)
VALUES ('Alex', 'Morgan', 'alex.morgan.txn@example.com', 'United States', CURDATE());

SET @new_user_id = LAST_INSERT_ID();

INSERT INTO Ratings (user_id, movie_id, rating, review, rating_date)
VALUES (@new_user_id, 1, 5, 'Loved it from the first scene.', NOW());

COMMIT;

-- ---------------------------------------------------------------------
-- Example 2: ROLLBACK - abort the transaction if something goes wrong
-- Simulates adding a favorite that violates a business rule
-- (here: attempting to insert a duplicate favorite is caught and rolled back).
-- ---------------------------------------------------------------------
START TRANSACTION;

INSERT INTO Favorites (user_id, movie_id, added_on)
VALUES (1, 2, NOW());

-- Suppose a subsequent validation step determines this operation
-- should not proceed (e.g. failed a business rule check upstream) -
-- roll back to undo the favorite insert entirely.
ROLLBACK;

-- ---------------------------------------------------------------------
-- Example 3: SAVEPOINT - partial rollback within a larger transaction
-- Add a movie, then attempt to attach genres; if genre attachment
-- fails business validation, only that portion is undone while the
-- movie insert is kept.
-- ---------------------------------------------------------------------
START TRANSACTION;

INSERT INTO Movies (title, release_year, duration, language, description, imdb_rating, director_id)
VALUES ('Transaction Test Film', 2026, 110, 'English', 'Demonstration movie for transaction testing.', 7.5, 1);

SET @new_movie_id = LAST_INSERT_ID();

SAVEPOINT before_genres;

INSERT INTO Movie_Genres (movie_id, genre_id) VALUES (@new_movie_id, 1);
INSERT INTO Movie_Genres (movie_id, genre_id) VALUES (@new_movie_id, 2);

-- If genre assignment needed to be undone (e.g. wrong genre list),
-- you could roll back only to the savepoint:
-- ROLLBACK TO SAVEPOINT before_genres;

COMMIT;
