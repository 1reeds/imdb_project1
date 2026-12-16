

-- save ranked films 
-- film_number = position in the director's career; films_that_year = same-year ties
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

-- Check: 51,767 rows (same as movie_directors)
SELECT COUNT(*) AS rows_total
FROM `da-learning-515114.imdb1.ranked_films`;

--  preview film 1 vs film 2 
SELECT
  f1.director_id,
  f1.primaryTitle AS film1_title,
  f1.rating       AS film1_rating,
  f2.primaryTitle AS film2_title,
  f2.rating       AS film2_rating,
  f2.rating - f1.rating AS rating_change
FROM `da-learning-515114.imdb1.ranked_films` AS f1
JOIN `da-learning-515114.imdb1.ranked_films` AS f2
  ON f1.director_id = f2.director_id
WHERE f1.film_number = 1
  AND f2.film_number = 2
  AND f1.films_that_year = 1
  AND f2.films_that_year = 1
LIMIT 20;

-- save film 1 vs film 2 
-- Tie rule: a director is excluded if film 1 or film 2 shares its year with another film.
CREATE OR REPLACE TABLE `da-learning-515114.imdb1.film1_vs_film2` AS
SELECT
  f1.director_id,
  f1.primaryTitle AS film1_title,
  f1.release_year AS film1_year,
  f1.rating       AS film1_rating,
  f2.primaryTitle AS film2_title,
  f2.release_year AS film2_year,
  f2.rating       AS film2_rating,
  f2.rating - f1.rating AS rating_change
FROM `da-learning-515114.imdb1.ranked_films` AS f1
JOIN `da-learning-515114.imdb1.ranked_films` AS f2
  ON f1.director_id = f2.director_id
WHERE f1.film_number = 1
  AND f2.film_number = 2
  AND f1.films_that_year = 1
  AND f2.films_that_year = 1;

-- first answer 
SELECT COUNT(*) AS directors,
       AVG(rating_change) AS avg_change,
       COUNTIF(rating_change < 0) AS dropped,
       COUNTIF(rating_change = 0) AS same,
       COUNTIF(rating_change > 0) AS rose
FROM `da-learning-515114.imdb1.film1_vs_film2`;
-- Result: 8,781 directors; avg change -0.13; 4,698 dropped, 450 same, 3,633 rose