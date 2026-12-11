import csv
import pandas as pd

df = pd.read_csv(
    "data/title.basics.tsv.gz",
    sep="\t",                      # file is tab-separated
    dtype=str,                     # read everything as text
    na_values=["\\N"],             # treat \N as missing
    quoting=csv.QUOTE_NONE,        # ignore stray quote marks in titles
    usecols=["tconst", "titleType", "primaryTitle", "isAdult",
             "startYear", "runtimeMinutes", "genres"],  # keep only these 7 columns
)
df = df[df["titleType"] == "movie"]
print(len(df), "movie rows")

print(len(df), "rows")
df.to_parquet("data/title_basics.parquet", index=False)
print("done")