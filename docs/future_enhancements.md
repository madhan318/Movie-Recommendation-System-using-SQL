# Future Enhancements

## AI & Machine Learning
- **AI-powered recommendations**: replace the rule-based recommendation
  queries with a trained model (e.g., matrix factorization, a
  two-tower neural retrieval model) served via an inference API, with
  the SQL layer providing training data extracts and feature tables.
- **Collaborative filtering**: extend the "similar users" query into a
  proper item-item or user-item collaborative filtering pipeline
  (cosine similarity or ALS-based matrix factorization) instead of the
  simplified "shared rating similarity" heuristic used here.
- **Content-based filtering**: incorporate movie metadata (genre
  vectors, cast/crew embeddings, description text embeddings) to
  recommend movies similar in content to ones a user already likes,
  complementing collaborative signals for the cold-start problem.
- **Sentiment analysis of reviews**: run NLP sentiment scoring over the
  free-text `Ratings.review` column and store a derived
  `sentiment_score` to cross-check against the numeric `rating`, surface
  mismatches (e.g., 5-star rating with a critical review), and enrich
  recommendation signals.
- **Hybrid recommender**: blend collaborative, content-based, and
  popularity/trending signals with configurable weights, A/B tested
  against engagement metrics.

## Analytics & BI
- **Dashboard integration**: connect this schema to Power BI or Tableau
  for real-time executive dashboards covering engagement, retention,
  content performance, and genre trends.
- **Data warehouse / star schema**: build a downstream analytics
  warehouse (fact tables for ratings/watch events, dimension tables for
  users/movies/time) optimized for OLAP queries, separate from this
  OLTP schema.
- **Cohort & retention analysis**: track user cohorts by `date_joined`
  and measure watch/rating activity decay over time.

## Platform Features
- **Personalized notifications**: trigger-based or event-driven alerts
  when a followed director/actor releases a new movie, or when a
  favorited movie's average rating changes significantly.
- **Watchlists**: a dedicated `Watchlist` table (distinct from
  `Favorites`) for "want to watch" vs. "loved this" semantics.
- **Multi-profile accounts**: support household accounts with multiple
  viewer profiles under one `Users` record, similar to major streaming
  platforms.
- **Subtitles / audio tracks**: normalize `Movies.language` into a
  `Movie_Languages` junction table to support multiple audio/subtitle
  tracks per movie instead of a single language field.

## Engineering & Scale
- **Read replicas & caching**: introduce a caching layer (e.g., Redis)
  for hot reads like "top rated movies" and "trending this month," with
  the existing triggers as the source-of-truth invalidation signal.
- **Partitioning**: partition `Ratings` and `Watch_History` by date
  range as data volume grows, to keep trend queries performant.
- **Full-text search**: add a `FULLTEXT` index on `Movies.title` and
  `Movies.description` to properly support free-text search instead of
  relying on `LIKE '%...%'`.
- **Event streaming**: emit rating/watch events to a message queue
  (Kafka/Kinesis) for real-time recommendation feature updates instead
  of only batch/nightly recomputation.
