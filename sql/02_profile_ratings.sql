-- Task A: is tconst unique as a film identifier? 
SELECT COUNT(*) AS total_rows,
  COUNT(DISTINCT tconst) AS unique_id_count
FROM `da-learning-515114`.imdb1.raw_title_ratings;

-- Task B: do averageRating and numVotes convert cleanly to numbers, and what are their ranges?
SELECT
  COUNTIF(SAFE_CAST(averageRating AS FLOAT64) IS NULL) AS bad_ratings,
  COUNTIF(SAFE_CAST(numVotes AS INT64) IS NULL) AS bad_votes,
  MIN(SAFE_CAST(averageRating AS FLOAT64)) AS min_rating,
  MAX(SAFE_CAST(averageRating AS FLOAT64)) AS max_rating,
  MIN(SAFE_CAST(numVotes AS INT64)) AS min_votes,
  MAX(SAFE_CAST(numVotes AS INT64)) AS max_votes
FROM `da-learning-515114.imdb1.raw_title_ratings`;


-- Task C: how many of the movies have a rating, and how many have 500+ votes?
SELECT 
  COUNT(*) AS movies_with_rating, 
  COUNTIF(SAFE_CAST(r.numVotes AS INT64) >= 500) AS movies_500_plus_votes
FROM `da-learning-515114.imdb1.raw_title_basics_movies` AS b
JOIN `da-learning-515114.imdb1.raw_title_ratings` AS r
  ON b.tconst = r.tconst;