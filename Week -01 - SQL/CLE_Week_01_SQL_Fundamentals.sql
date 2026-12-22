-- Celebal Learning Engagement (CLE), Week 01 - SQL Fundamentals
-- Labhade Siddharth Popat | Big Data & EDW
-- MySQL 8.0. Existing Week 05 staging tables are the data source.
-- Run the CREATE TABLE statements only once. If taxi_trips and taxi_zones
-- already exist, skip those two statements and run the remaining queries.

CREATE DATABASE IF NOT EXISTS cle_week01;

USE cle_week01;

SHOW DATABASES;
SHOW TABLES;

USE cle_week01;

CREATE TABLE taxi_trips AS
SELECT * FROM cle_week05.stg_taxi_trips;

CREATE TABLE taxi_zones AS
SELECT * FROM cle_week05.stg_taxi_zones;

SHOW TABLES;

-- Validate and inspect the loaded tables
SELECT 'Taxi Trips' AS dataset,
       COUNT(*) AS total_records
FROM taxi_trips
UNION ALL
SELECT 'Taxi Zones',
       COUNT(*)
FROM taxi_zones;

DESCRIBE taxi_trips;
DESCRIBE taxi_zones;

SELECT *
FROM taxi_trips
LIMIT 10;

SELECT *
FROM taxi_zones
LIMIT 10;

-- Q01. Long-distance trips
SELECT
    vendorid,
    trip_distance,
    passenger_count,
    fare_amount,
    total_amount
FROM taxi_trips
WHERE trip_distance > 10
ORDER BY trip_distance DESC
LIMIT 10;

-- Q02. Credit card trips in a fare range
SELECT
    vendorid,
    payment_type,
    trip_distance,
    fare_amount,
    total_amount
FROM taxi_trips
WHERE payment_type = 1
AND fare_amount BETWEEN 20 AND 50
ORDER BY fare_amount DESC
LIMIT 10;

-- Q03. Overall trip metrics
SELECT
    COUNT(*) AS total_trips,
    ROUND(SUM(total_amount), 2) AS total_amount,
    ROUND(AVG(fare_amount), 2) AS average_fare,
    ROUND(AVG(trip_distance), 2) AS average_distance,
    MIN(fare_amount) AS minimum_fare,
    MAX(fare_amount) AS maximum_fare
FROM taxi_trips;

-- Q04. Vendor-wise analysis
SELECT
    vendorid,
    COUNT(*) AS total_trips,
    ROUND(SUM(total_amount), 2) AS total_amount,
    ROUND(AVG(fare_amount), 2) AS average_fare
FROM taxi_trips
GROUP BY vendorid
ORDER BY total_trips DESC;

-- Q05. Payment method analysis
SELECT
    payment_type,
    CASE payment_type
        WHEN 0 THEN 'Flex Fare'
        WHEN 1 THEN 'Credit Card'
        WHEN 2 THEN 'Cash'
        WHEN 3 THEN 'No Charge'
        WHEN 4 THEN 'Dispute'
        WHEN 5 THEN 'Unknown'
        WHEN 6 THEN 'Voided Trip'
        ELSE 'Other'
    END AS payment_method,
    COUNT(*) AS total_trips,
    ROUND(SUM(total_amount), 2) AS total_amount
FROM taxi_trips
GROUP BY payment_type
ORDER BY total_trips DESC;

-- Q06. Pickup locations with more than 500 trips
SELECT
    pulocationid,
    COUNT(*) AS total_trips,
    ROUND(SUM(total_amount), 2) AS total_amount
FROM taxi_trips
GROUP BY pulocationid
HAVING COUNT(*) > 500
ORDER BY total_trips DESC;

-- Q07. Borough-wise trip analysis
SELECT
    z.Borough,
    COUNT(*) AS total_trips,
    ROUND(SUM(t.total_amount), 2) AS total_amount,
    ROUND(AVG(t.trip_distance), 2) AS average_distance
