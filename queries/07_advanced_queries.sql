-- =====================================================================
-- File: 07_advanced_queries.sql
-- Purpose: Advanced SQL techniques - joins, set operators, subqueries,
--          CTEs (including recursive), and window functions.
-- =====================================================================

USE movie_recommendation_db;

-- ---------------------------------------------------------------------
-- 1. INNER JOIN: movies with their director
-- ---------------------------------------------------------------------
SELECT m.title, d.director_name
FROM Movies m
INNER JOIN Directors d ON d.director_id = m.director_id
ORDER BY m.title
LIMIT 20;

-- ---------------------------------------------------------------------
-- 2. LEFT JOIN: every movie, with rating count even if zero
-- ---------------------------------------------------------------------
SELECT m.title, COUNT(r.rating_id) AS num_ratings
FROM Movies m
LEFT JOIN Ratings r ON r.movie_id = m.movie_id
GROUP BY m.movie_id, m.title
ORDER BY num_ratings ASC;

-- ---------------------------------------------------------------------
-- 3. RIGHT JOIN: every genre, including ones with no assigned movies
--    (kept as a genuine RIGHT JOIN for demonstration purposes)
-- ---------------------------------------------------------------------
SELECT g.genre_name, m.title
FROM Movie_Genres mg
RIGHT JOIN Genres g ON g.genre_id = mg.genre_id
LEFT JOIN Movies m ON m.movie_id = mg.movie_id
ORDER BY g.genre_name;

-- ---------------------------------------------------------------------
-- 4. SELF JOIN: pairs of movies made by the same director (different movies)
-- ---------------------------------------------------------------------
SELECT m1.title AS movie_1, m2.title AS movie_2, d.director_name
FROM Movies m1
JOIN Movies m2 ON m1.director_id = m2.director_id AND m1.movie_id < m2.movie_id
JOIN Directors d ON d.director_id = m1.director_id
ORDER BY d.director_name
LIMIT 20;

-- ---------------------------------------------------------------------
-- 5. GROUP BY + HAVING: genres with more than 8 movies
-- ---------------------------------------------------------------------
SELECT g.genre_name, COUNT(mg.movie_id) AS movie_count
FROM Genres g
JOIN Movie_Genres mg ON mg.genre_id = g.genre_id
GROUP BY g.genre_name
HAVING COUNT(mg.movie_id) > 8
ORDER BY movie_count DESC;

-- ---------------------------------------------------------------------
-- 6. UNION: users who are either "highly active raters" (10+ ratings)
--    OR "highly active watchers" (20+ watch-history rows)
-- ---------------------------------------------------------------------
SELECT user_id, 'active_rater' AS reason FROM Ratings
GROUP BY user_id HAVING COUNT(*) >= 10
UNION
SELECT user_id, 'active_watcher' AS reason FROM Watch_History
GROUP BY user_id HAVING COUNT(*) >= 20;

-- ---------------------------------------------------------------------
-- 7. UNION ALL: combined list of movie titles from two rating buckets
--    (duplicates allowed on purpose, to contrast with UNION above)
-- ---------------------------------------------------------------------
SELECT title, 'high_rated' AS bucket FROM Movies WHERE avg_rating >= 4
UNION ALL
SELECT title, 'low_rated' AS bucket FROM Movies WHERE avg_rating < 2.5;

-- ---------------------------------------------------------------------
-- 8. CASE: bucket movies into rating tiers
-- ---------------------------------------------------------------------
SELECT title, avg_rating,
       CASE
           WHEN avg_rating >= 4.5 THEN 'Excellent'
           WHEN avg_rating >= 3.5 THEN 'Good'
           WHEN avg_rating >= 2.5 THEN 'Average'
           ELSE 'Below Average'
       END AS rating_tier
FROM Movies
ORDER BY avg_rating DESC;

-- ---------------------------------------------------------------------
-- 9. IFNULL: show 'No description available' where description is missing
-- ---------------------------------------------------------------------
SELECT title, IFNULL(description, 'No description available') AS description
FROM Movies
LIMIT 20;

