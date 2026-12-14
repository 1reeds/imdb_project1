-- data cleaning to find films that fit chosen criteria
SELECT COUNT(*)
FROM`da-learning-515114`.imdb1.raw_title_basics_movies AS b
JOIN `da-learning-515114`.imdb1.raw_title_ratings AS r ON b.tconst = r.tconst
WHERE isAdult = '0'
  AND SAFE_CAST(b.startYear as INT64) BETWEEN 1990 AND 2024
  AND SAFE_CAST(r.numVotes AS INT64) >= 500
  AND (b.genres IS NULL OR b.genres NOT LIKE '%Documentary%');

-- Check: qualifying movies with NULL year. Result: 0 movies
SELECT COUNT(*)
FROM`da-learning-515114`.imdb1.raw_title_basics_movies AS b
JOIN `da-learning-515114`.imdb1.raw_title_ratings AS r ON b.tconst = r.tconst
WHERE isAdult = '0'
  AND b.startYear IS NULL
  AND SAFE_CAST(r.numVotes AS INT64) >= 500
  AND (b.genres IS NULL OR b.genres NOT LIKE '%Documentary%');


-- save the clean movie table 
CREATE OR REPLACE TABLE `da-learning-515114.imdb1.clean_movies` AS
SELECT
  b.tconst,
  b.primaryTitle,
  SAFE_CAST(b.startYear AS INT64)        AS release_year,
  b.genres,
  SAFE_CAST(r.averageRating AS FLOAT64)  AS rating,
  SAFE_CAST(r.numVotes AS INT64)         AS votes
FROM `da-learning-515114`.imdb1.raw_title_basics_movies AS b
JOIN `da-learning-515114`.imdb1.raw_title_ratings AS r ON b.tconst = r.tconst
WHERE b.isAdult = '0'
  AND SAFE_CAST(b.startYear AS INT64) BETWEEN 1990 AND 2024
  AND SAFE_CAST(r.numVotes AS INT64) >= 500
  AND (b.genres IS NULL OR b.genres NOT LIKE '%Documentary%');

-- checking again on movie count
SELECT COUNT(*) AS movies, MIN(release_year) AS first_year, MAX(release_year) AS last_year
FROM `da-learning-515114.imdb1.clean_movies`;

-- save one row per movie per director 
CREATE OR REPLACE TABLE `da-learning-515114.imdb1.movie_directors` AS
SELECT
  m.tconst,
  m.primaryTitle,
  m.release_year,
  m.rating,
  m.votes,
  director_id
FROM `da-learning-515114.imdb1.clean_movies` AS m
JOIN `da-learning-515114.imdb1.raw_title_crew` AS c ON m.tconst = c.tconst
CROSS JOIN UNNEST(SPLIT(c.directors, ',')) AS director_id
WHERE c.directors != r'\N';

-- Check rows, movies, director counts
SELECT COUNT(*) AS rows_total, COUNT(DISTINCT tconst) AS movies,
       COUNT(DISTINCT director_id) AS directors
FROM `da-learning-515114.imdb1.movie_directors`;