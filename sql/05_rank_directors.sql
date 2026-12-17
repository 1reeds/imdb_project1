-- 05_rank_directors.sql
-- puts each director's films in order, then compares one film to the next

-- PART 1: save ranked films
-- film_number = which film it is in that director's career (1 = earliest)
-- films_that_year = how many films that director has in the same year
-- if that's 2+ it's a tie, and IMDb only gives years so we can't tell the order
CREATE OR REPLACE TABLE `da-learning-515114.imdb1.ranked_films` AS
SELECT
  director_id,
  tconst,
  primaryTitle,
  release_year,
  rating,
  ROW_NUMBER() OVER (PARTITION BY director_id ORDER BY release_year) AS film_number,
  COUNT(*)     OVER (PARTITION BY director_id, release_year)         AS films_that_year
FROM `da-learning-515114.imdb1.movie_directors`;

-- check: row count should match movie_directors
-- result: 51,767 rows
SELECT COUNT(*) AS rows_total
FROM `da-learning-515114.imdb1.ranked_films`;

-- PART 2: preview film 1 vs film 2
-- just looking at 20 rows, nothing saved
-- ranked_films joined to itself: f1 = film 1, f2 = film 2, same director
SELECT
  f1.director_id,
  f1.primaryTitle AS film1_title,
  f1.rating       AS film1_rating,
  f2.primaryTitle AS film2_title,
  f2.rating       AS film2_rating,
  ROUND(f2.rating - f1.rating, 1) AS rating_change
FROM `da-learning-515114.imdb1.ranked_films` AS f1
JOIN `da-learning-515114.imdb1.ranked_films` AS f2
  ON f1.director_id = f2.director_id
WHERE f1.film_number = 1
  AND f2.film_number = 2
  AND f1.films_that_year = 1
  AND f2.films_that_year = 1
LIMIT 20;

-- PART 3: save film 1 vs film 2
-- tie rule: a director is left out if film 1 or film 2 shares its year with another film
-- rating_change = film 2 minus film 1, rounded to 1 decimal (same as IMDb ratings)
CREATE OR REPLACE TABLE `da-learning-515114.imdb1.film1_vs_film2` AS
SELECT
  f1.director_id,
  f1.primaryTitle AS film1_title,
  f1.release_year AS film1_year,
  f1.rating       AS film1_rating,
  f2.primaryTitle AS film2_title,
  f2.release_year AS film2_year,
  f2.rating       AS film2_rating,
  ROUND(f2.rating - f1.rating, 1) AS rating_change
FROM `da-learning-515114.imdb1.ranked_films` AS f1
JOIN `da-learning-515114.imdb1.ranked_films` AS f2
  ON f1.director_id = f2.director_id
WHERE f1.film_number = 1
  AND f2.film_number = 2
  AND f1.films_that_year = 1
  AND f2.films_that_year = 1;

-- PART 4: first answer, film 1 to film 2
-- how many directors dropped, stayed the same, or rose
-- result: 8,781 directors; avg change -0.13; 4,698 dropped, 450 same, 3,633 rose
SELECT COUNT(*) AS directors,
       AVG(rating_change) AS avg_change,
       COUNTIF(rating_change < 0) AS dropped,
       COUNTIF(rating_change = 0) AS same,
       COUNTIF(rating_change > 0) AS rose
FROM `da-learning-515114.imdb1.film1_vs_film2`;

-- PART 5: control, film 2 vs film 3
-- same idea one step later. if ratings drop here too, the drop isn't just a second-film thing
-- preview first (20 rows, nothing saved)
SELECT
  a.director_id,
  a.primaryTitle AS film2_title,
  a.release_year AS film2_year,
  a.rating       AS film2_rating,
  b.primaryTitle AS film3_title,
  b.release_year AS film3_year,
  b.rating       AS film3_rating,
  ROUND(b.rating - a.rating, 1) AS rating_change
FROM `da-learning-515114.imdb1.ranked_films` AS a
JOIN `da-learning-515114.imdb1.ranked_films` AS b
  ON a.director_id = b.director_id
WHERE a.film_number = 2
  AND b.film_number = 3
  AND a.films_that_year = 1
  AND b.films_that_year = 1
LIMIT 20;

-- save film 2 vs film 3
-- a = film 2, b = film 3, same tie rule as part 3
-- (first version forgot the ", 1" in ROUND so changes got rounded to whole numbers, fixed)
CREATE OR REPLACE TABLE `da-learning-515114.imdb1.film2_vs_film3` AS
SELECT
  a.director_id,
  a.primaryTitle AS film2_title,
  a.release_year AS film2_year,
  a.rating       AS film2_rating,
  b.primaryTitle AS film3_title,
  b.release_year AS film3_year,
  b.rating       AS film3_rating,
  ROUND(b.rating - a.rating, 1) AS rating_change
FROM `da-learning-515114.imdb1.ranked_films` AS a
JOIN `da-learning-515114.imdb1.ranked_films` AS b
  ON a.director_id = b.director_id
WHERE a.film_number = 2
  AND b.film_number = 3
  AND a.films_that_year = 1
  AND b.films_that_year = 1;

-- first answer, film 2 to film 3
-- result: 4,607 directors; avg change -0.14; 2,486 dropped, 215 same, 1,906 rose
SELECT COUNT(*) AS directors,
       AVG(rating_change) AS avg_change,
       COUNTIF(rating_change < 0) AS dropped,
       COUNTIF(rating_change = 0) AS same,
       COUNTIF(rating_change > 0) AS rose
FROM `da-learning-515114.imdb1.film2_vs_film3`;

-- PART 6: same directors, both changes
-- preview first: 20 rows, nothing saved
SELECT a.director_id, 
  a.rating_change AS change_1to2,
  b.rating_change AS change_2to3,
FROM  da-learning-515114.imdb1.film1_vs_film2 AS a
  JOIN da-learning-515114.imdb1.film2_vs_film3 AS b
  ON a.director_id = b.director_id
LIMIT 30;

-- summary: only directors who have both changes
-- result: 4,607 directors; avg 1to2 -0.10, avg 2to3 -0.14; dropped 2,425 (1to2), 2,486 (2to3), 989 both
SELECT
COUNT(*) AS directors, 
AVG(a.rating_change) AS avg_change_1to2,
AVG(b.rating_change) AS avg_change_2to3,
COUNTIF(a.rating_change < 0) AS dropped_1to2,
COUNTIF(b.rating_change < 0) AS dropped_2to3,
COUNTIF(a.rating_change < 0 AND b.rating_change < 0) AS dropped_both_times
FROM `da-learning-515114`.imdb1.film1_vs_film2 AS a
JOIN `da-learning-515114`.imdb1.film2_vs_film3 AS b
  ON a.director_id = b.director_id;

