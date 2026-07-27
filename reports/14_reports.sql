-- =====================================================================
-- File: 14_reports.sql
-- Purpose: Business-facing reports built on top of the schema/views
-- =====================================================================

USE movie_recommendation_db;

-- ---------------------------------------------------------------------
-- Report 1: Top 10 movies (by average rating, min 3 ratings)
-- ---------------------------------------------------------------------
SELECT title, avg_rating, total_ratings
FROM vw_top_rated_movies
LIMIT 10;

-- ---------------------------------------------------------------------
-- Report 2: Top 10 actors (by number of movie appearances)
-- ---------------------------------------------------------------------
SELECT a.actor_name, COUNT(ma.movie_id) AS appearances
FROM Actors a
JOIN Movie_Actors ma ON ma.actor_id = a.actor_id
GROUP BY a.actor_id, a.actor_name
ORDER BY appearances DESC
LIMIT 10;

-- ---------------------------------------------------------------------
-- Report 3: Top directors (by average rating across their movies)
-- ---------------------------------------------------------------------
SELECT director_name, country, total_movies, avg_rating_across_movies
FROM vw_director_statistics
ORDER BY avg_rating_across_movies DESC
LIMIT 10;

-- ---------------------------------------------------------------------
-- Report 4: Genre popularity (by total ratings received)
-- ---------------------------------------------------------------------
SELECT genre_name, total_movies, avg_rating, total_ratings_in_genre
FROM vw_genre_statistics
ORDER BY total_ratings_in_genre DESC;

-- ---------------------------------------------------------------------
-- Report 5: User engagement (top 20 by activity score)
-- ---------------------------------------------------------------------
SELECT user_id, first_name, last_name, country,
       total_ratings_given, total_watch_events, total_favorites,
       (total_ratings_given + total_watch_events + total_favorites) AS engagement_score
FROM vw_user_activity_summary
ORDER BY engagement_score DESC
LIMIT 20;

-- ---------------------------------------------------------------------
-- Report 6: Monthly watch statistics (last 12 months)
-- ---------------------------------------------------------------------
WITH RECURSIVE MonthSeries AS (
    SELECT DATE_FORMAT(DATE_SUB(CURRENT_DATE, INTERVAL 11 MONTH), '%Y-%m-01') AS month_start
    UNION ALL
    SELECT DATE_ADD(month_start, INTERVAL 1 MONTH)
    FROM MonthSeries
    WHERE month_start < DATE_FORMAT(CURRENT_DATE, '%Y-%m-01')
)
SELECT ms.month_start,
       COUNT(wh.history_id) AS total_watches,
       SUM(wh.watch_time_minutes) AS total_minutes
FROM MonthSeries ms
LEFT JOIN Watch_History wh
       ON DATE_FORMAT(wh.watched_on, '%Y-%m-01') = ms.month_start
GROUP BY ms.month_start
ORDER BY ms.month_start;

-- ---------------------------------------------------------------------
-- Report 7: Rating distribution (how many 1-star, 2-star ... 5-star)
-- ---------------------------------------------------------------------
SELECT rating, COUNT(*) AS num_ratings,
       ROUND(100 * COUNT(*) / (SELECT COUNT(*) FROM Ratings), 2) AS pct_of_total
FROM Ratings
GROUP BY rating
ORDER BY rating;

-- ---------------------------------------------------------------------
-- Report 8: Country-wise users
-- ---------------------------------------------------------------------
SELECT country, COUNT(*) AS total_users
FROM Users
GROUP BY country
ORDER BY total_users DESC;
