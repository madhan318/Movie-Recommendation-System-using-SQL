-- =====================================================================
-- File: 10_stored_procedures.sql
-- Purpose: Stored procedures for common write/read operations
-- =====================================================================

USE movie_recommendation_db;

DELIMITER $$

-- ---------------------------------------------------------------------
-- Procedure 1: Add a movie
-- ---------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_add_movie $$
CREATE PROCEDURE sp_add_movie (
    IN p_title        VARCHAR(200),
    IN p_release_year SMALLINT,
    IN p_duration     SMALLINT,
    IN p_language     VARCHAR(50),
    IN p_description  TEXT,
    IN p_imdb_rating  DECIMAL(3,1),
    IN p_director_id  INT
)
BEGIN
    INSERT INTO Movies (title, release_year, duration, language, description, imdb_rating, director_id)
    VALUES (p_title, p_release_year, p_duration, p_language, p_description, p_imdb_rating, p_director_id);

    SELECT LAST_INSERT_ID() AS new_movie_id;
END $$

-- ---------------------------------------------------------------------
-- Procedure 2: Add a rating
-- (the AFTER INSERT trigger trg_update_movie_avg_rating keeps
--  Movies.avg_rating / total_ratings in sync automatically)
-- ---------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_add_rating $$
CREATE PROCEDURE sp_add_rating (
    IN p_user_id  INT,
    IN p_movie_id INT,
    IN p_rating   TINYINT,
    IN p_review   TEXT
)
BEGIN
    INSERT INTO Ratings (user_id, movie_id, rating, review, rating_date)
    VALUES (p_user_id, p_movie_id, p_rating, p_review, NOW());
END $$

-- ---------------------------------------------------------------------
-- Procedure 3: Add a user
-- ---------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_add_user $$
CREATE PROCEDURE sp_add_user (
    IN p_first_name VARCHAR(60),
    IN p_last_name  VARCHAR(60),
    IN p_email      VARCHAR(150),
    IN p_country    VARCHAR(80)
)
BEGIN
    INSERT INTO Users (first_name, last_name, email, country, date_joined)
    VALUES (p_first_name, p_last_name, p_email, p_country, CURDATE());

    SELECT LAST_INSERT_ID() AS new_user_id;
END $$

-- ---------------------------------------------------------------------
-- Procedure 4: Recommend movies for a user
-- Strategy: highest-rated movies in genres the user rates highly,
-- excluding movies already rated by that user.
-- ---------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_recommend_movies_for_user $$
CREATE PROCEDURE sp_recommend_movies_for_user (
    IN p_user_id   INT,
    IN p_limit_rows INT
)
BEGIN
    SELECT DISTINCT m.movie_id, m.title, m.avg_rating, m.total_ratings
    FROM Movies m
    JOIN Movie_Genres mg ON mg.movie_id = m.movie_id
    WHERE mg.genre_id IN (
        SELECT mg2.genre_id
        FROM Ratings r
        JOIN Movie_Genres mg2 ON mg2.movie_id = r.movie_id
        WHERE r.user_id = p_user_id AND r.rating >= 4
    )
    AND NOT EXISTS (
        SELECT 1 FROM Ratings r2
        WHERE r2.user_id = p_user_id AND r2.movie_id = m.movie_id
    )
    ORDER BY m.avg_rating DESC
    LIMIT p_limit_rows;
END $$

-- ---------------------------------------------------------------------
-- Procedure 5: Display user watch history
-- ---------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_display_watch_history $$
CREATE PROCEDURE sp_display_watch_history (
    IN p_user_id INT
)
BEGIN
    SELECT wh.history_id, m.title, wh.watched_on, wh.watch_time_minutes
    FROM Watch_History wh
    JOIN Movies m ON m.movie_id = wh.movie_id
    WHERE wh.user_id = p_user_id
    ORDER BY wh.watched_on DESC;
END $$

DELIMITER ;

-- ---------------------------------------------------------------------
-- Example calls:
-- CALL sp_add_movie('New Movie', 2026, 120, 'English', 'A test movie.', 8.0, 1);
-- CALL sp_add_rating(1, 5, 5, 'Amazing!');
-- CALL sp_add_user('Jane', 'Doe', 'jane.doe.new@example.com', 'Canada');
-- CALL sp_recommend_movies_for_user(1, 10);
-- CALL sp_display_watch_history(1);
-- ---------------------------------------------------------------------
