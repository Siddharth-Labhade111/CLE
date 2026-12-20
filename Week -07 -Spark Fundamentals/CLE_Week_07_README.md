# CLE Week 07 Assignment – Spark Fundamentals

**Name:** Labhade Siddharth Popat  
**Email:** siddharthlabhade111@gmail.com  
**College:** Sanjivani College Of Engineering, Kopargaon  
**Mentor:** Kunal Kelkar  
**Domain:** Big Data & EDW  
**Date:** 20 December 2026

---

## Sources

- [GitHub repository](https://github.com/Siddharth-Labhade111/CLE)
- [Google Drive – assignment files](https://drive.google.com/drive/folders/1QfuSvotSKnZbFCYdl1JrbPoJ-paAvnDD?usp=sharing)
- [NYC Open Data – 2025 Yellow Taxi Trip Data](https://data.cityofnewyork.us/Transportation/2025-Yellow-Taxi-Trip-Data/irx2-vgm4)
- [Taxi trip CSV – 50,000-row extract](https://data.cityofnewyork.us/resource/irx2-vgm4.csv?$limit=50000)
- [NYC TLC Taxi Zone Lookup CSV](https://d37ci6vzurychx.cloudfront.net/misc/taxi_zone_lookup.csv)

---

## Week 07 Summary

This week, I learned Apache Spark fundamentals and practised PySpark DataFrame operations using Databricks. I worked with NYC Yellow Taxi trip data and a taxi zone lookup file. I loaded and cleaned the CSV data, performed transformations and actions, joined the datasets, calculated useful summaries and explored Spark execution plans.

## Key Learnings

- Difference between transformations and actions in Spark.
- Reading CSV files and understanding DataFrame schemas.
- Cleaning data and creating new columns using PySpark.
- Grouping and aggregating data for analysis.
- Joining datasets using common location IDs.
- Using window functions for ranking and group-level averages.
- Understanding broadcast hash join and sort-merge join from physical plans.
- Validating record counts and data quality after processing.

---

## Tools and Dataset

- Databricks Free Edition (Serverless)
- Apache Spark and PySpark
- NYC Yellow Taxi trip dataset: 50,000 records, 21 columns (CSV).
- Taxi zone lookup dataset: 265 records, 4 columns (CSV).

## Hands-on Practices

### 1. Data Loading and Cleaning

I loaded both CSV files, checked their schemas and displayed sample records. After filtering records that failed my cleaning rules, I retained 47,731 records out of 50,000.

### 2. DataFrame Transformations

| Operation | Practice |
|---|---|
| select() | Selected important trip columns |
| filter() | Identified trips with fares above $50 |
| withColumn() | Calculated trip duration |
| withColumnRenamed() | Renamed vendorid to vendor_id |
| orderBy() | Sorted trips by total amount |
| distinct() | Identified five payment codes (0–4) |
| drop() | Removed request_source in a separate example |
| to_date(), hour() | Extracted pickup date and hour |
| when(), otherwise() | Classified short, medium and long trips |
| groupBy(), agg() | Calculated vendor-wise summaries |

### 3. DataFrame Actions

I practised count(), first(), take(), show() and collect(). I used collect() only for a small aggregated vendor summary.

### 4. Joins and Aggregations

I used left joins to match the pickup and drop-off location IDs with the zone lookup file. The number of rows remained the same before and after the joins.

| Vendor ID | Total trips | Total recorded amount (USD) | Average fare (USD) | Average distance (miles) |
|---|---:|---:|---:|---:|
| 2 | 37,502 | 1,049,420.73 | 19.28 | 3.56 |
| 1 | 10,229 | 267,036.59 | 17.78 | 3.33 |

I also calculated hourly trip totals and identified the most popular pickup zones in the sample.

### 5. Window Functions and Execution Plans

I used dense_rank() to rank pickup zones within each borough, including tied ranks. I also calculated average fares for each vendor using a window function.

I used explain(mode="formatted") to check the initial physical plans and observed broadcast hash left outer joins and a sort-merge inner join, including shuffle exchange stages. I did not benchmark their performance.

---

## Results

| Metric | Result |
|---|---:|
| Original taxi records | 50,000 |
| Cleaned records | 47,731 |
| Removed records | 2,269 |
| Records retained | 95.46% |
| Joined records | 47,731 |
| Invalid records according to cleaning rules | 0 |
| Unmatched pickup zones | 0 |
| Unmatched drop-off zones | 0 |
| Aggregated trip count | 47,731 |
| Total recorded trip amount (USD) | 1,316,457.32 |
| Average fare (USD) | 18.96 |
| Average distance (miles) | 3.51 |
| Recorded tips (USD) | 157,419.21 |

Top three pickup zones in the sample:

1. East Village – 2,840 trips
2. Clinton East – 1,836 trips
3. JFK Airport – 1,827 trips

All final data quality assertions passed.

**Note:** The cleaned sample contains only four distinct pickup dates, ranging from 31 December 2024 to 1 February 2025. These results describe the selected 50,000-row extract, not the entire month or all NYC taxi trips. The total amount is the sum of recorded total_amount values, not net profit.

---

## Conclusion

Through this assignment, I gained practical knowledge of Spark DataFrames and learned how to clean, transform, join and analyse CSV data. I also understood the importance of checking data quality and reading Spark execution plans.

**Assignment status: Completed.**

