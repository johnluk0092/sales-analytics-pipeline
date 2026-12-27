# Sales Data Pipeline & Analytics Dashboard

End-to-end **ELT pipeline** (Bronze → Silver → Gold) on retail sales data (~4,900 unique orders, 2015–2018), combining **Python/Pandas**, **SQL (SQLite)**, **Excel**, and **Power BI** for data cleaning, pipeline transformation, business analysis, and interactive reporting.

---

## Pipeline Architecture (ELT: Bronze → Silver → Gold)

```text
┌─────────────┐      ┌──────────────────┐      ┌─────────────────┐
│   BRONZE    │ ───▶ │      SILVER      │ ───▶ │      GOLD       │
│  data/raw   │      │ data/clean.csv   │      │ data/sales.db   │
│  (raw CSV)  │      │ (via transform)  │      │ (SQLite + SQL)  │
└─────────────┘      └──────────────────┘      └─────────────────┘
                                                         │
                          ┌──────────────────────────────┼──────────────────────────────┐
                          ▼                              ▼                              ▼
                  SQL Analysis (queries.sql)     Excel Workbook (.xlsx)       Power BI Dashboard (.pbix)
