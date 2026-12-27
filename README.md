# Sales Data ELT Pipeline & Analytics Dashboard

End-to-end ELT pipeline (Bronze → Silver → Gold) on US retail sales data (2015–2018, ~5k orders), built with Python, SQL, Excel, and Power BI.

## Architecture (Bronze → Silver → Gold)

- **Bronze:** `data/bronze/raw.csv` — raw retail sales data (18 columns, DD/MM/YYYY dates).
- **Silver:** `transform.py` → `data/silver/clean.csv` — snake_case headers, `dayfirst=True` date parsing, postal code kept as string, duplicate removal, missing values filled, rounded sales.
- **Gold:** `load.py` → `data/gold/sales.db` (SQLite table `sales`) + `queries.sql` — analysis-ready layer for SQL, Excel, and Power BI.

## Pipeline & Deliverables

- **transform.py:** Cleans raw CSV into Silver.
- **load.py:** Loads Silver CSV into SQLite Gold database.
- **queries.sql:** Business queries using joins, CTEs, and window functions (monthly trends & running totals, YoY monthly % change, Top 10 products, Top 3 / lowest product per month & year with % share, yearly segment & region % share).
- **Excel (`sales_analysis.xlsx`):** `Pivot_Monthly`, region/category pivots, KPI + charts dashboard, VLOOKUP/XLOOKUP sheets.
- **Power BI (`sales_dashboard.pbix`):** KPI cards (Revenue, Orders, AOV), Top 1 / Lowest product cards, Monthly Trend, Segment & Category pies, State sales, Top 10 Products, Region & Month slicers.

## How to Run

```bash
python transform.py   # Bronze → Silver
python load.py        # Silver → Gold (SQLite)
# Run queries.sql in DB Browser for SQLite