-- ---------------------------------------------------------------------
-- 10. EXISTS: users who have rated at least one movie
-- ---------------------------------------------------------------------
SELECT u.user_id, u.first_name, u.last_name
FROM Users u
WHERE EXISTS (
    SELECT 1 FROM Ratings r WHERE r.user_id = u.user_id
);

-- ---------------------------------------------------------------------
-- 11. NOT EXISTS: users who have never rated a movie
-- ---------------------------------------------------------------------
SELECT u.user_id, u.first_name, u.last_name
FROM Users u
WHERE NOT EXISTS (
    SELECT 1 FROM Ratings r WHERE r.user_id = u.user_id
);

-- ---------------------------------------------------------------------
-- 12. Correlated subquery: movies rated above their director's average
-- ---------------------------------------------------------------------
SELECT m.title, m.avg_rating, m.director_id
FROM Movies m
WHERE m.avg_rating > (
    SELECT AVG(m2.avg_rating)
    FROM Movies m2
    WHERE m2.director_id = m.director_id
)
ORDER BY m.director_id;

-- ---------------------------------------------------------------------
-- 13. CTE: top 10 movies by average rating (min 3 ratings)
-- ---------------------------------------------------------------------
WITH RankedMovies AS (
    SELECT m.title, m.avg_rating, m.total_ratings
    FROM Movies m
    WHERE m.total_ratings >= 3
)
SELECT title, avg_rating, total_ratings
FROM RankedMovies
ORDER BY avg_rating DESC
LIMIT 10;

-- ---------------------------------------------------------------------
-- 14. Recursive CTE: generate a month sequence for the last 12 months
--     (used by monthly trend / watch-statistics reports)
-- ---------------------------------------------------------------------
WITH RECURSIVE MonthSeries AS (
    SELECT DATE_FORMAT(DATE_SUB(CURRENT_DATE, INTERVAL 11 MONTH), '%Y-%m-01') AS month_start
    UNION ALL
    SELECT DATE_ADD(month_start, INTERVAL 1 MONTH)
    FROM MonthSeries
    WHERE month_start < DATE_FORMAT(CURRENT_DATE, '%Y-%m-01')
)
SELECT ms.month_start,
       COUNT(wh.history_id) AS watch_events
FROM MonthSeries ms
LEFT JOIN Watch_History wh
       ON DATE_FORMAT(wh.watched_on, '%Y-%m-01') = ms.month_start
GROUP BY ms.month_start
ORDER BY ms.month_start;

-- ---------------------------------------------------------------------
-- 15. Window Functions
-- ---------------------------------------------------------------------

-- ROW_NUMBER(): rank each user's ratings chronologically
SELECT user_id, movie_id, rating, rating_date,
       ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY rating_date) AS rating_sequence
FROM Ratings;

-- RANK(): rank movies by avg_rating (ties share rank, gaps follow)
SELECT title, avg_rating,
       RANK() OVER (ORDER BY avg_rating DESC) AS rating_rank
FROM Movies;

-- DENSE_RANK(): rank directors by average movie rating without gaps
SELECT d.director_name, ROUND(AVG(m.avg_rating), 2) AS avg_director_rating,
       DENSE_RANK() OVER (ORDER BY AVG(m.avg_rating) DESC) AS director_rank
FROM Directors d
JOIN Movies m ON m.director_id = d.director_id
GROUP BY d.director_id, d.director_name;

-- LAG()/LEAD(): compare each rating a user gave to their previous/next rating
SELECT user_id, movie_id, rating, rating_date,
       LAG(rating) OVER (PARTITION BY user_id ORDER BY rating_date)  AS previous_rating,
       LEAD(rating) OVER (PARTITION BY user_id ORDER BY rating_date) AS next_rating
FROM Ratings;

-- NTILE(): split movies into 4 quality quartiles by avg_rating
SELECT title, avg_rating,
       NTILE(4) OVER (ORDER BY avg_rating DESC) AS quality_quartile
FROM Movies;
