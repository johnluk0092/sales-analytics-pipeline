import sqlite3
import pandas as pd

def load_to_sqlite(csv_path, db_path="data/sales.db"):
    df = pd.read_csv(csv_path)
    conn = sqlite3.connect(db_path)
    df.to_sql("sales", conn, if_exists="replace", index=False)
    conn.commit()

    # Quick validation
    cur = conn.execute("SELECT COUNT(*) FROM sales")
    print(f"Loaded {cur.fetchone()[0]} rows into {db_path}")
    conn.close()

if __name__ == "__main__":
    load_to_sqlite("data/clean.csv")