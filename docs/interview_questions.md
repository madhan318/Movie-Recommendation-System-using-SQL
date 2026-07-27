# Suggested Interview Questions Based on This Project

## Database Design
1. Why is the database normalized to 3NF, and where does this project
   intentionally deviate from strict normalization? Justify the tradeoff.
2. Walk through how `Movie_Actors` and `Movie_Genres` resolve
   many-to-many relationships. Why does `role_name` belong on the
   junction table rather than on `Actors` or `Movies`?
3. What's the difference between `ON DELETE CASCADE` and
   `ON DELETE RESTRICT`, and why does `Movies.director_id` use RESTRICT
   while `Ratings.movie_id` uses CASCADE?
4. How would you model a scenario where a movie has multiple versions
   (director's cut, theatrical cut) without violating 3NF?

## SQL Querying
5. Explain the difference between `RANK()`, `DENSE_RANK()`, and
   `ROW_NUMBER()`. Give a scenario from this schema where each is the
   correct choice.
6. When would you use a correlated subquery instead of a JOIN, and what
   are the performance implications?
7. What's the difference between `UNION` and `UNION ALL`? Which is
   generally faster, and why?
8. Explain the recursive CTE used to generate the month series for the
   monthly watch statistics report. How would you adapt it to generate
   a daily series instead?
9. Why does `LIKE '%text%'` fail to use a B-tree index while
   `LIKE 'text%'` can? What alternative would you reach for if
   free-text search became a core feature?

## Recommendation Logic
10. Describe how the "recommend movies from genres the user rates
    highly" query works end-to-end, including the subqueries involved.
11. How does the simple collaborative-filtering query in this project
    approximate "users with similar rating behaviour"? What are its
    limitations compared to a proper similarity metric (e.g., cosine
    similarity, Pearson correlation)?
12. How would you distinguish "hidden gems" from "movies nobody has
    watched"? What threshold logic was used here, and how would you
    tune it?

## Performance & Optimization
13. Walk through the EXPLAIN output before and after adding an index on
    `Movies.title`. What do the `type`, `key`, and `rows` columns tell you?
14. Why are `Movies.avg_rating` and `Movies.total_ratings` stored as
    cached columns instead of computed on every read? What's the
    tradeoff, and how is consistency maintained?
15. What indexes would you add if the platform needed to support
    filtering movies by `release_year` AND `language` together at high
    volume? Why might a composite index outperform two separate ones
    for that query?

## Triggers, Procedures & Transactions
16. Why does this project enforce "no duplicate ratings" both via a
    UNIQUE constraint and a trigger? Isn't that redundant?
17. Walk through what happens, step by step, when a rating is inserted
    - which triggers fire and in what order?
18. Explain the purpose of `SAVEPOINT` in the transactions demo. When
    would you use it instead of a full `ROLLBACK`?
19. What's the risk of putting business logic in stored procedures vs.
    the application layer? When does each approach make more sense?

## Scaling & Real-World Extension
20. If this platform grew to 50 million users and 10 million ratings,
    which parts of this schema or these queries would you expect to
    become bottlenecks first, and how would you address them
    (partitioning, read replicas, caching layer, materialized views)?
