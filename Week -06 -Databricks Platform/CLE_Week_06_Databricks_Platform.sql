-- CLE Week 06 Assignment: Databricks Platform
-- Author: Labhade Siddharth Popat
-- Run in Databricks SQL Editor.

-- TASK 1: Create and verify Unity Catalog objects.
CREATE CATALOG IF NOT EXISTS cle_catalog;
CREATE SCHEMA IF NOT EXISTS cle_catalog.week06;
CREATE VOLUME IF NOT EXISTS cle_catalog.week06.taxi_files;

SHOW CATALOGS;
SHOW SCHEMAS IN cle_catalog;
SHOW VOLUMES IN cle_catalog.week06;

-- TASK 2: Upload and query raw CSV files.
-- Before running the statements below, upload irx2-vgm4.csv
-- and taxi_zone_lookup.csv to /Volumes/cle_catalog/week06/taxi_files/
-- using the Databricks volume upload interface.
LIST '/Volumes/cle_catalog/week06/taxi_files/';

SELECT *
FROM read_files(
    '/Volumes/cle_catalog/week06/taxi_files/irx2-vgm4.csv',
    format => 'csv',
    header => true
)
LIMIT 10;

SELECT *
FROM read_files(
    '/Volumes/cle_catalog/week06/taxi_files/taxi_zone_lookup.csv',
    format => 'csv',
    header => true
)
LIMIT 10;

-- Expected result: 50000
SELECT COUNT(*) AS total_taxi_records
FROM read_files(
    '/Volumes/cle_catalog/week06/taxi_files/irx2-vgm4.csv',
    format => 'csv',
    header => true
);

-- Expected result: 265
SELECT COUNT(*) AS total_zone_records
FROM read_files(
    '/Volumes/cle_catalog/week06/taxi_files/taxi_zone_lookup.csv',
    format => 'csv',
    header => true
);

-- TASK 3: GitHub integration (manual steps, not SQL).
-- Link GitHub in Settings > Linked accounts.
-- Create a Git folder in Workspace using:
-- https://github.com/Siddharth-Labhade111/CLE.git
-- Git folder: CLE; branch verified: main.
