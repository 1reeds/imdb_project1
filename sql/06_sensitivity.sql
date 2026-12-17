-- 06_sensitivity.sql
-- does the film 1 vs film 2 result change if the vote cutoff changes?
-- change the number in the WHERE line of the ranked step to test a different cutoff

WITH ranked AS (
  -- filter by votes first, then rank, because "film 1" depends on which films qualify
  SELECT
    director_id,
    primaryTitle,
    release_year,
    rating,
    votes,
    ROW_NUMBER() OVER (PARTITION BY director_id ORDER BY release_year) AS film_number,
    COUNT(*)     OVER (PARTITION BY director_id, release_year)         AS films_that_year
  FROM `da-learning-515114.imdb1.movie_directors`
  WHERE votes >= 500
),

pairs AS (
  -- one row per director: change from film 1 to film 2
  -- tie rule: skip directors where film 1 or film 2 shares its year with another film
  SELECT
    f1.director_id,
    ROUND(f2.rating - f1.rating, 1) AS rating_change
  FROM ranked AS f1
  JOIN ranked AS f2
    ON f1.director_id = f2.director_id
  WHERE f1.film_number = 1
    AND f2.film_number = 2
    AND f1.films_that_year = 1
    AND f2.films_that_year = 1
)

SELECT COUNT(*) AS directors,
       AVG(rating_change) AS avg_change,
       COUNTIF(rating_change < 0) AS dropped,
       COUNTIF(rating_change = 0) AS same,
       COUNTIF(rating_change > 0) AS rose
FROM pairs;

-- results (film 1 to film 2, changing only the votes cutoff):
-- at 500:  8,781 directors; avg change -0.13; 4,698 dropped, 450 same, 3,633 rose
-- at 1000: 6,312 directors; avg change -0.17; 3,441 dropped, 323 same, 2,548 rose
-- at 5000: 2,737 directors; avg change -0.24; 1,582 dropped, 140 same, 1,015 rose
-- takeaway: same direction at every cutoff (small average drop, more drops than rises),
-- and the drop gets bigger as the cutoff goes up