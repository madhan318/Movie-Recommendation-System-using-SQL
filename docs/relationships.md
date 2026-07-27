# Database Relationship Explanation

## Overview
The schema is normalized to Third Normal Form (3NF). Every non-key
attribute depends on the whole primary key and nothing but the key,
which eliminates redundant data and update anomalies. The two
exceptions (`Movies.avg_rating`, `Movies.total_ratings`) are explicitly
documented denormalized cache columns, maintained automatically by
triggers, added deliberately for read performance on
recommendation-heavy queries.

## Core Relationships

| Relationship | Type | Description |
|---|---|---|
| Directors → Movies | 1 : M | One director can direct many movies; each movie has exactly one director. |
| Movies ↔ Actors | M : N | Resolved via `Movie_Actors`, which also carries the `role_name` attribute of that specific casting. |
| Movies ↔ Genres | M : N | Resolved via `Movie_Genres` (a movie can belong to multiple genres, a genre spans many movies). |
| Users → Ratings | 1 : M | A user can rate many movies; each rating row belongs to exactly one user. |
| Movies → Ratings | 1 : M | A movie can receive many ratings; each rating targets exactly one movie. |
| Users + Movies → Ratings | Composite unique | `uq_user_movie_rating` ensures a user can only rate a given movie once (enforced by both a UNIQUE constraint and a trigger). |
| Users → Watch_History | 1 : M | A user can have many watch sessions logged (including repeats of the same movie, to support re-watch/binge analytics). |
| Movies → Watch_History | 1 : M | A movie can be watched by many users, many times. |
| Users ↔ Movies (Favorites) | M : N | Resolved via `Favorites`; a user can favorite many movies, and a movie can be favorited by many users. Duplicate favorites are prevented by a UNIQUE constraint. |
| Movies → Movie_Deletion_Log | 1 : M (audit) | Every deleted movie is archived here by a `BEFORE DELETE` trigger, independent of the live schema, for auditing. |

## Why Junction Tables?
`Movie_Actors` and `Movie_Genres` resolve the two many-to-many
relationships in the schema. A composite primary key
(`movie_id, actor_id` / `movie_id, genre_id`) prevents duplicate
associations while keeping the junction tables themselves in 3NF -
`role_name` depends on the *combination* of movie and actor (an actor
might play a different role if they appeared in a hypothetical remake
represented as a separate movie row), not on either key alone.

## Cascading Rules
- `Movie_Actors`, `Movie_Genres`, `Ratings`, `Watch_History`, `Favorites`
  all cascade on `DELETE` from their parent `Movies` or `Users` row -
  removing a movie or user cleans up its dependent rows automatically.
- `Movies.director_id` uses `ON DELETE RESTRICT` - a director cannot be
  deleted while they still have movies attached, protecting historical
  catalogue data from silent loss. Reassign or delete the movies first.
- All foreign keys use `ON UPDATE CASCADE` so that if a surrogate key
  ever needed to change, dependent rows would follow automatically
  (in practice, AUTO_INCREMENT keys are never expected to change).

## Referential Integrity Aids
- `CHECK` constraints enforce valid ranges (`rating` 1-5, `release_year`
  1888-2100, `duration` > 0, `imdb_rating` 0-10).
- `UNIQUE` constraints prevent duplicate emails, duplicate genre names,
  duplicate user-movie rating pairs, and duplicate user-movie favorite
  pairs.
- Triggers add a second layer of validation/business-rule enforcement
  beyond what declarative constraints can express (e.g., friendlier
  error messages, automatic derived-value maintenance, audit logging).
