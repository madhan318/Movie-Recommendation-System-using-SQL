-- =====================================================================
-- File: 11_functions.sql
-- Purpose: Reusable scalar SQL functions
-- =====================================================================

USE movie_recommendation_db;

DELIMITER $$

-- ---------------------------------------------------------------------
-- Function 1: Calculate average movie rating (live calculation,
-- independent of the cached Movies.avg_rating column)
-- ---------------------------------------------------------------------
DROP FUNCTION IF EXISTS fn_calculate_avg_rating $$
CREATE FUNCTION fn_calculate_avg_rating (p_movie_id INT)
RETURNS DECIMAL(3,2)
NOT DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_avg DECIMAL(3,2);

    SELECT ROUND(AVG(rating), 2) INTO v_avg
    FROM Ratings
    WHERE movie_id = p_movie_id;

    RETURN IFNULL(v_avg, 0.00);
END $$

-- ---------------------------------------------------------------------
-- Function 2: Calculate a user activity score
-- (weighted combination of ratings, watches, and favorites)
-- ---------------------------------------------------------------------
DROP FUNCTION IF EXISTS fn_user_activity_score $$
CREATE FUNCTION fn_user_activity_score (p_user_id INT)
RETURNS INT
NOT DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_ratings INT DEFAULT 0;
    DECLARE v_watches INT DEFAULT 0;
    DECLARE v_favorites INT DEFAULT 0;

    SELECT COUNT(*) INTO v_ratings FROM Ratings WHERE user_id = p_user_id;
    SELECT COUNT(*) INTO v_watches FROM Watch_History WHERE user_id = p_user_id;
    SELECT COUNT(*) INTO v_favorites FROM Favorites WHERE user_id = p_user_id;

    -- Weighting: a rating signals more engagement than a passive watch
    RETURN (v_ratings * 3) + (v_watches * 1) + (v_favorites * 2);
END $$

-- ---------------------------------------------------------------------
-- Function 3: Total watch time for a user (in minutes)
-- ---------------------------------------------------------------------
DROP FUNCTION IF EXISTS fn_total_watch_time $$
CREATE FUNCTION fn_total_watch_time (p_user_id INT)
RETURNS INT
NOT DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_total INT;

    SELECT SUM(watch_time_minutes) INTO v_total
    FROM Watch_History
    WHERE user_id = p_user_id;

    RETURN IFNULL(v_total, 0);
END $$

DELIMITER ;

-- ---------------------------------------------------------------------
-- Example usage:
-- SELECT fn_calculate_avg_rating(1);
-- SELECT fn_user_activity_score(1);
-- SELECT fn_total_watch_time(1);
-- SELECT user_id, fn_user_activity_score(user_id) AS score FROM Users ORDER BY score DESC LIMIT 5;
-- ---------------------------------------------------------------------
