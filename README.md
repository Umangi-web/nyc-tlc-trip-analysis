# NYC TLC Trip Record Data — End-to-End Analytics Project

## Project Overview
Analysed 49 million real NYC Yellow Taxi trips from 2025 using SQL, Python, and Tableau.
Built a complete analytics pipeline from raw data to business dashboards.

## Dataset
- **Source:** NYC Taxi & Limousine Commission (TLC) Trip Record Data
- **Size:** 49 million rows, 2025 full year
- **Format:** Parquet files loaded into PostgreSQL

## Tools Used
| Tool | Purpose |
|---|---|
| PostgreSQL 18 | Database to store and query 49M rows |
| pgAdmin 4 | SQL editor |
| Python (pandas, SQLAlchemy, matplotlib) | Data loading and EDA |
| Jupyter Notebook | Exploratory Data Analysis |
| Tableau Public | Interactive dashboards |

## Project Workflow
Parquet Files → Python (pandas) → PostgreSQL → SQL Analysis → Python EDA → Tableau Dashboard

## SQL Analysis — 10 Business Questions
| # | Question | Concepts Used |
|---|---|---|
| Q1 | Revenue by borough | GROUP BY, HAVING |
| Q2 | Top 10 pickup zones | ORDER BY, LIMIT |
| Q3 | Borough-level trip stats | JOIN (taxi_zones) |
| Q4 | Revenue by payment type | JOIN (lookup table) |
| Q5 | Rank zones by revenue | Window Function RANK |
| Q6 | Month-over-month trips | Window Function LAG |
| Q7 | Revenue subtotals | ROLLUP |
| Q8 | Same-borough trips | SELF JOIN |
| Q9 | Above-average tippers | Subquery |
| Q10 | Monthly revenue trend | CTE + LAG |

## Key Findings
- **Manhattan generates 66% of all NYC yellow taxi revenue**
- **October is the peak revenue month ($69.3M)**
- **77% of trips use Credit Card — cash tips are never digitally recorded**
- **Busiest hour: 9–10pm. Highest average fare: 5am (airport runs)**
- **Median trip distance: 1.88 miles — most NYC taxi trips are short**

## Files
| File | Description |
|---|---|
| `business_questions.sql` | All 10 SQL business questions |
| `load_zone.py` | Python script to load taxi zone lookup table |
| `eda_yellow_trips.ipynb` | Jupyter notebook — EDA with charts |
| `monthly_revenue.csv` | Monthly revenue data (Tableau source) |
| `borough_revenue.csv` | Borough revenue data (Tableau source) |
| `payment_type.csv` | Payment type breakdown (Tableau source) |
| `hourly_trips.csv` | Hourly trip patterns (Tableau source) |

## Skills Demonstrated
SQL · Python · pandas · matplotlib · PostgreSQL · Jupyter Notebook · Tableau · Data Cleaning · EDA · Business Intelligence
