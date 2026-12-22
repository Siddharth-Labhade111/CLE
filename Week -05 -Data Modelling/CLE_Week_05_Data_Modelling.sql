-- CLE Week 05 | Data Modelling | Labhade Siddharth Popat
-- MySQL 8.0. Execute section by section on a fresh assignment database.
-- Import both CSVs manually with MySQL Workbench Table Data Import Wizard:
-- irx2-vgm4.csv -> stg_taxi_trips; taxi_zone_lookup.csv -> stg_taxi_zones.
-- Do not rerun dimension/fact INSERT sections on populated tables.

CREATE DATABASE IF NOT EXISTS cle_week05;
USE cle_week05;
SHOW DATABASES;
SHOW TABLES;

-- Workbench CSV import takes place here; then validate staging.
SELECT COUNT(*) AS total_taxi_records FROM stg_taxi_trips;
SELECT COUNT(*) AS total_zone_records FROM stg_taxi_zones;
DESCRIBE stg_taxi_trips;
DESCRIBE stg_taxi_zones;
SELECT * FROM stg_taxi_trips LIMIT 10;
SELECT * FROM stg_taxi_zones LIMIT 10;
SELECT 'Taxi Trips' AS dataset, COUNT(*) AS total_records FROM stg_taxi_trips
UNION ALL SELECT 'Taxi Zones', COUNT(*) FROM stg_taxi_zones;

-- Create the three dimensions and central fact table.
CREATE TABLE IF NOT EXISTS dim_date (
    date_key DATE PRIMARY KEY,
    day_of_month INT,
    month_number INT,
    month_name VARCHAR(20),
    year_number INT,
    day_name VARCHAR(20)
);
CREATE TABLE IF NOT EXISTS dim_vendor (
    vendor_id INT PRIMARY KEY,
    vendor_name VARCHAR(100)
);
CREATE TABLE IF NOT EXISTS dim_zone (
    zone_key INT AUTO_INCREMENT PRIMARY KEY,
    location_id INT NOT NULL,
    borough VARCHAR(100),
    zone VARCHAR(150),
    service_zone VARCHAR(100),
    effective_from DATETIME NOT NULL,
    effective_to DATETIME,
    is_current BOOLEAN DEFAULT TRUE,
    UNIQUE (location_id, effective_from)
);
CREATE TABLE IF NOT EXISTS fact_trips (
    trip_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    date_key DATE NOT NULL,
    vendor_id INT NOT NULL,
    pickup_zone_key INT NOT NULL,
    dropoff_zone_key INT NOT NULL,
    pickup_datetime DATETIME NOT NULL,
    dropoff_datetime DATETIME,
    passenger_count INT,
    trip_distance DECIMAL(12,2),
    fare_amount DECIMAL(12,2),
    tip_amount DECIMAL(12,2),
    total_amount DECIMAL(12,2),
    FOREIGN KEY (date_key) REFERENCES dim_date(date_key),
    FOREIGN KEY (vendor_id) REFERENCES dim_vendor(vendor_id),
    FOREIGN KEY (pickup_zone_key) REFERENCES dim_zone(zone_key),
    FOREIGN KEY (dropoff_zone_key) REFERENCES dim_zone(zone_key)
);
SHOW TABLES;

-- Inspect raw timestamps and load dimensions.
SELECT tpep_pickup_datetime, tpep_dropoff_datetime
FROM stg_taxi_trips LIMIT 10;

-- Restored the SELECT clause missing from the pasted script.
INSERT INTO dim_vendor (vendor_id, vendor_name)
SELECT DISTINCT vendorid, CONCAT('Vendor ', vendorid)
FROM stg_taxi_trips WHERE vendorid IS NOT NULL;
SELECT * FROM dim_vendor;

INSERT INTO dim_zone (
    location_id, borough, zone, service_zone, effective_from, effective_to, is_current
)
SELECT LocationID, Borough, Zone, service_zone,
       '1900-01-01 00:00:00', NULL, TRUE
FROM stg_taxi_zones WHERE LocationID IS NOT NULL;
SELECT * FROM dim_zone LIMIT 10;
SELECT COUNT(*) AS total_zones, SUM(is_current = TRUE) AS active_zones
FROM dim_zone;

CREATE OR REPLACE VIEW v_taxi_trips_typed AS
SELECT vendorid,
    STR_TO_DATE(LEFT(TRIM(tpep_pickup_datetime), 19), '%Y-%m-%dT%H:%i:%s')
        AS pickup_datetime,
    STR_TO_DATE(LEFT(TRIM(tpep_dropoff_datetime), 19), '%Y-%m-%dT%H:%i:%s')
        AS dropoff_datetime,
    passenger_count, trip_distance, pulocationid, dolocationid,
    fare_amount, tip_amount, total_amount
FROM stg_taxi_trips;
SELECT * FROM v_taxi_trips_typed LIMIT 10;

INSERT INTO dim_date (date_key, day_of_month, month_number, month_name,
                      year_number, day_name)
SELECT DISTINCT DATE(pickup_datetime), DAY(pickup_datetime),
    MONTH(pickup_datetime), MONTHNAME(pickup_datetime),
    YEAR(pickup_datetime), DAYNAME(pickup_datetime)
FROM v_taxi_trips_typed WHERE pickup_datetime IS NOT NULL;
SELECT * FROM dim_date ORDER BY date_key;