FROM taxi_trips t
INNER JOIN taxi_zones z
    ON t.pulocationid = z.LocationID
GROUP BY z.Borough
ORDER BY total_trips DESC;

-- Q08. Top ten pickup/drop-off zone pairs
SELECT
    pu.Zone AS pickup_zone,
    dz.Zone AS dropoff_zone,
    COUNT(*) AS total_trips,
    ROUND(SUM(t.total_amount), 2) AS total_amount
FROM taxi_trips t
INNER JOIN taxi_zones pu
    ON t.pulocationid = pu.LocationID
INNER JOIN taxi_zones dz
    ON t.dolocationid = dz.LocationID
GROUP BY pu.Zone, dz.Zone
ORDER BY total_trips DESC
LIMIT 10;

-- Q09. Check unmatched pickup locations
SELECT
    COUNT(*) AS unmatched_pickup_records
FROM taxi_trips t
LEFT JOIN taxi_zones z
    ON t.pulocationid = z.LocationID
WHERE z.LocationID IS NULL;

-- Q10. Date-wise analysis using a CTE
WITH daily_summary AS (
    SELECT
        DATE(
            STR_TO_DATE(
                LEFT(TRIM(tpep_pickup_datetime), 19),
                '%Y-%m-%dT%H:%i:%s'
            )
        ) AS pickup_date,
        COUNT(*) AS total_trips,
        ROUND(SUM(total_amount), 2) AS total_amount
    FROM taxi_trips
    GROUP BY pickup_date
)
SELECT
    pickup_date,
    total_trips,
    total_amount
FROM daily_summary
ORDER BY pickup_date;

-- Q11. Rank vendors by trip count
WITH vendor_summary AS (
    SELECT
        vendorid,
        COUNT(*) AS total_trips,
        ROUND(SUM(total_amount), 2) AS total_amount
    FROM taxi_trips
    GROUP BY vendorid
)
SELECT
    vendorid,
    total_trips,
    total_amount,
    RANK() OVER (
        ORDER BY total_trips DESC
    ) AS vendor_rank
FROM vendor_summary
ORDER BY vendor_rank;

-- Q12. Running totals of trips and total amount
WITH daily_summary AS (
    SELECT
        DATE(
            STR_TO_DATE(
                LEFT(TRIM(tpep_pickup_datetime), 19),
                '%Y-%m-%dT%H:%i:%s'
            )
        ) AS pickup_date,
        COUNT(*) AS total_trips,
        ROUND(SUM(total_amount), 2) AS total_amount
    FROM taxi_trips
    GROUP BY pickup_date
)
SELECT
    pickup_date,
    total_trips,
    total_amount,
    SUM(total_trips) OVER (
        ORDER BY pickup_date
        ROWS BETWEEN UNBOUNDED PRECEDING
        AND CURRENT ROW
    ) AS running_total_trips,
    ROUND(
        SUM(total_amount) OVER (
            ORDER BY pickup_date
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ), 2
    ) AS running_total_amount
FROM daily_summary
ORDER BY pickup_date;

-- Q13. Top three pickup zones per borough
WITH zone_summary AS (
    SELECT
        z.Borough,
        z.LocationID,
        z.Zone,
        COUNT(*) AS total_trips,
        ROUND(SUM(t.total_amount), 2) AS total_amount
    FROM taxi_trips t
    INNER JOIN taxi_zones z
        ON t.pulocationid = z.LocationID
    GROUP BY
        z.Borough,
        z.LocationID,
        z.Zone
),
ranked_zones AS (
    SELECT
        Borough,
        LocationID,
        Zone,
        total_trips,
        total_amount,
        ROW_NUMBER() OVER (
            PARTITION BY Borough
            ORDER BY total_trips DESC, LocationID
        ) AS zone_rank
    FROM zone_summary
)
SELECT *
FROM ranked_zones
WHERE zone_rank <= 3
ORDER BY Borough, zone_rank;
