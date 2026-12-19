# CLE Week 08 Assignment – Delta Lake Fundamentals

**Name:** Labhade Siddharth Popat  
**Email:** siddharthlabhade111@gmail.com  
**College:** Sanjivani College Of Engineering, Kopargaon  
**Mentor:** Kunal Kelkar  
**Domain:** Big Data & EDW  
**Date:** 19 December 2026  

---

## Sources

- [GitHub Repository – CLE](https://github.com/Siddharth-Labhade111/CLE)
- [NYC TLC Yellow Taxi Dataset](https://www.nyc.gov/site/tlc/about/tlc-trip-record-data.page)
- [Databricks Delta Lake Reference](https://docs.databricks.com/aws/en/tables/history)
- [Assignment Report with Screenshots](CLE_Week_08_Delta_Lake_Simple_Report.pdf)

---

## Week 08 Summary

This week, I covered the fundamentals of Delta Lake in Databricks. I learned how Delta Lake stores data using Parquet files and maintains a transaction log to keep track of changes. I also understood how Delta tables can be updated, restored and maintained.

For the practical assignment, I used the NYC Yellow Taxi dataset for January 2025. I worked with PySpark and Spark SQL in Databricks Free Edition and tested the operations on 100,000 initial records.

---

## Key Learnings

- Delta Lake adds transaction support and table history to data stored in Parquet format.
- ACID transactions help keep data consistent when changes are made to a table.
- `MERGE INTO` can update existing records and insert new records in one operation.
- Time travel allows us to view earlier versions of a table without restoring it.
- `RESTORE` helps recover a table to a previous version when incorrect changes are made.
- `OPTIMIZE` combines small active data files, while `VACUUM` removes old files that are eligible for deletion.
- `DESCRIBE HISTORY` and `DESCRIBE DETAIL` help track table operations and check table information.

---

## Tools and Dataset

- **Tools:** Databricks, PySpark, Spark SQL, Unity Catalog and Delta Lake.
- **Dataset:** NYC TLC Yellow Taxi Trip Records, January 2025 (Parquet).
- **Delta table:** `workspace.cle_week08.taxi_trips_delta`
- **Initial records:** 100,000

---

## Hands-on Practices and Results

### Task 1: Create a Delta Table

I loaded the Yellow Taxi Parquet data using PySpark, removed records with missing required values and negative fares, and selected 100,000 records.

I added a unique `trip_id` and an `is_simulated` column. Then I saved the data as a Delta table and checked the table using `DESCRIBE HISTORY` and `DESCRIBE DETAIL`.

**Result:** The Delta table was created successfully with 100,000 records at version 0.

---

### Task 2: Update and Insert Records Using MERGE

I selected five existing trips and increased their fare and total amount by $5. I also created one new trip with a different trip ID. These were simulated practice records, saved in a corrected Parquet file.

I used `MERGE INTO` to match records based on the trip ID. Existing records were updated and the new record was inserted.

| Description | Result |
|---|---:|
| Records before MERGE | 100,000 |
| Records updated | 5 |
| Records inserted | 1 |
| Records after MERGE | 100,001 |

I verified the result using the row count and Delta table history.

---

### Task 3: Time Travel and RESTORE

After MERGE, I saved version 1 as the correct version of the table. I intentionally changed the fare of one simulated trip from $28.30 to -$999.00 to test recovery.

I used `VERSION AS OF` to check the earlier version and then used `RESTORE TABLE TO VERSION AS OF 1` to recover the correct data.

| Description | Fare |
|---|---:|
| Original fare | $28.30 |
| Incorrect fare | -$999.00 |
| Restored fare | $28.30 |

**Result:** The correct fare was restored successfully.

---

### Task 4: OPTIMIZE and VACUUM

I checked the number of active data files before and after running `OPTIMIZE`. The three active files were combined into one. The data size changed slightly.

| Description | Before OPTIMIZE | After OPTIMIZE |
|---|---:|---:|
| Active files | 3 | 1 |
| Data size (bytes) | 3,662,024 | 3,662,779 |

I then ran `VACUUM DRY RUN`. No files were eligible for removal. I ran `VACUUM`, and no files were deleted.

---

## Final Results

| Validation | Result |
|---|---:|
| Total records | 100,001 |
| Unique trip IDs | 100,001 |
| Invalid fares | 0 |
| MERGE validation | Passed |
| RESTORE validation | Passed |
| Files deleted by VACUUM | 0 |

All data quality checks passed, and I completed all four Week 08 practical tasks successfully.

The actual Databricks execution screenshots are included in the [assignment report](CLE_Week_08_Delta_Lake_Simple_Report.pdf).

---

## Conclusion

Through this assignment, I learned how to create and manage Delta tables, update and insert records, recover data using time travel and RESTORE, and maintain Delta tables using OPTIMIZE and VACUUM.