-- Grain: one row per loaded trip. Resolve zone versions by event time.
INSERT INTO fact_trips (
    date_key, vendor_id, pickup_zone_key, dropoff_zone_key,
    pickup_datetime, dropoff_datetime, passenger_count,
    trip_distance, fare_amount, tip_amount, total_amount
)
SELECT dd.date_key, dv.vendor_id, pu.zone_key, dz.zone_key,
    t.pickup_datetime, t.dropoff_datetime, t.passenger_count,
    t.trip_distance, t.fare_amount, t.tip_amount, t.total_amount
FROM v_taxi_trips_typed t
JOIN dim_date dd ON DATE(t.pickup_datetime) = dd.date_key
JOIN dim_vendor dv ON t.vendorid = dv.vendor_id
JOIN dim_zone pu ON t.pulocationid = pu.location_id
    AND t.pickup_datetime >= pu.effective_from
    AND (pu.effective_to IS NULL OR t.pickup_datetime < pu.effective_to)
JOIN dim_zone dz ON t.dolocationid = dz.location_id
    AND t.dropoff_datetime >= dz.effective_from
    AND (dz.effective_to IS NULL OR t.dropoff_datetime < dz.effective_to);

-- SCD Type 2: simulated change to LocationID 229.
-- Run as a single transaction, once after loading facts.
-- Cutoff: day after latest loaded pickup/drop-off. Observed: 2025-02-03.
SELECT * FROM dim_zone WHERE location_id = 229;

START TRANSACTION;
SET @location_id = 229;
SET @change_date = (
    SELECT DATE_ADD(DATE(GREATEST(MAX(pickup_datetime), MAX(dropoff_datetime))),
                    INTERVAL 1 DAY)
    FROM fact_trips
);
SET @old_zone_key = NULL;
SELECT zone_key INTO @old_zone_key
FROM dim_zone WHERE location_id = @location_id AND is_current = TRUE
FOR UPDATE;

UPDATE dim_zone
SET effective_to = @change_date, is_current = FALSE
WHERE zone_key = @old_zone_key AND is_current = TRUE
    AND effective_from < @change_date;
SET @expired_rows = ROW_COUNT();

INSERT INTO dim_zone (
    location_id, borough, zone, service_zone, effective_from, effective_to, is_current
)
SELECT location_id, borough, CONCAT(zone, ' (Updated)'), service_zone,
       @change_date, NULL, TRUE
FROM dim_zone
WHERE zone_key = @old_zone_key AND is_current = FALSE
    AND effective_to = @change_date AND @expired_rows = 1;
SET @inserted_rows = ROW_COUNT();
SELECT @expired_rows AS expired_rows, @inserted_rows AS inserted_rows;
-- On the first run, verify 1 expired and 1 inserted before committing.
-- If either value is unexpected, execute ROLLBACK instead of COMMIT.
COMMIT;

-- Verify the historical and current records and their fact relationships.
SELECT * FROM dim_zone WHERE location_id = 229 ORDER BY effective_from;
SELECT COUNT(*) AS total_versions,
    COUNT(DISTINCT location_id) AS unique_locations,
    SUM(is_current = TRUE) AS active_records,
    SUM(is_current = FALSE) AS historical_records
FROM dim_zone;

SELECT z.zone_key, z.location_id, z.zone, z.is_current,
       COUNT(f.trip_id) AS pickup_trips
FROM dim_zone z
LEFT JOIN fact_trips f ON z.zone_key = f.pickup_zone_key
WHERE z.location_id = 229
GROUP BY z.zone_key, z.location_id, z.zone, z.is_current
ORDER BY z.zone_key;

-- Final row count reconciliation.
SELECT 'Staging Trips' AS table_name, COUNT(*) AS total_records FROM stg_taxi_trips
UNION ALL SELECT 'Staging Zones', COUNT(*) FROM stg_taxi_zones
UNION ALL SELECT 'Date Dimension', COUNT(*) FROM dim_date
UNION ALL SELECT 'Vendor Dimension', COUNT(*) FROM dim_vendor
UNION ALL SELECT 'Zone Dimension', COUNT(*) FROM dim_zone
UNION ALL SELECT 'Fact Trips', COUNT(*) FROM fact_trips;

-- Vendor-wise analysis.
SELECT dv.vendor_id, dv.vendor_name, COUNT(*) AS total_trips,
       ROUND(SUM(f.total_amount), 2) AS total_amount,
       ROUND(AVG(f.fare_amount), 2) AS average_fare
FROM fact_trips f JOIN dim_vendor dv ON f.vendor_id = dv.vendor_id
GROUP BY dv.vendor_id, dv.vendor_name ORDER BY total_trips DESC;

-- Top 10 pickup zones.
SELECT z.borough, z.zone, COUNT(*) AS total_trips,
       ROUND(SUM(f.total_amount), 2) AS total_amount
FROM fact_trips f JOIN dim_zone z ON f.pickup_zone_key = z.zone_key
GROUP BY z.borough, z.zone ORDER BY total_trips DESC LIMIT 10;

-- Date-wise analysis.
SELECT d.date_key, d.day_name, COUNT(*) AS total_trips,
       ROUND(SUM(f.total_amount), 2) AS total_amount
FROM fact_trips f JOIN dim_date d ON f.date_key = d.date_key
GROUP BY d.date_key, d.day_name ORDER BY d.date_key;

-- Overall KPIs.
SELECT COUNT(*) AS total_trips,
       ROUND(SUM(total_amount), 2) AS total_amount,
       ROUND(AVG(fare_amount), 2) AS average_fare,
       ROUND(AVG(trip_distance), 2) AS average_distance
FROM fact_trips;
