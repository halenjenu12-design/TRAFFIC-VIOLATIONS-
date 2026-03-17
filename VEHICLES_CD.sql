USE traffic_db;
CREATE TABLE vehicles_RAW(
    vehicle_id INT PRIMARY KEY,
    vehicle_type VARCHAR(50),
    fuel_type VARCHAR(50),
    owner_city VARCHAR(100),
    registration_year VARCHAR(20),
    owner_age INT
);

SELECT*FROM vehicles_RAW;

CREATE TABLE VEHICLES LIKE vehicles_RAW;
INSERT INTO VEHICLES 
SELECT * FROM vehicles_RAW;

SELECT * FROM vehicles;
SELECT vehicle_id, COUNT(*) 
FROM vehicles
GROUP BY vehicle_id
HAVING COUNT(*) > 1;

SELECT * FROM vehicles;


CREATE TABLE VEHICLES_CLEAN AS select distinct * from VEHICLES;
SELECT * FROM VEHICLES_CLEAN;

SELECT *FROM VEHICLES_CLEAN;
WHERE vehicle_type IS NULL 
   OR vehicle_type = '';
   
SELECT * FROM VEHICLES_CLEAN;

SET SQL_SAFE_UPDATE = 0;

UPDATE VEHICLES_CLEAN
SET vehicle_type = 'UNKNOWN'  
WHERE vehicle_type IS NULL OR vehicle_type = '';
SET SQL_SAFE_UPDATES = 1;
SELECT * FROM VEHICLES_CLEAN;

SELECT *FROM VEHICLES_CLEAN
WHERE TRIM(vehicle_type) = ''
   OR TRIM(fuel_type) = ''
   OR TRIM(owner_city) = '';
SET SQL_SAFE_UPDATES = 0;
UPDATE VEHICLES_CLEAN
SET 
    fuel_type = 'UNKNOWN'
WHERE TRIM(fuel_type) = '';

UPDATE VEHICLES_CLEAN
SET 
    owner_city = 'UNKNOWN'
WHERE TRIM(owner_city) = '';

SET SQL_SAFE_UPDATES = 1;
select * from VEHICLES_CLEAN;


update VEHICLES_CLEAN
set fuel_type = upper(trim(fuel_type))
where fuel_type in ('Petrol','Diesel');
select * from VEHICLES_CLEAN;


UPDATE VEHICLES_CLEAN
SET owner_city = 'Hyderabad'
WHERE LOWER(owner_city) = 'hyd';
UPDATE vehicles
SET owner_city = 'Bangalore'
WHERE LOWER(owner_city) = 'blr';
select * from VEHICLES_CLEAN;

SET SQL_SAFE_UPDATES = 0;

UPDATE VEHICLES_CLEAN
SET owner_city = UPPER(owner_city)
WHERE owner_city IN ('Chennai','Hyderabad','Bengaluru','Mumbai','Pune','Kolkata','Delhi');

select distinct owner_city from VEHICLES_CLEAN;

select distinct * from VEHICLES_CLEAN;
SELECT *FROM VEHICLES_CLEAN
WHERE TRIM(vehicle_type) = ''
   OR TRIM(fuel_type) = ''
   OR TRIM(owner_city) = '';
   
select * from VEHICLES_CLEAN
where trim (registration_year)= ' '
   or trim (owner_age) = ' ';
   
select * from VEHICLES_CLEAN;

UPDATE VEHICLES_CLEAN
SET owner_age = 0
WHERE TRIM(owner_age ) = '';

select * from VEHICLES_CLEAN;

SELECT vehicle_type, COUNT(*)
FROM VEHICLES_CLEAN
GROUP BY vehicle_type;

SELECT fuel_type, COUNT(*)
FROM VEHICLES_CLEAN
GROUP BY fuel_type;

UPDATE VEHICLES_CLEAN
SET VEHICLE_TYPE = 'OTHER'
WHERE VEHICLE_TYPE = 'UNKNOWN';
SELECT * FROM VEHICLES_CLEAN;

UPDATE VEHICLES_CLEAN
SET FUEL_TYPE = 'OTHER'
WHERE FUEL_TYPE ='UNKNOWN';

UPDATE VEHICLES_CLEAN
SET owner_city = 'OTHER CITY'
WHERE TRIM(owner_city) = 'UNKNOWN';
select * from VEHICLES_CLEAN;

SELECT *FROM VEHICLES_CLEAN
WHERE registration_year > 2026;

SELECT *FROM VEHICLES_CLEAN
WHERE registration_year > YEAR(CURDATE());

#VEHICLE AGE

SELECT vehicle_id,
       registration_year,
       YEAR(CURDATE()) - registration_year AS vehicle_age
FROM VEHICLES_CLEAN;

SELECT *FROM VEHICLES_CLEAN
WHERE owner_age < 18;

ALTER TABLE VEHICLES_CLEAN
ADD vehicle_age INT;

