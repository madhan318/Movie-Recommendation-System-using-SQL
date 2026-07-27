-- =====================================================================
-- File: 05_basic_queries.sql
-- Purpose: Beginner-level queries (simple SELECT, WHERE, ORDER BY)
-- =====================================================================

USE movie_recommendation_db;

-- 1. Display all movies
SELECT movie_id, title, release_year, duration, language, imdb_rating
FROM Movies
ORDER BY title;

-- 2. Search movies by title (partial match, case-insensitive)
SELECT movie_id, title, release_year, language
FROM Movies
WHERE title LIKE CONCAT('%', 'The', '%');

-- 3. Movies released after a specific year
SELECT title, release_year, imdb_rating
FROM Movies
WHERE release_year > 2015
ORDER BY release_year DESC;

-- 4. Movies in a specific language
SELECT title, release_year, language
FROM Movies
WHERE language = 'English'
ORDER BY release_year DESC;

-- 5. Users from a particular country
SELECT user_id, first_name, last_name, country, date_joined
FROM Users
WHERE country = 'India'
ORDER BY date_joined;
