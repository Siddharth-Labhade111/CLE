# CLE Week 05 - Data Modelling

**Name:** Labhade Siddharth Popat  
**College:** Sanjivani College of Engineering, Kopargaon  
**Mentor:** Kunal Kelkar  
**Domain:** Big Data & EDW

## Objective
Design a star schema for NYC taxi trips, implement it in MySQL, simulate a Slowly Changing Dimension (SCD) Type 2 change and compare normalized and dimensional modelling.

## Tools and datasets
- MySQL 8.0, MySQL Workbench, SQL and editable Draw.io star schema.
- [NYC Yellow Taxi Trip Data](https://data.cityofnewyork.us/Transportation/2025-Yellow-Taxi-Trip-Data/irx2-vgm4)
- [50,000-row sample download](https://data.cityofnewyork.us/resource/irx2-vgm4.csv?$limit=50000)
- [Taxi Zone Lookup CSV](https://d37ci6vzurychx.cloudfront.net/misc/taxi_zone_lookup.csv)

## Implementation
1. Created database `cle_week05`; imported trip and zone CSV files as `stg_taxi_trips` and `stg_taxi_zones`.
2. Inspected column types and row counts.
3. Designed the star schema: `fact_trips` is the central table; `dim_date`, `dim_vendor` and `dim_zone` provide descriptive context. The zone dimension has two roles (pickup and drop-off).
4. Converted ISO text timestamps using `STR_TO_DATE` in `v_taxi_trips_typed`. Populated date attributes, vendor IDs and zone attributes.
5. Loaded facts through date, vendor and time-valid zone joins.
6. Simulated an SCD Type 2 zone name change for LocationID 229. Expired the original version and inserted a new version with a new surrogate key.
7. Validated history with a left join to the fact table and performed vendor, date, zone and overall KPI analysis.

## Verified table counts
| Table | Records |
|---|---:|
| stg_taxi_trips | 49,919 |
| stg_taxi_zones | 265 |
| dim_date | 4 |
| dim_vendor | 3 |
| dim_zone | 266 |
| fact_trips | 49,919 |

The original Week 6 CSV sample was counted as 50,000 trips. The Week 5 MySQL staging table contains 49,919; the cause of the 81-row difference was not independently verified. All 49,919 staging rows are reflected in the final fact count.

## SCD Type 2 results
| Zone key | Location ID | Effective from | Effective to | Current | Pickup trips |
|---:|---:|---|---|---:|---:|
| 229 | 229 | 1900-01-01 | 2025-02-03 | 0 | 862 |
| 512 | 229 | 2025-02-03 | NULL | 1 | 0 |

Original zone: Sutton Place/Turtle Bay North. Updated zone: Sutton Place/Turtle Bay North (Updated). The new version is a simulated change, not an actual TLC change. Total versions: 266; unique locations: 265; active versions: 265; historical versions: 1.

## Analysis
| KPI | Result |
|---|---:|
| Trips | 49,919 |
| Total trip amount | $1,314,317.83 |
| Average fare | $18.09 |
| Average distance | 3.45 miles |

Vendor 2 recorded 39,440 trips; Vendor 1 recorded 10,469 and Vendor 7 recorded 10. East Village had the largest pickup count (2,937). January 1, 2025 accounted for 41,941 trips in this sample. These results describe the imported sample, not the complete NYC taxi population.

## Normalized vs dimensional modelling (five points)
1. Normalized models separate entities to reduce redundancy; dimensional models organize measurable events into facts and descriptive attributes into dimensions.
2. Normalized models commonly support OLTP; dimensional models commonly support OLAP reporting and aggregation.
3. Normalized databases may require more joins; a star schema uses direct fact-to-dimension joins.
4. Normalization prioritizes update consistency; dimensions may deliberately repeat descriptive values to simplify analytics.
5. SCD Type 2 preserves versions in dimensions through surrogate keys; normalization alone does not automatically preserve historical versions.

## Reproduce
Open the SQL file in MySQL Workbench. Create the database, manually import the two CSV files as the named staging tables and execute the remaining sections in order. Use an empty database for the load; repeating inserts on populated tables is not safe. Run the SCD change transaction once and verify its row counts before committing. Auto-generated surrogate keys may differ on a fresh database. The SQL file is a cleaned reproduction of the supplied script (the incomplete vendor insert has been restored); the supplied Workbench screenshots are evidence of the actual run.

Open the editable .drawio file in diagrams.net / Draw.io to inspect the one-to-many relationships. Refer to the report and full screenshot PDF for results. Git branch/commit/PR and Drive upload should be completed by the student.

## Sources
- [CLE GitHub repository](https://github.com/Siddharth-Labhade111/CLE)
- [Assignment Google Drive folder](https://drive.google.com/drive/folders/1QfuSvotSKnZbFCYdl1JrbPoJ-paAvnDD?usp=sharing)
