use traffic_db;

create table violations_raw (
violation_id INT,
vehicle_id INT,
violation_type VARCHAR(100),
VIOLAATION_DATE VARCHAR(50),
FINE_AMOUNT VARCHAR(50),
PAYMENT_STATUS VARCHAR(50)
);

SELECT*FROM violations_raw;

CREATE TABLE Violations as select * from violations_raw;
SELECT * FROM violations;
drop table violations;

# DUPLICATE 
SELECT violation_id, COUNT(*) 
FROM violations
GROUP BY violation_id
HAVING COUNT(*) > 1;


CREATE TABLE VIOLATION_CLEAN AS select distinct * from violations;
SELECT * FROM VIOLATION_CLEAN;

#blank 

SET SQL_SAFE_UPDATES = 0;
UPDATE VIOLATION_CLEAN
SET violation_type = 'OTHER'  
WHERE violation_type IS NULL OR violation_type = 'UNKNOWN';
SET SQL_SAFE_UPDATES = 1;

sELECT * FROM VIOLATION_CLEAN;

SELECT *
FROM VIOLATION_CLEAN
WHERE TRIM(violation_type) = ''
   OR TRIM(violation_date) = ''
   OR TRIM(payment_status) = ''
   OR TRIM(payment_date) = ''
   OR TRIM(fine_amount) = '';
   
   #blank 
   
   
   SET SQL_SAFE_UPDATES = 0;
   update VIOLATION_CLEAN
   set 
       payment_date = 0
   where TRIM(payment_date) = '';
   
   UPDATE VIOLATION_CLEAN
SET 
   payment_date = NULL
   WHERE payment_date = '0';
   
   select * from VIOLATION_CLEAN;
   
# 
UPDATE violation_CLEAN
SET violation_type = 'Drink&Drive'
WHERE violation_type = 'D&D';
sELECT * FROM VIOLATION_CLEAN;

UPDATE violation_CLEAN
SET PAYMENT_STATUS = 'PAID'
WHERE PAYMENT_STATUS = 'P';

UPDATE violation_CLEAN
SET PAYMENT_STATUS = 'UNPAID'
WHERE PAYMENT_STATUS = 'UnP';
sELECT * FROM VIOLATION_CLEAN;

UPDATE violations_CLEAN
SET fine_amount = CONCAT('Rs'' . ', REPLACE(fine_amount, '?', ''))
WHERE fine_amount LIKE '%?%';
sELECT * FROM VIOLATION_CLEAN;

 SET SQL_SAFE_UPDATES = 0;
UPDATE violation_CLEAN
SET fine_amount = REPLACE(REPLACE(fine_amount,'Rs ',''), ',', '');

ALTER TABLE violation_CLEAN
MODIFY fine_amount INT;
sELECT * FROM VIOLATION_CLEAN;

SELECT DISTINCT violation_date
FROM VIOLATION_CLEAN
LIMIT 10;
   
 #DATE FOR VIOLATION_DATE
 
UPDATE violation_CLEAN
SET violation_date = STR_TO_DATE(violation_date,'%d-%m-%Y')
WHERE violation_date REGEXP '^[0-9]{2}-[0-9]{2}-[0-9]{4}$';
sELECT * FROM VIOLATION_CLEAN;

UPDATE violation_CLEAN
SET violation_date = STR_TO_DATE(violation_date,'%m/%d/%Y')
WHERE violation_date LIKE '%/%';

ALTER TABLE violation_CLEAN
MODIFY VIOLATION_date DATE;

#PAYMENT_DATE

UPDATE VIOLATION_CLEAN
SET PAYMENT_DATE = STR_TO_DATE(PAYMENT_DATE,'%d,%m,%Y')
WHERE PAYMENT_DATE REGEXP '^[0-9]{2}-[0-9]{2}-[0-9]{4}$';
sELECT * FROM VIOLATION_CLEAN;

UPDATE violation_CLEAN
SET PAYMENT_date = STR_TO_DATE(PAYMENT_date,'%m/%d/%Y')
WHERE PAYMENT_date LIKE '%/%';
sELECT * FROM VIOLATION_CLEAN;


ALTER TABLE VIOLATION_CLEAN 
MODIFY PAYMENT_DATE DATE;

UPDATE violations_CLEAN
SET payment_status = 'UNPAID'
WHERE payment_status = 'PAID'
AND payment_date IS NULL;
sELECT * FROM VIOLATION_CLEAN;


SELECT *FROM violation_CLEAN
WHERE payment_status = 'PAID'
AND payment_date IS NULL;

#
SELECT *FROM violation_CLEAN
WHERE payment_date < violation_date;


##Total Violations
SELECT COUNT(*) AS total_violations
FROM violation_CLEAN;

##violations by Type
SELECT violation_type,
COUNT(*) AS total_violations
FROM violation_CLEAN
GROUP BY violation_type
ORDER BY total_violations DESC;

##Violations by Payment Status
SELECT payment_status,
COUNT(*) AS total_cases
FROM VIOLATION_CLEAN
GROUP BY payment_status;

##Monthly Violation Trend
SELECT MONTH(violation_date) AS month,
COUNT(*) AS total_violations
FROM violation_CLEAN
GROUP BY MONTH(violation_date)
ORDER BY month;

##Average Fine Amount
SELECT 
AVG(fine_amount) AS avg_fine_amount
FROM violation_CLEAN;

SELECT COUNT(*) AS total_violations,
SUM(CASE WHEN payment_status = 'PAID' THEN 1 
END
) AS paid_violations,
ROUND(SUM(CASE WHEN payment_status = 'PAID' THEN 1 ELSE 0 
END
) * 100.0 / COUNT(*),2
) AS payment_recovery_rate FROM VIOLATION_CLEAN;
sELECT * FROM VIOLATION_CLEAN;


SELECT 
SUM(fine_amount) AS total_unpaid_fines
FROM violation_CLEAN
WHERE payment_status = 'UNPAID';

####Dataset Join
SELECT 
v.vehicle_id,
v.vehicle_type,
v.fuel_type,
v.owner_city,
v.vehicle_age,
vi.violation_id,
vi.violation_type,
vi.violation_date,
vi.fine_amount,
vi.payment_status
FROM vehicles v
JOIN violations vi
ON v.vehicle_id = vi.vehicle_id;

###### TOTAL VIOLATIONS(KPI)
SELECT COUNT(*) AS total_violations
FROM violation_CLEAN;

##### TOTAL FINE AMOUNT
SELECT SUM(fine_amount) AS total_fine
FROM violation_CLEAN;

##### TOTAL PAID VIOLATION
SELECT COUNT(*) AS paid_cases
FROM violation_CLEAN
WHERE payment_status = 'PAID';

##### TOTAL UNPAID VIOLATIONS
SELECT COUNT(*) AS paid_cases
FROM violation_CLEAN
WHERE payment_status = 'UNPAID';

SELECT * FROM VIOLATION_CLEAN;
















   
   
