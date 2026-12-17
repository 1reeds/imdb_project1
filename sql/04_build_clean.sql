-- 04_build_clean.sql
-- raw tables -> clean tables. the filters come from data_decisions.md

-- PART 1: count movies that pass every rule
-- not adult, 1990-2024, 500+ votes, not a documentary
-- movies with no genre stay in (we only want to drop docs)
-- result: 46,580 movies
SELECT COUNT(*) AS qualifying_movies
FROM `da-learning-515114`.imdb1.raw_title_basics_movies AS b
JOIN `da-learning-515114`.imdb1.raw_title_ratings AS r ON b.tconst = r.tconst
WHERE isAdult = '0'
  AND SAFE_CAST(b.startYear AS INT64) BETWEEN 1990 AND 2024
  AND SAFE_CAST(r.numVotes AS INT64) >= 500
  AND (b.genres IS NULL OR b.genres NOT LIKE '%Documentary%');

-- PART 2: check, are any qualifying movies missing a year?
-- same filters as above, but looking for NULL years instead of 1990-2024
-- result: 0 movies, so dropping NULL years costs us nothing
SELECT COUNT(*) AS missing_year_movies
FROM `da-learning-515114`.imdb1.raw_title_basics_movies AS b
JOIN `da-learning-515114`.imdb1.raw_title_ratings AS r ON b.tconst = r.tconst
WHERE isAdult = '0'
  AND b.startYear IS NULL
  AND SAFE_CAST(r.numVotes AS INT64) >= 500
  AND (b.genres IS NULL OR b.genres NOT LIKE '%Documentary%');

-- PART 3: save the clean movie table
-- same filters as part 1, but now we keep the columns we need
-- SAFE_CAST turns the text columns into real numbers so later queries don't have to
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

-- check: does the saved table match part 1?
-- result: 46,580 movies, years 1990 to 2024
SELECT COUNT(*) AS movies, MIN(release_year) AS first_year, MAX(release_year) AS last_year
FROM `da-learning-515114.imdb1.clean_movies`;

-- PART 4: one row per movie per director
-- crew stores directors as one comma list per movie
-- SPLIT cuts the list at the commas, UNNEST turns the pieces into rows
-- \N is how the raw crew table marks "no director listed", so those movies get dropped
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

-- check: rows, movies, directors
-- result: 51,767 rows, 46,552 movies, 24,562 directors
-- (28 movies lost vs part 3 because they had no director listed)
SELECT COUNT(*) AS rows_total, COUNT(DISTINCT tconst) AS movies,
       COUNT(DISTINCT director_id) AS directors
FROM `da-learning-515114.imdb1.movie_directors`;