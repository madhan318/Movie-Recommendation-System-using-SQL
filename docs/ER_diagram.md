# Entity-Relationship Diagram

```mermaid
erDiagram
    USERS ||--o{ RATINGS : writes
    USERS ||--o{ WATCH_HISTORY : logs
    USERS ||--o{ FAVORITES : marks

    MOVIES ||--o{ RATINGS : receives
    MOVIES ||--o{ WATCH_HISTORY : appears_in
    MOVIES ||--o{ FAVORITES : is_favorited
    MOVIES }o--|| DIRECTORS : directed_by
    MOVIES ||--o{ MOVIE_ACTORS : casts
    MOVIES ||--o{ MOVIE_GENRES : tagged_with

    ACTORS ||--o{ MOVIE_ACTORS : acts_in
    GENRES ||--o{ MOVIE_GENRES : classifies

    MOVIES ||--o{ MOVIE_DELETION_LOG : logged_on_delete

    USERS {
        int user_id PK
        varchar first_name
        varchar last_name
        varchar email UK
        varchar country
        date date_joined
    }

    MOVIES {
        int movie_id PK
        varchar title
        smallint release_year
        smallint duration
        varchar language
        text description
        decimal imdb_rating
        int director_id FK
        decimal avg_rating "cached"
        int total_ratings "cached"
    }

    DIRECTORS {
        int director_id PK
        varchar director_name
        varchar country
    }

    ACTORS {
        int actor_id PK
        varchar actor_name
        date birth_date
    }

    MOVIE_ACTORS {
        int movie_id PK,FK
        int actor_id PK,FK
        varchar role_name
    }

    GENRES {
        int genre_id PK
        varchar genre_name UK
    }

    MOVIE_GENRES {
        int movie_id PK,FK
        int genre_id PK,FK
    }

    RATINGS {
        int rating_id PK
        int user_id FK
        int movie_id FK
        tinyint rating
        text review
        datetime rating_date
    }

    WATCH_HISTORY {
        int history_id PK
        int user_id FK
        int movie_id FK
        datetime watched_on
        smallint watch_time_minutes
    }

    FAVORITES {
        int favorite_id PK
        int user_id FK
        int movie_id FK
        datetime added_on
    }

    MOVIE_DELETION_LOG {
        int log_id PK
        int movie_id
        varchar title
        datetime deleted_on
        varchar deleted_by
    }
```
