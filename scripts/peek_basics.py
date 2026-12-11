import pandas as pd

pd.set_option("display.max_columns", None)

df = pd.read_csv("data/title.basics.tsv.gz", sep="\t", nrows=5, dtype=str)
print(df)
print(df.columns.tolist())