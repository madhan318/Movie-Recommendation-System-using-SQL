-- =====================================================================
-- File: 06_intermediate_queries.sql
-- Purpose: Intermediate queries (JOIN, GROUP BY, HAVING, aggregation)
-- =====================================================================

USE movie_recommendation_db;

-- 1. Movies with average rating above 4
SELECT m.movie_id, m.title, ROUND(AVG(r.rating), 2) AS avg_rating, COUNT(r.rating_id) AS num_ratings
FROM Movies m
JOIN Ratings r ON r.movie_id = m.movie_id
GROUP BY m.movie_id, m.title
HAVING AVG(r.rating) > 4
ORDER BY avg_rating DESC;

-- 2. Most popular genres (by number of ratings across their movies)
SELECT g.genre_name, COUNT(r.rating_id) AS total_ratings
FROM Genres g
JOIN Movie_Genres mg ON mg.genre_id = g.genre_id
JOIN Ratings r ON r.movie_id = mg.movie_id
GROUP BY g.genre_name
ORDER BY total_ratings DESC;

-- 3. Movies with the highest number of ratings
SELECT m.title, COUNT(r.rating_id) AS num_ratings
FROM Movies m
JOIN Ratings r ON r.movie_id = m.movie_id
GROUP BY m.movie_id, m.title
ORDER BY num_ratings DESC
LIMIT 10;

-- 4. Top directors based on average rating of their movies (min 2 movies rated)
SELECT d.director_name, ROUND(AVG(r.rating), 2) AS avg_rating, COUNT(DISTINCT m.movie_id) AS movies_rated
FROM Directors d
JOIN Movies m ON m.director_id = d.director_id
JOIN Ratings r ON r.movie_id = m.movie_id
GROUP BY d.director_id, d.director_name
HAVING COUNT(DISTINCT m.movie_id) >= 2
ORDER BY avg_rating DESC
LIMIT 10;

-- 5. Actors appearing in the most movies
SELECT a.actor_name, COUNT(ma.movie_id) AS movie_count
FROM Actors a
JOIN Movie_Actors ma ON ma.actor_id = a.actor_id
GROUP BY a.actor_id, a.actor_name
ORDER BY movie_count DESC
LIMIT 10;

-- 6. Users who watched more than 20 movies (distinct movies)
SELECT u.user_id, u.first_name, u.last_name, COUNT(DISTINCT wh.movie_id) AS movies_watched
FROM Users u
JOIN Watch_History wh ON wh.user_id = u.user_id
GROUP BY u.user_id, u.first_name, u.last_name
HAVING COUNT(DISTINCT wh.movie_id) > 20
ORDER BY movies_watched DESC;

-- 7. Average movie duration by genre
SELECT g.genre_name, ROUND(AVG(m.duration), 1) AS avg_duration_minutes
FROM Genres g
JOIN Movie_Genres mg ON mg.genre_id = g.genre_id
JOIN Movies m ON m.movie_id = mg.movie_id
GROUP BY g.genre_name
ORDER BY avg_duration_minutes DESC;

-- 8. Movies released each year
SELECT release_year, COUNT(*) AS movies_released
FROM Movies
GROUP BY release_year
ORDER BY release_year;
