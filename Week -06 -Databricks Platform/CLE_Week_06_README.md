# CLE Week 06 - Databricks Platform

**Name:** Labhade Siddharth Popat  
**College:** Sanjivani College Of Engineering, Kopargaon  
**Mentor:** Kunal Kelkar  
**Domain:** Big Data & EDW

## Overview

In Week 06, I explored the Databricks platform and gained hands-on experience with Unity Catalog, managed volumes, Databricks SQL and Git integration. I used the same NYC Yellow Taxi data sample and zone lookup used for the subsequent Spark assignment.

## Tools and datasets

- Databricks Free Edition (SQL Editor, Workspace, Unity Catalog and serverless compute)
- Git and GitHub
- NYC Yellow Taxi Trip Data: `irx2-vgm4.csv` (50,000 records)
- Taxi Zone Lookup: `taxi_zone_lookup.csv` (265 records)

## Hands-on tasks

### 1. Create Unity Catalog objects

I created the following catalog hierarchy:

```text
cle_catalog
└── week06
    └── taxi_files (managed volume)
        ├── irx2-vgm4.csv
        └── taxi_zone_lookup.csv
```

I used SQL CREATE statements and verified the objects using SHOW statements.

### 2. Upload and query files

I uploaded both CSV files to:

```text
/Volumes/cle_catalog/week06/taxi_files/
```

I used `read_files()` with CSV format and header options to read the files directly, `LIMIT 10` for sample previews and `COUNT(*)` to verify record counts.

| Validation | Result |
|---|---:|
| Files uploaded | 2 |
| Taxi records | 50,000 |
| Zone lookup records | 265 |
| Sample rows displayed per file | 10 |

### 3. GitHub integration

I linked my GitHub account in Databricks Settings > Linked accounts. The first attempt returned an invalid authorization state, which was resolved after retrying. I created the CLE Git folder with my repository and verified that the existing files and folders appeared on the `main` branch.

Repository: [CLE](https://github.com/Siddharth-Labhade111/CLE)

## Key learnings

- Navigating the Databricks workspace and SQL Editor.
- Understanding Unity Catalog's catalog, schema, table and volume organisation.
- Creating and verifying a catalog, schema and managed volume.
- Uploading files and understanding volume paths.
- Reading CSV files directly using SQL and configuring the header option.
- Previewing trip and location data and validating record counts.
- Understanding the role of serverless compute in SQL execution.
- Linking a GitHub account and cloning a repository through a Databricks Git folder.
- Maintaining code in version control without storing credentials in the repository.

## How to reproduce

1. Open Databricks SQL Editor and execute Task 1 in `CLE_Week_06_Databricks_Platform.sql`.
2. Upload both CSV files into the managed volume.
3. Execute the file listing, sample queries and record-count queries in Task 2.
4. Link GitHub in Databricks and create a Git folder using the CLE repository URL.
5. Verify the resulting objects, counts and repository contents.

## Dataset sources

- [NYC Open Data - 2025 Yellow Taxi Trip Data](https://data.cityofnewyork.us/Transportation/2025-Yellow-Taxi-Trip-Data/irx2-vgm4)
- [50,000-row CSV request](https://data.cityofnewyork.us/resource/irx2-vgm4.csv?$limit=50000)
- [Taxi Zone Lookup CSV](https://d37ci6vzurychx.cloudfront.net/misc/taxi_zone_lookup.csv)

## Assignment files

- `CLE_Week_06_Databricks_Platform.sql` - SQL statements used for setup and verification.
- `CLE_Week_06_Databricks_Platform_Simple_Report.pdf` - Assignment report.
- `CLE_Week_06_Databricks_Platform_Screenshots_Compact.pdf` - Full execution screenshots.
- [Google Drive assignment files](https://drive.google.com/drive/folders/1QfuSvotSKnZbFCYdl1JrbPoJ-paAvnDD?usp=sharing)

## Conclusion

All three required platform tasks were completed. This assignment helped me understand how to organise files in Unity Catalog, explore them using Databricks SQL, and connect the development workspace to GitHub for version control.
