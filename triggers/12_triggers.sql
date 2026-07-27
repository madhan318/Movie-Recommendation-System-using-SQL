-- =====================================================================
-- File: 12_triggers.sql
-- Purpose: Triggers for validation, automated maintenance, and auditing
-- =====================================================================

USE movie_recommendation_db;

DELIMITER $$

-- ---------------------------------------------------------------------
-- Trigger 1: Prevent duplicate ratings
-- Note: the UNIQUE constraint uq_user_movie_rating already enforces
-- this at the schema level. This trigger provides a friendlier,
-- explicit error message before the constraint would otherwise fire.
-- ---------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_prevent_duplicate_rating $$
CREATE TRIGGER trg_prevent_duplicate_rating
BEFORE INSERT ON Ratings
FOR EACH ROW
BEGIN
    IF EXISTS (
        SELECT 1 FROM Ratings
        WHERE user_id = NEW.user_id AND movie_id = NEW.movie_id
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'This user has already rated this movie.';
    END IF;
END $$

-- ---------------------------------------------------------------------
-- Trigger 2: Validate ratings before insert (defense in depth,
-- alongside the chk_rating_range CHECK constraint)
-- ---------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_validate_rating_before_insert $$
CREATE TRIGGER trg_validate_rating_before_insert
BEFORE INSERT ON Ratings
FOR EACH ROW
BEGIN
    IF NEW.rating < 1 OR NEW.rating > 5 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Rating must be between 1 and 5.';
    END IF;
END $$

-- ---------------------------------------------------------------------
-- Trigger 3: Automatically update movie average rating on INSERT
-- ---------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_update_movie_avg_rating_insert $$
CREATE TRIGGER trg_update_movie_avg_rating_insert
AFTER INSERT ON Ratings
FOR EACH ROW
BEGIN
    UPDATE Movies
    SET avg_rating = (SELECT ROUND(AVG(rating), 2) FROM Ratings WHERE movie_id = NEW.movie_id),
        total_ratings = (SELECT COUNT(*) FROM Ratings WHERE movie_id = NEW.movie_id)
    WHERE movie_id = NEW.movie_id;
END $$

-- ---------------------------------------------------------------------
-- Trigger 4: Automatically update movie average rating on UPDATE
-- ---------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_update_movie_avg_rating_update $$
CREATE TRIGGER trg_update_movie_avg_rating_update
AFTER UPDATE ON Ratings
FOR EACH ROW
BEGIN
    UPDATE Movies
    SET avg_rating = (SELECT ROUND(AVG(rating), 2) FROM Ratings WHERE movie_id = NEW.movie_id),
        total_ratings = (SELECT COUNT(*) FROM Ratings WHERE movie_id = NEW.movie_id)
    WHERE movie_id = NEW.movie_id;
END $$

-- ---------------------------------------------------------------------
-- Trigger 5: Automatically update movie average rating on DELETE
-- ---------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_update_movie_avg_rating_delete $$
CREATE TRIGGER trg_update_movie_avg_rating_delete
AFTER DELETE ON Ratings
FOR EACH ROW
BEGIN
    UPDATE Movies
    SET avg_rating = IFNULL((SELECT ROUND(AVG(rating), 2) FROM Ratings WHERE movie_id = OLD.movie_id), 0.00),
        total_ratings = (SELECT COUNT(*) FROM Ratings WHERE movie_id = OLD.movie_id)
    WHERE movie_id = OLD.movie_id;
END $$

-- ---------------------------------------------------------------------
-- Trigger 6: Log deleted movies into Movie_Deletion_Log
-- ---------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_log_deleted_movie $$
CREATE TRIGGER trg_log_deleted_movie
BEFORE DELETE ON Movies
FOR EACH ROW
BEGIN
    INSERT INTO Movie_Deletion_Log (movie_id, title, deleted_on, deleted_by)
    VALUES (OLD.movie_id, OLD.title, NOW(), CURRENT_USER());
END $$

DELIMITER ;
