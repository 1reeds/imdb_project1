-- Task A: is tconst unique as a film identifier? 
SELECT COUNT(*) AS total_rows,
  COUNT(DISTINCT tconst) AS unique_id_count
FROM da-learning-515114.imdb1.raw_title_basics_movies;

-- Task B: how many null/empty values exist in listed attributes?
SELECT 
  COUNT(*) AS total_rows,
  COUNTif(startYear IS NULL) AS empty_startYear, 
  COUNTif(runtimeMinutes IS NULL) AS  empty_runtimeMinutes, 
  COUNTif(genres IS NULL) AS  empty_genre, 
  COUNTif(isAdult IS NULL) AS  empty_marked_isAdult
FROM da-learning-515114.imdb1.raw_title_basics_movies;

-- Task C1: what are the earliest years and latest years included for film releases?
SELECT 
  MIN(startYear) AS earliest_year, 
  MAX(startYear) AS latest_year
FROM da-learning-515114.imdb1.raw_title_basics_movies;

-- Task C2: what values appear in isAdult, and how many rows have each?
SELECT
  isAdult,
  COUNT(*) AS n
FROM `da-learning-515114.imdb1.raw_title_basics_movies`
GROUP BY isAdult;