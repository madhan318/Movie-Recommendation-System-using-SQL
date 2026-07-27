-- =====================================================================
-- File: 03_indexes.sql
-- Purpose: Indexes on frequently searched / joined / filtered columns.
-- Note: PRIMARY KEY, UNIQUE, and FK columns are already indexed
-- automatically by InnoDB; the indexes below target additional
-- lookup and reporting patterns.
-- =====================================================================

USE movie_recommendation_db;

-- Movies: searched by title, filtered by year/language, sorted by rating
CREATE INDEX idx_movies_title        ON Movies(title);
CREATE INDEX idx_movies_release_year ON Movies(release_year);
CREATE INDEX idx_movies_language     ON Movies(language);
CREATE INDEX idx_movies_avg_rating   ON Movies(avg_rating);
CREATE INDEX idx_movies_director     ON Movies(director_id);

-- Users: filtered by country, sorted by join date
CREATE INDEX idx_users_country      ON Users(country);
CREATE INDEX idx_users_date_joined  ON Users(date_joined);

-- Ratings: joins + date-range trend queries
CREATE INDEX idx_ratings_movie_id    ON Ratings(movie_id);
CREATE INDEX idx_ratings_user_id     ON Ratings(user_id);
CREATE INDEX idx_ratings_rating_date ON Ratings(rating_date);

-- Watch_History: joins + "trending this month" / binge queries
CREATE INDEX idx_wh_user_id    ON Watch_History(user_id);
CREATE INDEX idx_wh_movie_id   ON Watch_History(movie_id);
CREATE INDEX idx_wh_watched_on ON Watch_History(watched_on);

-- Favorites: joins
CREATE INDEX idx_fav_user_id  ON Favorites(user_id);
CREATE INDEX idx_fav_movie_id ON Favorites(movie_id);

-- Actors / Directors: name lookups
CREATE INDEX idx_actors_name    ON Actors(actor_name);
CREATE INDEX idx_directors_name ON Directors(director_name);

-- Composite index supporting "genre popularity" / catalogue browsing joins
CREATE INDEX idx_mg_genre_id ON Movie_Genres(genre_id);
CREATE INDEX idx_ma_actor_id ON Movie_Actors(actor_id);
