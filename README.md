# Director Debut vs. Second Film: Do Ratings Drop?

## Question
After a director makes a film that finds an audience, is their next film usually rated lower, higher, or about the same?

## Status
In progress. Data cleaning is done; analysis and dashboard are next.

## Tools
- VS Code and Git/GitHub for writing and tracking the work
- Python (pandas) to filter one large file before loading
- Google BigQuery (SQL) for cleaning and analysis
- Tableau Public for the dashboard (planned)

## Data
- Source: IMDb non-commercial datasets (title.basics, title.ratings, title.crew), downloaded 2026-12-08.
- IMDb updates these files daily, so results may differ with a newer download.
- Data courtesy of IMDb, used for personal, non-commercial purposes.
- Raw files are not included in this repo because of their size.

## What I did to the data
- Filtered title.basics to movies only in Python, since the full file was too large to upload.
- Loaded the files into BigQuery and checked each one (row counts, duplicates, missing values).
- Applied the rules in `data_decisions.md`:  no documentaries, release years 1990 to 2024, at least 500 votes.
- Split each movie's director list so every director has their own row.

## Data funnel
| Stage | Count |
|---|---|
| All IMDb titles | 13,046,419 |
| Movies | 763,036 |
| Movies with a rating | 353,158 |
| Movies with 500+ votes | 71,563 |
| After release year and non-documentary rules | 46,580 |
| With a director listed | 46,552 |

## Repo guide
- `data_decisions.md`: scope, definitions and limitations
- `sql/`: numbered SQL files in the order they were run
- `scripts/`: Python script used to filter the movies file

## Notes
Built as a learning project with help from Claude. All SQL was typed by me and I relied on AI for general teaching and to help with significant errors. 