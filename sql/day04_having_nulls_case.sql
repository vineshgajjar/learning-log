/* ============================================
   Task 4 · Part A: HAVING (2026-12-01)
   ============================================ */

--Task 4.1
-- Expected: The max rows are 5. and when we use having, it will filter for less or 5 rows if all companies have total rev of more than 200 bn.

SELECT	company,
		ROUND(SUM(value)/1e9,1) AS total_revenue_bn
FROM financials_clean 
WHERE line_item = 'revenue'
GROUP BY company 
HAVING SUM(value) > 200e9 -- dollars vs dollars  alternative is : HAVING SUM(value) / 1e9 > 200 
ORDER BY SUM(value) DESC;  

/*4.1b
--Expectation: The syntax will show an error because aggregate cant be in where. 

SELECT 	company,
		ROUND(SUM(value)/1e9,1) as total_revenue_bn
FROM financials_clean 
WHERE 	line_item ='revenue'
	AND SUM(value)> 200e9
GROUP BY company 
ORDER BY SUM(value) DESC; 
*/


--Task 4 ex. 2

--Expectation : Since all the companies have all the cells with no NULL in line item column nor no NULL in company name, that means that all the line items and all the company name cells are filled. so when we do <5, it shows zero output. 
SELECT	company ,
		line_item ,
		COUNT (*) AS years
FROM financials_clean 
HAVING	company < 5
	AND line_item < 5
ORDER BY		company ASC, 
			line_item ASC;


--Task4, Part A, Ex 2.

--1

-- Expected: 0 rows. 125 rows = 5 companies × 5 line items × 5 years,
-- so GROUP BY makes 25 buckets with 5 rows each. None is < 5.

SELECT	company,
		line_item ,
		COUNT(*) AS years
FROM financials_clean 
GROUP BY		company,
			line_item 
HAVING	COUNT(*) < 5
ORDER BY		company ASC,
			line_item ASC;

--2

--Expected: 125 rows = 5 companies x 5 line items x 5 years
--Group by will make 25 buckets : 5 companies x 5 line items.5 rows for each. all are equal to 5

SELECT	company,
		line_item ,
		COUNT(*) AS years
FROM financials_clean 
GROUP BY		company,
			line_item 
HAVING	COUNT(*) = 5
ORDER BY		company ASC,
			line_item ASC;

--Task4, Part A, Ex 3 (Where and Having together)
--1
--Expected: Same or fewer than INTC, NVDA, CNQ. 
--Removing years can only raise MIN, never lower it.


SELECT	company ,
		ROUND(MIN(value)/1e9,1) AS worst_ni_bn
FROM financials_clean 
WHERE line_item = 'net_income'
	AND fiscal_year >=2023
GROUP BY company 
HAVING MIN(value) < 10e9
ORDER BY MIN(value) ASC ;


--Task 4, Part B: NULLs
DROP TABLE IF EXISTS mini;   -- makes the setup safe to re-run

CREATE TABLE mini (
    company     TEXT,
    line_item   TEXT,
    fiscal_year INTEGER,
    value       REAL
);

INSERT INTO mini VALUES
('JPM', 'revenue',    2023, 150),
('JPM', 'revenue',    2024, 160),
('JPM', 'revenue',    2025, 170),
('JPM', 'net_income', 2023, 50),
('JPM', 'net_income', 2024, NULL),
('JPM', 'net_income', 2025, 58),
('RBC', 'revenue',    2023, 55),
('RBC', 'revenue',    2025, 62),
('RBC', 'net_income', 2023, 15),
('RBC', 'net_income', 2024, 16),
('RBC', 'net_income', 2025, 20);

SELECT COUNT(*) FROM mini;   -- check: should be 11


--Part B, exercise 1: IS NOT NULL

--Expected: There will be 5 rows. JPM has total 6 rows. Of those 6, one row has NULL 
--Therefore when we use IS NOT NULL, it will remove the row showing 5 rows only. 

SELECT 	fiscal_year ,
		line_item ,
		value
FROM mini 
WHERE value IS NOT NULL 
	AND company = 'JPM'
ORDER BY 	fiscal_year ASC,
			line_item ASC;

--Part B, exercise 2: 

--Expected: So since there are 2 companies JPM and RBC. and each have 2 line items revenue and net income. 
--and JPM has one missing value in net income.
--so we should have one row, JPM, net income, where instead of 3 years we have only 2 year data.


SELECT	company,
		line_item ,
		COUNT(value) AS filled_values ,
		COUNT(*) - COUNT(value) AS missing_value,
		COUNT(*) AS total_rows_count
FROM mini 
GROUP BY		company,
			line_item
HAVING	COUNT(*) - COUNT(value)>=1					
ORDER BY 	company,
			line_item ;

--Part B, exercise 3: Check to identify the gap
--Expected: Two rows shoult be shown in the result. One for JPM net income, and another for RBC Revenue

SELECT	company,
		line_item ,
		COUNT(value) AS filled_values ,
		COUNT(*) - COUNT(value) AS missing_value,
		COUNT(*) AS total_rows_count
FROM mini 
GROUP BY		company,
			line_item
HAVING	COUNT(*) - COUNT(value)>=1	
	OR 	COUNT(*) <3
ORDER BY 	company,
			line_item ;

--COALESCE

--Q1
--Expectation: Table will show 3 columns : company, avg_raw, avg_coalesce.
--avg coalesce will be lower value, since it considers a NULL value as 0. 
--And so numerator will be the same, but denominator will increase by 1
--avg raw will be 54, avg coalesce will be 36.
--in report, its better to use avg raw, since assuming 0 net income is wrong. 
--But, the researcher should try to find the real number, and add in the database.


SELECT	company ,
		AVG(value) AS avg_raw,
		AVG(COALESCE(value,0)) AS avg_coalesce
FROM mini 
WHERE	line_item = 'net_income'
	AND company = 'JPM'
GROUP BY company;



