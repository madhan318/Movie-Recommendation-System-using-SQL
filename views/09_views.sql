-- =====================================================================
-- File: 09_views.sql
-- Purpose: Reusable views for common reporting and analytics access
-- =====================================================================

USE movie_recommendation_db;

-- ---------------------------------------------------------------------
-- View 1: Top Rated Movies (min 3 ratings, avg >= 4)
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_top_rated_movies AS
SELECT m.movie_id, m.title, m.release_year, m.avg_rating, m.total_ratings
FROM Movies m
WHERE m.total_ratings >= 3 AND m.avg_rating >= 4
ORDER BY m.avg_rating DESC;

-- ---------------------------------------------------------------------
-- View 2: Popular Movies (by total watch-history activity)
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_popular_movies AS
SELECT m.movie_id, m.title,
       COUNT(wh.history_id) AS total_watches,
       SUM(wh.watch_time_minutes) AS total_minutes_watched
FROM Movies m
JOIN Watch_History wh ON wh.movie_id = m.movie_id
GROUP BY m.movie_id, m.title
ORDER BY total_watches DESC;

-- ---------------------------------------------------------------------
-- View 3: User Activity Summary
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_user_activity_summary AS
SELECT u.user_id, u.first_name, u.last_name, u.country,
       COUNT(DISTINCT r.rating_id)   AS total_ratings_given,
       COUNT(DISTINCT wh.history_id) AS total_watch_events,
       COUNT(DISTINCT f.favorite_id) AS total_favorites
FROM Users u
LEFT JOIN Ratings r        ON r.user_id = u.user_id
LEFT JOIN Watch_History wh ON wh.user_id = u.user_id
LEFT JOIN Favorites f      ON f.user_id = u.user_id
GROUP BY u.user_id, u.first_name, u.last_name, u.country;

-- ---------------------------------------------------------------------
-- View 4: Director Statistics
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_director_statistics AS
SELECT d.director_id, d.director_name, d.country,
       COUNT(DISTINCT m.movie_id) AS total_movies,
       ROUND(AVG(m.avg_rating), 2) AS avg_rating_across_movies
FROM Directors d
JOIN Movies m ON m.director_id = d.director_id
GROUP BY d.director_id, d.director_name, d.country;

-- ---------------------------------------------------------------------
-- View 5: Genre Statistics
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_genre_statistics AS
SELECT g.genre_id, g.genre_name,
       COUNT(DISTINCT mg.movie_id) AS total_movies,
       ROUND(AVG(m.avg_rating), 2) AS avg_rating,
       SUM(m.total_ratings) AS total_ratings_in_genre
FROM Genres g
JOIN Movie_Genres mg ON mg.genre_id = g.genre_id
JOIN Movies m ON m.movie_id = mg.movie_id
GROUP BY g.genre_id, g.genre_name;
