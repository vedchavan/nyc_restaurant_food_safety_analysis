DROP TABLE IF EXISTS restaurant_inspections;

CREATE TABLE restaurant_inspections (
    camis                  INT,
    dba                    TEXT,
    boro                   VARCHAR(50),
    building               VARCHAR(50),
    street                 TEXT,
    zipcode                VARCHAR(20),
    phone                  VARCHAR(30),
    cuisine_description    TEXT,
    inspection_date        DATE,
    action                 TEXT,
    violation_code         VARCHAR(20),
    violation_description  TEXT,
    critical_flag          VARCHAR(50),
    score                  INT,
    grade                  VARCHAR(10),
    grade_date             DATE,
    record_date            DATE,
    inspection_type        TEXT,
    latitude               DOUBLE PRECISION,
    longitude              DOUBLE PRECISION,
    community_board        VARCHAR(50),
    council_district       VARCHAR(50),
    census_tract           VARCHAR(50),
    bin                    VARCHAR(50),
    bbl                    VARCHAR(50),
    nta                    VARCHAR(50),
    location_point1        TEXT
);


SELECT * from restaurant_inspections

SET datestyle = 'MDY';

ALTER TABLE restaurant_inspections
DROP column location_point1;

-- DATA CLEANING
SELECT
    COUNT(*) AS total_rows,
    COUNT(*) FILTER (WHERE cuisine_description IS NULL) AS missing_cuisine,
    COUNT(*) FILTER (WHERE grade IS NULL) AS missing_grade,
    COUNT(*) FILTER (WHERE boro = '0' OR boro IS NULL) AS bad_boro,
    COUNT(*) FILTER (WHERE inspection_date = DATE '1900-01-01') AS bad_dates
FROM restaurant_inspections;
--1
UPDATE restaurant_inspections
SET cuisine_description = 'Unknown'
WHERE cuisine_description IS NULL;
--2
UPDATE restaurant_inspections
SET boro = 'Unknown'
WHERE boro = '0' OR boro IS NULL;
--3
UPDATE restaurant_inspections
SET inspection_date = null
WHERE inspection_date = DATE '1900-01-01';
--4
UPDATE restaurant_inspections
SET grade = 'not graded'
WHERE grade IS NULL;



-- create a cuisine_clean
ALTER TABLE restaurant_inspections
ADD COLUMN cuisine_clean TEXT;

update restaurant_inspections
set  cuisine_clean = cuisine_description ;

update restaurant_inspections
set  cuisine_clean = 'Chinese'
WHERE cuisine_clean like 'Chinese%'

update restaurant_inspections
set  cuisine_clean = 'Sandwiches/Soups'
WHERE cuisine_clean like '%Sandwiches%'

update restaurant_inspections
set  cuisine_clean = Case 
 when cuisine_clean = 'Not Listed/Not Applicable' then 'Unknown'
 when cuisine_clean = 'New American' then 'American'
 when cuisine_clean = 'New French' then 'French'
 when cuisine_clean in ('Cajun','Creole') then 'Cajun/Creole'
 WHEN cuisine_clean IN ('Bakery Products/Desserts','Frozen Desserts','Donuts','Nuts/Confectionary') THEN 'Bakery & Desserts'
 WHEN cuisine_clean IN ('Salads', 'Sandwiches/Soups') THEN 'Sandwiches/Soups/Salads'
 WHEN cuisine_clean IN ('Vegan', 'Vegetarian') THEN 'Vegetarian/Vegan'
 WHEN cuisine_clean = 'Other' THEN 'Unknown'
 ELSE cuisine_clean
 END ;

 select distinct cuisine_clean 
 from restaurant_inspections;

 
SELECT * from restaurant_inspections;

SELECT
    MIN(score) AS min_score,
    MAX(score) AS max_score,
    COUNT(*) FILTER (WHERE violation_code IS NULL) AS missing_violation,
    COUNT(*) FILTER (WHERE critical_flag IS NULL) AS missing_critical,
    COUNT(DISTINCT cuisine_clean) AS clean_cuisines
FROM restaurant_inspections;

SELECT dba, boro, cuisine_clean, inspection_date, score, action
FROM restaurant_inspections
WHERE score >= 150
ORDER BY score DESC
LIMIT 10;


--Duplicates

SELECT
    camis, inspection_date, violation_code, inspection_type,
    score, grade, critical_flag,
    COUNT(*) AS dup_count
FROM restaurant_inspections
GROUP BY 1, 2, 3, 4, 5, 6, 7
HAVING COUNT(*) > 1
ORDER BY dup_count DESC
LIMIT 20;

DELETE FROM restaurant_inspections
WHERE ctid NOT IN (
    SELECT MIN(ctid)
    FROM restaurant_inspections
    GROUP BY
        camis, inspection_date, violation_code, inspection_type,
        score, grade, critical_flag
);
------------------------------------------------------------------------------------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------------------------------------------------------------------


--Q1: Which violations are most common, and where do they occur most frequently?

Select Count(*) as Total_count, violation_code , boro 
from restaurant_inspections 
WHERE violation_code IS NOT NULL AND boro <> 'Unknown'
GROUP by violation_code , boro
ORDER by Total_count desc
limit 10;

--Q2: Which cuisines and neighborhoods have the lowest food safety performance?

SELECT  cuisine_description , Round(avg(score),2) as avg_score
from restaurant_inspections
WHERE score IS NOT NULL AND  cuisine_description <>  'Unknown'
group by cuisine_description
ORDER by avg_score desc
LIMIT 5;


--Q3: How do restaurant grades and violations vary across boroughs and over time?

SELECT  Date_part('year',inspection_date) as year , round(avg(score),2) as avg_score , boro ,
coUNT(*) FILTER (WHERE violation_code IS NOT NULL) AS total_violations , 
COUNT(*) FILTER (WHERE grade = 'A') AS grade_a,
COUNT(*) FILTER (WHERE grade = 'B') AS grade_b,
COUNT(*) FILTER (WHERE grade = 'C') AS grade_c
from restaurant_inspections
WHERE inspection_date IS NOT NULL
  AND score IS NOT NULL
  AND boro <> 'Unknown'
GROUP by year  , boro
ORDER BY year, boro;


