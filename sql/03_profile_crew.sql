-- Task A: is tconst unique as a film identifier? 
SELECT COUNT(*) AS total_rows, 
  COUNT(DISTINCT tconst) AS unique_id_count
FROM `da-learning-515114`.imdb1.raw_title_crew;

-- Task B: how many of the movies with 500+ ratings have no director listed (\N)? 
SELECT 
  COUNT(*) AS movies_500_plus_votes,
  COUNTIF(c.directors = r'\N') AS missing_directors
FROM `da-learning-515114`.imdb1.raw_title_basics_movies AS b
JOIN da-learning-515114.imdb1.raw_title_ratings AS r
  ON b.tconst = r.tconst
JOIN da-learning-515114.imdb1.raw_title_crew AS c
  ON b.tconst = c.tconst
WHERE SAFE_CAST(r.numVotes AS INT64) >= 500;