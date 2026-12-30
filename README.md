# Coffee Sales ETL Pipeline & Star Schema

An end-to-end Python ETL pipeline that ingests two raw coffee sales CSV files (`index_1.csv` & `index_2.csv`) into MySQL, cleans and deduplicates the data using `pandas`, and models it into a normalized Star Schema for analytics.

## Architecture
`index_1.csv` & `index_2.csv` → `pipeline.py` (Python / pandas / SQLAlchemy) → MySQL (`raw_coffee_sales`) → `star_schema.sql` (`dim_coffee`, `dim_payment`, `dim_date`, `fact_coffee_sales`)

## Key Data Quality Fixes
- **Schema Alignment:** Added the missing `card` column in `index_2.csv` to match `index_1.csv`.
- **Null Handling:** Filled missing `card` values (cash transactions) with `cash_no_card`.
- **Datetime Standardization:** Parsed mixed timestamp formats using `pd.to_datetime(..., format="mixed")`.
- **Deduplication:** Identified and removed 2 exact duplicate rows (3,898 extracted → 3,896 loaded).
- **Security:** Stored MySQL credentials in a `.env` file loaded via `python-dotenv` and excluded via `.gitignore`.
- **Idempotency:** Safe to re-run repeatedly using `if_exists="replace"` and `DROP TABLE IF EXISTS` in reverse dependency order.

## Star Schema
- **`dim_coffee`**: `coffee_id` (PK), `coffee_name`
- **`dim_payment`**: `payment_id` (PK), `cash_type`, `card`
- **`dim_date`**: `date` (PK), `year`, `month`, `month_name`, `day_of_week`, `is_weekend`
- **`fact_coffee_sales`**: `sale_id` (PK), `date` (FK), `datetime`, `coffee_id` (FK), `payment_id` (FK), `money`, `source_file`

## Verification Results
| Table | Row Count | Total Revenue |
| :--- | :--- | :--- |
| `raw_coffee_sales` | 3,896 | 122,271.58 |
| `fact_coffee_sales` | 3,896 | 122,271.58 |

## Tech Stack
- **Language:** Python 3 (`pandas`, `SQLAlchemy`, `mysql-connector-python`, `python-dotenv`)
- **Database:** MySQL (`coffee_analytics`)
- **Tools:** VS Code, Git & GitHub