SET SQL_SAFE_UPDATES = 0;
UPDATE VEHICLES_CLEAN
SET vehicle_age = 2026 - registration_year;
SET SQL_SAFE_UPDATES = 1;
SELECT *FROM VEHICLES_CLEAN;

SELECT registration_year, COUNT(*)
FROM VEHICLES_CLEAN
GROUP BY registration_year
ORDER BY registration_year;

SELECT *FROM VEHICLES_CLEAN;

# Total Vehicles (Main KPI)
SELECT COUNT(*) AS total_vehicles
FROM VEHICLES_CLEAN;

#Vehicle Type Distribution
SELECT vehicle_type, COUNT(*) AS total_vehicles
FROM VEHICLES_CLEAN
GROUP BY vehicle_type
ORDER BY total_vehicles DESC;

#Fuel Type Distribution
SELECT fuel_type, COUNT(*) AS total_vehicles
FROM VEHICLES_CLEAN
GROUP BY fuel_type
ORDER BY total_vehicles DESC;

#Vehicles by City
SELECT owner_city, COUNT(*) AS total_vehicles
FROM VEHICLES_CLEAN
GROUP BY owner_city
ORDER BY total_vehicles DESC;

#Vehicle Registration Trend
SELECT registration_year, COUNT(*) AS vehicles_registered
FROM VEHICLES_CLEAN
GROUP BY registration_year
ORDER BY registration_year;

#Vehicle Type vs Fuel Type
SELECT vehicle_type, fuel_type, COUNT(*) AS total
FROM VEHICLES_CLEAN
GROUP BY vehicle_type, fuel_type
ORDER BY vehicle_type;

#VEHICLE REGISTER IN LAST 5 YR
SELECT COUNT(*) AS vehicles_last_5_years
FROM VEHICLES_CLEAN
WHERE registration_year >= 2021;

##Vehicle Growth Rate by Year

SELECT registration_year,
COUNT(*) AS vehicles_registered,
COUNT(*) - LAG(COUNT(*)) OVER (ORDER BY registration_year) AS growth
FROM VEHICLES_CLEAN
GROUP BY registration_year
ORDER BY registration_year;

##City with Highest Vehicle Ownership

SELECT owner_city,
COUNT(*) AS total_vehicles
FROM VEHICLES_CLEAN
GROUP BY owner_city
ORDER BY total_vehicles DESC
LIMIT 5;

##Electric Vehicle Percentage

SELECT ROUND((COUNT(CASE WHEN fuel_type = 'ELECTRIC' THEN 1 END) * 100.0) / COUNT(*),2) AS electric_vehicle_percentage
FROM VEHICLES_CLEAN;

##Average Vehicle Age by Vehicle Type

SELECT 
vehicle_type,
ROUND(AVG(vehicle_age),2) AS avg_vehicle_age
FROM VEHICLES_CLEAN
GROUP BY vehicle_type
ORDER BY avg_vehicle_age DESC;



SELECT *,
CASE
    WHEN vehicle_age <= 3 THEN 'New'
    WHEN vehicle_age <= 7 THEN 'Mid Age'
    ELSE 'Old'
END AS vehicles_analysis
FROM VEHICLES_CLEAN;

SELECT * FROM VEHICLES_CLEAN;

###
SELECT vehicle_age,
COUNT(*) AS total_vehicles,
ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(),2) AS percentage
FROM
(SELECT 
CASE
    WHEN vehicle_age <= 3 THEN 'New'
    WHEN vehicle_age <= 7 THEN 'Mid Age'
    ELSE 'Old'
END AS vehicle_age
FROM VEHICLES_CLEAN
) AS age
GROUP BY vehicle_age;

select * from vehicles_CLEAN;

#######Violations by Vehicle Type
SELECT v.vehicle_type,
COUNT(vi.violation_id) AS total_violations
FROM vehicles v
JOIN violations vi
ON v.vehicle_id = vi.vehicle_id
GROUP BY v.vehicle_type
ORDER BY total_violations DESC;

#########Violations by City

SELECT v.owner_city,
COUNT(vi.violation_id) AS total_violations
FROM vehicles v
JOIN violations vi
ON v.vehicle_id = vi.vehicle_id
GROUP BY v.owner_city
ORDER BY total_violations DESC;

#######Vehicle Age vs Violations

SELECT 
(2026 - v.registration_year) AS vehicle_age,
COUNT(vi.violation_id) AS total_violations
FROM vehicles v
JOIN violations vi
ON v.vehicle_id = vi.vehicle_id
GROUP BY (2026 - v.registration_year)
ORDER BY vehicle_age;

SELECT 
CASE
WHEN (2026 - v.registration_year) <= 3 THEN 'New Vehicle'
WHEN (2026 - v.registration_year) <= 7 THEN 'Mid Age Vehicle'
ELSE 'Old Vehicle'
END AS vehicle_age_group,
COUNT(vi.violation_id) AS total_violations
FROM vehicles v
JOIN violations vi
ON v.vehicle_id = vi.vehicle_id
GROUP BY vehicle_age_group;


select * from vehicles_CLEAN;



