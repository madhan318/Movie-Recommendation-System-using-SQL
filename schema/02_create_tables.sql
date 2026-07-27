-- =====================================================================
-- Movie Recommendation Database System
-- File: 02_create_tables.sql
-- Purpose: Create all core tables, normalized to 3NF, with PK/FK,
--          UNIQUE, CHECK constraints and cascading rules.
-- =====================================================================

USE movie_recommendation_db;

-- ---------------------------------------------------------------------
-- 1. DIRECTORS
-- ---------------------------------------------------------------------
CREATE TABLE Directors (
    director_id     INT AUTO_INCREMENT PRIMARY KEY,
    director_name   VARCHAR(150) NOT NULL,
    country         VARCHAR(80)  NOT NULL,
    CONSTRAINT uq_director_name_country UNIQUE (director_name, country)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 2. ACTORS
-- ---------------------------------------------------------------------
CREATE TABLE Actors (
    actor_id        INT AUTO_INCREMENT PRIMARY KEY,
    actor_name      VARCHAR(150) NOT NULL,
    birth_date      DATE NOT NULL
    -- Note: a CHECK constraint validating birth_date against CURRENT_DATE
    -- is intentionally omitted here because MySQL 8.0 disallows
    -- non-deterministic functions (e.g. CURRENT_DATE) inside CHECK
    -- expressions. That validation belongs in the application layer or
    -- a BEFORE INSERT trigger if needed.
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 3. GENRES
-- ---------------------------------------------------------------------
CREATE TABLE Genres (
    genre_id        INT AUTO_INCREMENT PRIMARY KEY,
    genre_name      VARCHAR(60) NOT NULL,
    CONSTRAINT uq_genre_name UNIQUE (genre_name)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 4. USERS
-- ---------------------------------------------------------------------
CREATE TABLE Users (
    user_id         INT AUTO_INCREMENT PRIMARY KEY,
    first_name      VARCHAR(60)  NOT NULL,
    last_name       VARCHAR(60)  NOT NULL,
    email           VARCHAR(150) NOT NULL,
    country         VARCHAR(80)  NOT NULL,
    date_joined     DATE NOT NULL DEFAULT (CURRENT_DATE),
    CONSTRAINT uq_users_email UNIQUE (email)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 5. MOVIES
-- Note: avg_rating / total_ratings are intentionally denormalized
-- cache columns (maintained by triggers) to speed up read-heavy
-- recommendation queries. The single source of truth remains the
-- Ratings table; these columns are derived data, not independent facts,
-- so 3NF is preserved for all "real" attributes.
-- ---------------------------------------------------------------------
CREATE TABLE Movies (
    movie_id        INT AUTO_INCREMENT PRIMARY KEY,
    title           VARCHAR(200) NOT NULL,
    release_year    SMALLINT NOT NULL,
    duration        SMALLINT NOT NULL COMMENT 'duration in minutes',
    language        VARCHAR(50) NOT NULL,
    description     TEXT,
    imdb_rating     DECIMAL(3,1) DEFAULT NULL,
    director_id     INT NOT NULL,
    avg_rating      DECIMAL(3,2) NOT NULL DEFAULT 0.00 COMMENT 'cached, trigger-maintained',
    total_ratings   INT NOT NULL DEFAULT 0 COMMENT 'cached, trigger-maintained',
    CONSTRAINT fk_movies_director FOREIGN KEY (director_id)
        REFERENCES Directors(director_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_release_year CHECK (release_year BETWEEN 1888 AND 2100),
    CONSTRAINT chk_duration CHECK (duration > 0),
    CONSTRAINT chk_imdb_rating CHECK (imdb_rating BETWEEN 0 AND 10)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 6. MOVIE_ACTORS (Many-to-Many: Movies <-> Actors)
-- ---------------------------------------------------------------------
CREATE TABLE Movie_Actors (
    movie_id        INT NOT NULL,
    actor_id        INT NOT NULL,
    role_name       VARCHAR(150) NOT NULL,
    PRIMARY KEY (movie_id, actor_id),
    CONSTRAINT fk_ma_movie FOREIGN KEY (movie_id)
        REFERENCES Movies(movie_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_ma_actor FOREIGN KEY (actor_id)
        REFERENCES Actors(actor_id)
        ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 7. MOVIE_GENRES (Many-to-Many: Movies <-> Genres)
-- ---------------------------------------------------------------------
CREATE TABLE Movie_Genres (
    movie_id        INT NOT NULL,
    genre_id        INT NOT NULL,
    PRIMARY KEY (movie_id, genre_id),
    CONSTRAINT fk_mg_movie FOREIGN KEY (movie_id)
        REFERENCES Movies(movie_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_mg_genre FOREIGN KEY (genre_id)
        REFERENCES Genres(genre_id)
        ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 8. RATINGS
-- ---------------------------------------------------------------------
CREATE TABLE Ratings (
    rating_id       INT AUTO_INCREMENT PRIMARY KEY,
    user_id         INT NOT NULL,
    movie_id        INT NOT NULL,
    rating          TINYINT NOT NULL,
    review          TEXT,
    rating_date     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_ratings_user FOREIGN KEY (user_id)
        REFERENCES Users(user_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_ratings_movie FOREIGN KEY (movie_id)
        REFERENCES Movies(movie_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT uq_user_movie_rating UNIQUE (user_id, movie_id),
    CONSTRAINT chk_rating_range CHECK (rating BETWEEN 1 AND 5)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 9. WATCH_HISTORY
-- ---------------------------------------------------------------------
CREATE TABLE Watch_History (
    history_id          INT AUTO_INCREMENT PRIMARY KEY,
    user_id             INT NOT NULL,
    movie_id            INT NOT NULL,
    watched_on          DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    watch_time_minutes  SMALLINT NOT NULL,
    CONSTRAINT fk_wh_user FOREIGN KEY (user_id)
        REFERENCES Users(user_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_wh_movie FOREIGN KEY (movie_id)
        REFERENCES Movies(movie_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT chk_watch_time CHECK (watch_time_minutes > 0)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 10. FAVORITES
-- ---------------------------------------------------------------------
CREATE TABLE Favorites (
    favorite_id     INT AUTO_INCREMENT PRIMARY KEY,
    user_id         INT NOT NULL,
    movie_id        INT NOT NULL,
    added_on        DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_fav_user FOREIGN KEY (user_id)
        REFERENCES Users(user_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_fav_movie FOREIGN KEY (movie_id)
        REFERENCES Movies(movie_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT uq_user_movie_favorite UNIQUE (user_id, movie_id)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 11. MOVIE_DELETION_LOG (supports the "log deleted movies" trigger)
-- ---------------------------------------------------------------------
CREATE TABLE Movie_Deletion_Log (
    log_id          INT AUTO_INCREMENT PRIMARY KEY,
    movie_id        INT NOT NULL,
    title           VARCHAR(200) NOT NULL,
    deleted_on      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    deleted_by      VARCHAR(100) NOT NULL DEFAULT (CURRENT_USER())
) ENGINE=InnoDB;
