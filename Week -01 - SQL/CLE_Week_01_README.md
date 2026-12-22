# CLE Week 01 - SQL Fundamentals

**Celebal Learning Engagement (CLE)**  
**Name:** Labhade Siddharth Popat  
**Domain:** Big Data & EDW  
**Mentor:** Kunal Kelkar  
**College:** Sanjivani College Of Engineering, Kopargaon

## Objective

Practise SQL fundamentals using the NYC Yellow Taxi trip dataset and taxi zone lookup. Build ten analytical queries and three window-function queries in MySQL 8.0.

## Tools and dataset

- MySQL 8.0, MySQL Workbench; VS Code is available for working with source files.
- NYC Open Data: [2025 Yellow Taxi Trip Data](https://data.cityofnewyork.us/Transportation/2025-Yellow-Taxi-Trip-Data/irx2-vgm4).
- [Trip sample download (50,000-row request)](https://data.cityofnewyork.us/resource/irx2-vgm4.csv?$limit=50000)
- [Taxi zone lookup CSV](https://d37ci6vzurychx.cloudfront.net/misc/taxi_zone_lookup.csv)

## Database setup

The existing MySQL installation and previously staged Week 05 data were reused. The script creates the `cle_week01` database and copies the two existing staging tables into independent Week 01 tables.

| Table | Source | Rows | Columns |
|---|---|---:|---:|
| taxi_trips | cle_week05.stg_taxi_trips | 49,919 | 21 |
| taxi_zones | cle_week05.stg_taxi_zones | 265 | 4 |

The loaded sample contained 49,919 trips, not the 50,000 rows requested from the source. The cause of the 81-row difference has not been confirmed; no additional records were removed for this assignment.

## How to run

1. Open MySQL Workbench and connect to MySQL 8.0.
2. Ensure the source staging tables exist in `cle_week05` (or, in a fresh environment, import both CSV files into those staging tables using the corresponding column names).
3. Open `CLE_Week_01_SQL_Fundamentals.sql`.
4. Run the database setup and the two CREATE TABLE AS SELECT statements once. If the Week 01 tables already exist, skip those CREATE TABLE statements. Do not drop existing data.
5. Run the validation and query sections individually. Verify each result grid.

## Analytical queries

| No. | SQL concept | Result observed |
|---|---|---|
| 1 | WHERE, ORDER BY, LIMIT | Top long-distance trip: 133.3 miles |
| 2 | AND, BETWEEN | Ten credit-card trips within the fare range of $20-$50 |
| 3 | COUNT, SUM, AVG, MIN, MAX | 49,919 trips; total amount $1,314,317.83 |
| 4 | GROUP BY | Vendor 2: 39,440 trips |
| 5 | CASE, GROUP BY | Credit cards: 39,006 trips |
| 6 | HAVING | 36 pickup locations with more than 500 trips |
| 7 | INNER JOIN | Manhattan: 45,353 trips |
| 8 | Two INNER JOINs | East Village to East Village: 208 trips |
| 9 | LEFT JOIN, IS NULL | Zero unmatched pickup records |
| 10 | CTE, date conversion | Four distinct pickup dates |
| 11 | RANK() | Vendors 2, 1 and 7 ranked first, second and third |
| 12 | SUM() OVER | Final running total: 49,919 trips and $1,314,317.83 |
| 13 | ROW_NUMBER(), PARTITION BY | 15 rows returned, up to three pickup zones per borough category |

## Key results

- Average fare: $18.09; average trip distance: 3.45 miles.
- Minimum fare: -$700; maximum fare: $773. The negative amount may reflect adjustments or another source-data issue; the cause was not validated. It is retained in the original dataset.
- The 1 January 2025 pickup-date group contained 41,941 trips.
- The amount column is the sum of recorded `total_amount` values, not a verified net profit figure.
- The sample covers only four pickup dates, not all trips in the full citywide dataset.
- The pickup join validation returned zero unmatched records; this is not a comprehensive data-quality certification.

## Submission files

- `CLE_Week_01_SQL_Fundamentals.sql` - SQL setup, validation and 13 queries.
- `CLE_Week_01_SQL_Fundamentals_Simple_Report.pdf` - Summary, learning outcomes, practical work and results.
- `CLE_Week_01_SQL_Fundamentals_Screenshots_Compact.pdf` - All 19 original execution screenshots in chronological order.
- `CLE_Week_01_README.md` - This guide.

## Submission links

- [GitHub repository](https://github.com/Siddharth-Labhade111/CLE)
- [Google Drive folder](https://drive.google.com/drive/folders/1QfuSvotSKnZbFCYdl1JrbPoJ-paAvnDD?usp=sharing)

## Conclusion

The thirteen analytical and window-function queries were executed in MySQL Workbench. The screenshots show successful outputs, including the final running-total reconciliation with the loaded trip count and amount.
