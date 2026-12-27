import pandas as pd

def clean_sales_data(input_path, output_path):
    # Read Postal Code as string to preserve leading zeros
    df = pd.read_csv(input_path, dtype={"Postal Code": str})

    # 1. Standardize column names
    df.columns = (df.columns.str.strip().str.lower()
                  .str.replace(" ", "_").str.replace("-", "_"))

    # 2. Parse dates — DD/MM/YYYY format (critical!)
    df["order_date"] = pd.to_datetime(df["order_date"], dayfirst=True, errors="coerce")
    df["ship_date"] = pd.to_datetime(df["ship_date"], dayfirst=True, errors="coerce")

    # 3. Remove exact duplicate rows (NOT by order_id — multi-line orders)
    before = len(df)
    df = df.drop_duplicates()
    print(f"Removed {before - len(df)} exact duplicate rows")

    # 4. Handle missing values
    df["sales"] = pd.to_numeric(df["sales"], errors="coerce")
    df["sales"] = df["sales"].fillna(df["sales"].median())
    df = df.dropna(subset=["order_date"])

    # 5. Round Sales to 2 decimals (raw has 4-decimal floats)
    df["sales"] = df["sales"].round(2)

    # 6. Validate
    print(f"Rows: {len(df)} | Date range: {df['order_date'].min().date()} → {df['order_date'].max().date()}")
    print(f"Categories: {df['category'].unique().tolist()}")
    print(f"Regions: {df['region'].unique().tolist()}")

    df.to_csv(output_path, index=False)
    return df

if __name__ == "__main__":
    clean_sales_data("data/raw.csv", "data/clean.csv")