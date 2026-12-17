--Part A : Outer Join

--A1
SELECT	f.company,
		f.line_item ,
		f.value,
		t.report_value ,
		t.report_unit 
FROM financials_clean AS f
LEFT JOIN 	tieout AS t
	ON f.company=t.company 
	AND f.line_item =t.line_item 
	AND f.fiscal_year =t.fiscal_year 
WHERE f.fiscal_year =2025
ORDER BY f.company ASC, f.line_item ASC;

--A2
SELECT	f.company,
		COUNT(CASE WHEN t.report_value IS NULL THEN 1 END) AS report_value_not_tied_out,
		COUNT(CASE WHEN t.report_unit IS NULL THEN 1 END) AS report_unit_not_tied_out
FROM financials_clean AS f
LEFT JOIN tieout AS t
	ON	f.company =t.company
	AND f.fiscal_year =t.fiscal_year 
	AND	f.line_item =t.line_item 
GROUP BY f.company
ORDER BY f.company ASC; 


--A2 fix : 

SELECT	f.company,
		COUNT(CASE WHEN t.company IS NULL THEN 1 END) AS not_tied_out
FROM		financials_clean AS f
LEFT JOIN tieout AS t
	ON f.company =t.company 
	AND f.line_item =t.line_item 
	AND f.fiscal_year =t.fiscal_year 
GROUP BY f.company  
ORDER BY f.company ASC;


--A3:

SELECT 	c.company ,
		c.name ,
		f.fiscal_year ,
		f.value 
FROM 	companies AS c
LEFT JOIN financials_clean AS f
	ON f.company = c.company 
	AND f.value < 0
	AND f.line_item ='net_income'
ORDER BY c.company ASC, f.fiscal_year ASC;


--A4

SELECT	c.sector,
		COUNT(f.value) AS total_values,
		count(t.company) AS tied_out
FROM financials_clean  AS f
INNER JOIN companies AS c
	ON f.company =c.company
LEFT JOIN tieout AS t
	ON f.company =t.company 
	AND f.fiscal_year =t.fiscal_year 
	AND	f.line_item =t.line_item 
GROUP BY c.sector
ORDER BY c.sector ASC;	


--Wrong version to test the logic using both tables as inner joins

SELECT	c.sector,
		COUNT(f.value) AS total_values,
		count(t.company) AS tied_out
FROM financials_clean  AS f
INNER JOIN companies AS c
	ON f.company =c.company
INNER JOIN tieout AS t
	ON f.company =t.company 
	AND f.fiscal_year =t.fiscal_year 
	AND	f.line_item =t.line_item 
GROUP BY c.sector
ORDER BY c.sector ASC;


--B2 : Counting Zeroes

SELECT	c.sector ,
		COUNT(*) AS joined_rows,
		COUNT(f.company) AS negative_years
FROM companies AS c
LEFT JOIN	financials_clean AS f
	ON	c.company =f.company 
	AND f.line_item ='cash_from_operations'
	AND f.value<0
GROUP BY c.sector 
ORDER BY c.sector ASC;


-- TIMED PRACTICE: OUTER JOINS        Start: 16:20     End:16:54 (4 mins extra)

-- Q1 (20) Write
-- Question: which FY2025 numbers of IT companies have no row in tieout?
-- Columns:  name, line_item, value
-- Keep:     only sector IT, only FY2025, only numbers with no tieout row
-- Sort:     name A to Z, then line_item A to Z
-- Expect:   8 rows

SELECT	c.company ,
		f.line_item AS line_item,
		COUNT(t.company) AS value
FROM financials_clean AS f
INNER JOIN companies AS c
	ON f.company =c.company 
	AND c.sector ='IT'
LEFT JOIN tieout AS t
	ON	f.company =t.company 
	AND f.line_item =t.line_item 
	AND f.fiscal_year =t.fiscal_year 
	AND f.fiscal_year =2025
ORDER BY c.name ASC, t.line_item ASC;


-- Q2 (25) Write
-- Question: for every company, in how many years was net income above
--           50 billion (in its own currency)?
-- Columns:  company, name, years_above_50bn
-- Keep:     all companies; those with none must show 0
-- Sort:     years_above_50bn highest first, then company A to Z
-- Expect:   5 rows


SELECT 	f.company ,
		c.name ,
		COUNT(f.value) AS years_above_50bn
FROM financials_clean AS f
LEFT JOIN companies AS c
	ON f.company =c.company 
	AND 	f.line_item ='net_income'
	AND f.value>50e9
