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
