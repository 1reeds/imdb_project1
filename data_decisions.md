# Data Decisions

## Question
After a director makes a film that finds an audience, is their next film usually rated lower, higher, or about the same?

## Scope
- Source: IMDb non-commercial datasets (title.basics, title.ratings, title.crew, name.basics). Date downloaded: [December 8, 2026].
- Movies only. Excluded: TV series, TV episodes, made-for-TV movies, and shorts.
- Adult titles excluded.
- Documentaries excluded (any film with "Documentary" in its genre list).
- Release years included: 1990 through 2024 (IMDb provides release year only, not exact dates).
- Films released after 2024 are excluded, because ratings for recent films are still settling.
- Films released before 1990 are excluded, because the audience and rating patterns for older films differ from recent ones.
- A director is included only if they have at least two qualifying films.
- Films with more than one director count toward each of their directors.
- 'title.basics' was filtered to 'titleType = 'movie'' in Python ('scripts/convert_basics_to_parquet.py') before loading into BigQuery, because the full file was too large for the console upload. All other filters (adult titles, documentaries, release years, minimum voites) are applied in SQL.

## Definitions
- **Qualifying film:** a movie that meets the scope rules above and has at least 500 votes on IMDb.
- **Debut film:** a director's earliest qualifying film, by release year. It is the first film that found a notable audience (at least 500 votes), not necessarily the director's true first film.
- **Rating change:** a director's second qualifying film's rating minus their debut's rating.

## Thresholds
- Minimum votes: 500. Films below this are dropped because their ratings are less reliable.
- Sensitivity check: results will be retested at 1,000 and 5,000 minimum votes to see whether conclusions change.

## Known limitations
- Directors whose early work was very obscure may not have their true first film listed as their "debut."
- Co-directed films occur once per director, so some films are counted more than once in overall averages.
- Directors whose first film flopped may never have made a second one, so the sample leans toward directors who got another chance.
- A high-rated debut is likely to be followed by a lower rating by chance alone (regression to the mean), so a drop does not by itself prove a decline. This will be addressed by also comparing film 2 to film 3.
- IMDb ratings come from people who choose to vote and favor popular films.
- This is observational data, so it can show patterns but not causes.
## Data quality notes
- Missing values in the IMDb raw tables are stored as the literal text `\N`, not as database NULLs. The BigQuery null marker did not apply during the load. In `raw_title_crew`, about 5.85 million of 13.05 million rows have `\N` in `directors`, and about 6.50 million have `\N` in `writers`.
- Raw tables are kept exactly as loaded. The `\N` placeholders are converted to NULL in the cleaning step (using NULLIF).
- Most of these missing values are expected, because the file covers every IMDb title type, not just movies. The missing-director rate among qualifying movies will be checked after joining to `title.basics`.
- - `raw_title_basics_movies` was loaded from parquet, where the script converted `\N` to real NULLs. `raw_title_crew` still contains `\N` as literal text, so the cleaning step must handle the two tables differently.
- Among movies with 500+ votes, 47 have no director listed (`\N` in raw_title_crew). These are excluded because they can't be attributed to a director.
- Movies with a missing release year are excluded; none of the 500+ vote movies that otherwise qualify have a missing year, so this removes no films.