GROUP BY f.company
ORDER BY COUNT(f.value) DESC, f.company ASC;

--not sure why c.name didnt show the name. it shouldve been there since its a left join. 


-- Q3 (20) Predict every row and cell. Don't run it.
-- comp: company      fin: company | fiscal_year | value
--       AAA               AAA     | 2024        | 10
--       BBB               AAA     | 2025        | NULL
--       CCC               BBB     | 2025        | 30
--
-- SELECT c.company, COUNT(*) AS n1, COUNT(f.company) AS n2,
--        COUNT(f.value) AS n3, SUM(f.value) AS total
-- FROM comp AS c
-- LEFT JOIN fin AS f ON f.company = c.company
-- GROUP BY c.company
-- ORDER BY c.company ASC;

/*
 * column : company, n1, n2, n3, total
 * row 1: AAA,3,2,1 ,10
 * row 2: BBB,3,1,1,30
 * row 3: CCC,3,NULL,NULL,NULL
 */

-- Q4 (20) Find the 2 bugs
-- Goal: for every company, the FY2025 total assets typed from its annual
--       report, if any. All 5 companies must appear, with their codes.
--
-- SELECT t.company, c.name, t.report_value
-- FROM companies AS c
-- LEFT JOIN tieout AS t
--     ON  c.company = t.company
--     AND t.fiscal_year = 2025
-- WHERE t.line_item = 'total_assets'
-- ORDER BY c.company ASC;
--
-- Give: each bug and why it's wrong, the corrected query, and the
--       row count before and after the fix.

/*
 * Bugs:
 * 1) instead of where, we use one more AND to add the condition. t.line_item='total_assets'
 * This will give double list, which is wrong. if not all the commpn columns are linked, sql counts it twice, it'll think its new. 
 * 2) Group by is missing, the question specifies for every company, so we do need a group by. without group by, it will show the companies multiple times. 
 * 
 */

--Wrong :
SELECT t.company, c.name, t.report_value
FROM companies AS c
LEFT JOIN tieout AS t
     ON  c.company = t.company
     AND t.fiscal_year = 2025
 WHERE t.line_item = 'total_assets'
 ORDER BY c.company ASC;

--Correct:

SELECT t.company, c.name, t.report_value
FROM companies AS c
LEFT JOIN tieout AS t
     ON  c.company = t.company
     AND t.fiscal_year = 2025
 	 AND t.line_item = 'total_assets'
GROUP BY c.company 
 ORDER BY c.company ASC;


--here i am not sure whether to do group by with t.group by or c.group by. both give different answers. i think it should be the one whats in the from line which is 
--c.company IN the GROUP BY 


-- Q5 (15) Explain. Don't run it.
-- SELECT f.company, f.line_item, f.value, t.report_value
-- FROM financials_clean AS f
-- LEFT JOIN tieout AS t
--     ON  f.company = t.company
--     AND f.fiscal_year = t.fiscal_year
-- WHERE f.fiscal_year = 2025;
--
-- Give: (a) the number of rows returned
--       (b) how many have NULL in report_value
--       (c) what's wrong with the result, and the mechanism (2-3 sentences)


SELECT f.company, f.line_item, f.value, t.report_value
FROM financials_clean AS f
LEFT JOIN tieout AS t
     ON  f.company = t.company
     AND f.fiscal_year = t.fiscal_year
 WHERE f.fiscal_year = 2025;

/*
 * a) Since its only 2025. 5 companies, 5 line items so 25 rows.
 * b) technically there should be 20 null values. since tie out table has only 5 values, rest should be null. 
 * c) since there is one and missing under on. which is f.line_item=t.line_item, thats why the sql only checks 
 * rbc and 2025, so for other line items, it may just copy paste the numebr existing with rbc in tieout table. resulting in not a single null cell row. as a result of duplicating. 
 */

-- MARKING: 44/100 (2026-12-16, 34 min). Not passed. Retest 2026-12-17.

-- Q1 6/20. mine: COUNT(t.company) AS value; AND f.fiscal_year = 2025 in ON
SELECT c.name, f.line_item, f.value
FROM financials_clean AS f
INNER JOIN companies AS c
    ON f.company = c.company
LEFT JOIN tieout AS t
    ON  f.company     = t.company
    AND f.fiscal_year = t.fiscal_year
    AND f.line_item   = t.line_item
WHERE c.sector = 'IT'
  AND f.fiscal_year = 2025
  AND t.company IS NULL
