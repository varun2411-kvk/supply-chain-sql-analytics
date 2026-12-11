# Supply Chain SQL Analytics

A compact portfolio project demonstrating practical SQL skills using a realistic procurement and supplier-performance dataset.

## Business problem
A manufacturing team wants to understand supplier reliability, late purchase orders, fulfillment performance, and outstanding procurement value. This project models purchase orders and suppliers, then answers those questions with SQL.

## Skills demonstrated
- Relational schema design, primary keys, foreign keys, and constraints
- JOINs, GROUP BY, aggregates, CASE, and CTEs
- Window functions: RANK and LAG
- Views, indexes, and data-quality checks

## Tech
SQLite and Python 3.9+. No third-party packages required.

## Run
```bash
python run_analysis.py
```
The script creates `supply_chain.db` locally, loads the schema and synthetic sample data, and prints example results.

## Project files
- `schema.sql` — tables, constraints, indexes, analytical view
- `seed_data.sql` — synthetic suppliers and purchase orders
- `analysis_queries.sql` — eight business-focused SQL queries
- `run_analysis.py` — reproducible demo runner

## Business questions answered
1. Which suppliers have the highest on-time delivery rate?
2. What is the outstanding value of open purchase orders?
3. Which delivered purchase orders arrived late?
4. Which open orders are past their promised date?
5. How do suppliers rank by on-time delivery and fulfillment?
6. What is the month-by-month purchase order value?
7. Are there quantity inconsistencies?
8. How does monthly order value change by supplier?

## Data note
All records are synthetic and for demonstration only. They do not represent TAFE or any real company. This is an independent portfolio project.

## Future improvements
- Import purchase orders from CSV
- Add plant, material, and inventory tables
- Build a dashboard from the analytical queries
