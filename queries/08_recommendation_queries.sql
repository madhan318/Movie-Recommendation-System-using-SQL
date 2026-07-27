-- =====================================================================
-- File: 08_recommendation_queries.sql
-- Purpose: Core recommendation-engine style analytical queries.
-- Replace @target_user with any real user_id (1-100) when running.
-- =====================================================================

USE movie_recommendation_db;

SET @target_user = 1;

-- ---------------------------------------------------------------------
-- 1. Recommend movies from genres the user rates highly (avg >= 4)
--    that the user has NOT yet rated.
-- ---------------------------------------------------------------------
SELECT DISTINCT m.movie_id, m.title, m.avg_rating
FROM Movies m
JOIN Movie_Genres mg ON mg.movie_id = m.movie_id
WHERE mg.genre_id IN (
    SELECT mg2.genre_id
    FROM Ratings r
    JOIN Movie_Genres mg2 ON mg2.movie_id = r.movie_id
    WHERE r.user_id = @target_user AND r.rating >= 4
)
AND NOT EXISTS (
    SELECT 1 FROM Ratings r2
    WHERE r2.user_id = @target_user AND r2.movie_id = m.movie_id
)
ORDER BY m.avg_rating DESC
LIMIT 10;

-- ---------------------------------------------------------------------
-- 2. Recommend the highest-rated movies not yet watched by a user
-- ---------------------------------------------------------------------
SELECT m.movie_id, m.title, m.avg_rating, m.total_ratings
FROM Movies m
WHERE m.movie_id NOT IN (
    SELECT wh.movie_id FROM Watch_History wh WHERE wh.user_id = @target_user
)
AND m.total_ratings >= 3
ORDER BY m.avg_rating DESC
LIMIT 10;

-- ---------------------------------------------------------------------
-- 3. Find users with similar rating behaviour to the target user
--    (measured by number of movies both users rated similarly, +/-1 star)
-- ---------------------------------------------------------------------
SELECT r2.user_id AS similar_user, COUNT(*) AS shared_similar_ratings
FROM Ratings r1
JOIN Ratings r2
     ON r1.movie_id = r2.movie_id
    AND r1.user_id = @target_user
    AND r2.user_id <> @target_user
    AND ABS(r1.rating - r2.rating) <= 1
GROUP BY r2.user_id
ORDER BY shared_similar_ratings DESC
LIMIT 10;

-- ---------------------------------------------------------------------
-- 4. Recommend movies liked (rating >= 4) by similar users,
--    that the target user hasn't rated yet (simple collaborative filter)
-- ---------------------------------------------------------------------
WITH SimilarUsers AS (
    SELECT r2.user_id
    FROM Ratings r1
    JOIN Ratings r2
         ON r1.movie_id = r2.movie_id
        AND r1.user_id = @target_user
        AND r2.user_id <> @target_user
        AND ABS(r1.rating - r2.rating) <= 1
    GROUP BY r2.user_id
    ORDER BY COUNT(*) DESC
    LIMIT 10
)
SELECT m.movie_id, m.title, COUNT(*) AS liked_by_similar_users, AVG(r.rating) AS avg_from_similar_users
FROM Ratings r
JOIN SimilarUsers su ON su.user_id = r.user_id
JOIN Movies m ON m.movie_id = r.movie_id
WHERE r.rating >= 4
AND m.movie_id NOT IN (
    SELECT movie_id FROM Ratings WHERE user_id = @target_user
)
GROUP BY m.movie_id, m.title
ORDER BY liked_by_similar_users DESC, avg_from_similar_users DESC
LIMIT 10;

-- ---------------------------------------------------------------------
-- 5. Most trending movies this month (by watch-history activity)
-- ---------------------------------------------------------------------
SELECT m.movie_id, m.title, COUNT(wh.history_id) AS watches_this_month
FROM Movies m
JOIN Watch_History wh ON wh.movie_id = m.movie_id
WHERE wh.watched_on >= DATE_FORMAT(CURRENT_DATE, '%Y-%m-01')
GROUP BY m.movie_id, m.title
ORDER BY watches_this_month DESC
LIMIT 10;

-- ---------------------------------------------------------------------
-- 6. Top-rated movie in each genre (window function approach)
-- ---------------------------------------------------------------------
WITH GenreRanked AS (
    SELECT g.genre_name, m.title, m.avg_rating,
           RANK() OVER (PARTITION BY g.genre_id ORDER BY m.avg_rating DESC) AS genre_rank
    FROM Genres g
    JOIN Movie_Genres mg ON mg.genre_id = g.genre_id
    JOIN Movies m ON m.movie_id = mg.movie_id
)
SELECT genre_name, title, avg_rating
FROM GenreRanked
WHERE genre_rank = 1
ORDER BY genre_name;

-- ---------------------------------------------------------------------
-- 7. Hidden gems: high average rating but few reviews (under-the-radar)
-- ---------------------------------------------------------------------
SELECT title, avg_rating, total_ratings
FROM Movies
WHERE avg_rating >= 4.2 AND total_ratings BETWEEN 1 AND 3
ORDER BY avg_rating DESC;

-- ---------------------------------------------------------------------
-- 8. Most binge-watched movies (highest total watch_time_minutes logged)
-- ---------------------------------------------------------------------
SELECT m.title, SUM(wh.watch_time_minutes) AS total_minutes_watched, COUNT(*) AS watch_sessions
FROM Movies m
JOIN Watch_History wh ON wh.movie_id = m.movie_id
GROUP BY m.movie_id, m.title
ORDER BY total_minutes_watched DESC
LIMIT 10;

-- ---------------------------------------------------------------------
-- 9. Most re-watched movies (users with multiple watch-history entries
--    for the same movie)
-- ---------------------------------------------------------------------
SELECT m.title, wh.user_id, COUNT(*) AS times_watched
FROM Watch_History wh
JOIN Movies m ON m.movie_id = wh.movie_id
GROUP BY m.movie_id, m.title, wh.user_id
HAVING COUNT(*) > 1
ORDER BY times_watched DESC
LIMIT 10;

-- ---------------------------------------------------------------------
-- 10. Most active users (combined rating + watch + favorite activity)
-- ---------------------------------------------------------------------
SELECT u.user_id, u.first_name, u.last_name,
       COUNT(DISTINCT r.rating_id)  AS ratings_given,
       COUNT(DISTINCT wh.history_id) AS movies_watched,
       COUNT(DISTINCT f.favorite_id) AS favorites_added,
       (COUNT(DISTINCT r.rating_id) + COUNT(DISTINCT wh.history_id) + COUNT(DISTINCT f.favorite_id)) AS activity_score
FROM Users u
LEFT JOIN Ratings r       ON r.user_id = u.user_id
LEFT JOIN Watch_History wh ON wh.user_id = u.user_id
LEFT JOIN Favorites f     ON f.user_id = u.user_id
GROUP BY u.user_id, u.first_name, u.last_name
ORDER BY activity_score DESC
LIMIT 10;