ORDER BY c.name ASC, f.line_item ASC;
-- why: a filter on the left table in ON removes nothing; IS NULL keeps the gaps.

-- Q2 10/25. mine: FROM financials_clean AS f LEFT JOIN companies AS c
SELECT c.company, c.name, COUNT(f.company) AS years_above_50bn
FROM companies AS c
LEFT JOIN financials_clean AS f
    ON  f.company   = c.company
    AND f.line_item = 'net_income'
    AND f.value > 50e9
GROUP BY c.company, c.name
ORDER BY COUNT(f.company) DESC, c.company ASC;
-- why: with f on the left all 125 rows stay, so every company counts 25.

-- Q3 12/20. mine: n1 = 3 on every row; CCC n2 and n3 = NULL
-- AAA | 2 | 2 | 1 | 10
-- BBB | 1 | 1 | 1 | 30
-- CCC | 1 | 0 | 0 | NULL
-- why: COUNT(*) counts the group's joined rows; COUNT of nothing is 0.

-- Q4 6/20. mine: bug 2 = GROUP BY is missing
SELECT c.company, c.name, t.report_value
FROM companies AS c
LEFT JOIN tieout AS t
    ON  c.company     = t.company
    AND t.fiscal_year = 2025
    AND t.line_item   = 'total_assets'
ORDER BY c.company ASC;
-- bug 1: the WHERE filter on t drops the other 4 companies.
-- bug 2: t.company is NULL where there's no match; use c.company.
-- rows: 1 before, 5 after.

-- Q5 10/15. mine: (b) 20
-- (b) 0. Each company has one FY2025 tieout row, and without line_item in ON
--     it matches all 5 of that company's line items.

--Practice Q1:

SELECT 	c.company,
		c.name,
		COUNT(f.value) AS years_above_100bn
FROM companies AS c
LEFT JOIN financials_clean AS f
	ON f.company =c.company 
	AND f.value>100e9
	AND f.line_item ='revenue'
GROUP BY c.company , c.name 
ORDER BY c.company ASC;
	
--Practice Q2:

/*
 * I want to see the name of the company every name, it cant be null or 0. hence, from will be companies. 
 * inner join will be tie out. and financials clean will be left join. since all the numbers will be there in financials clean, there is no risk of losing a row. 
 * since filter of fiscal year will be on financials clean (right table) it will be ON f.fiscal_year=2025. Since currency will be from the left side table. we use where c.currency='USD'. Since the third filter of showing numebrs with no tieout, maybe we use in where, since it is after the overall result of the join. so where will be Count(t.value) so if its null it shows 0, if has value it counts as 1. simple.. 
 * Yes the quesiton asks for the which numbers of companies. so we need a group by c.company. 
 */


SELECT	c.name,
		f.line_item ,
		f.value
FROM		financials_clean AS f
INNER JOIN companies AS c
	ON f.company =c.company 
LEFT JOIN	tieout AS t
	ON f.company =t.company 
	AND f.line_item =t.line_item 
	AND f.fiscal_year =t.fiscal_year 
WHERE f.fiscal_year =2025
	AND c.currency ='USD'	
	AND t.company IS NULL
ORDER BY c.name ASC, f.line_item ASC;


--Practice Q3:

SELECT 	c.company ,
		c.name,
		count(f.value) AS years_below_10bn
FROM		financials_clean AS f
LEFT JOIN	companies AS c
	ON f.company =c.company 
WHERE c.currency ='USD'
	AND f.line_item='net_income'
	AND f.value<10e9
GROUP BY c.company 
ORDER BY f.company ASC;


SELECT 	c.company ,
		c.name,
		count(f.value) AS years_below_10bn
FROM		companies AS c
LEFT JOIN	 financials_clean AS f
	ON f.company =c.company 
	AND f.line_item='net_income'
	AND f.value<10e9
WHERE c.currency ='USD'	
GROUP BY c.company 
ORDER BY c.company ASC;


--Practice Q4:

SELECT 	c.name,
		f.fiscal_year ,
		f.value		
FROM		financials_clean AS f
INNER JOIN	companies AS c
	ON	f.company =c.company 
LEFT JOIN	tieout AS t
	ON f.company =t.company 
	AND f.fiscal_year =t.fiscal_year 
	AND f.line_item =t.line_item 
WHERE	c.sector ='Banks'
	AND f.line_item ='total_assets'
	AND t.company IS NULL 
ORDER BY c.name ASC, f.fiscal_year ASC;

