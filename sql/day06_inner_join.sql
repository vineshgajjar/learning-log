-- PART A: INNER JOIN

--A1

SELECT	company,
		fiscal_year ,
		line_item ,
		COUNT(*) AS n_rows
FROM		tieout  
GROUP BY		company, fiscal_year ,line_item 
HAVING	COUNT(*)>1
ORDER BY		company ASC;

--Flip check
SELECT	company,
		fiscal_year ,
		line_item ,
		COUNT(*) AS n_rows
FROM		tieout  
GROUP BY		company, fiscal_year ,line_item 
HAVING	COUNT(*)=1
ORDER BY		company ASC;

-- check: expected 0 rows, actual 0 | flip: expected 5, actual 5 | 0 + 5 = 5 → key is unique

  --A2

SELECT 	f.company ,
		c.name ,
		c.currency,
		f.fiscal_year ,
		f.value
FROM financials_clean AS f
INNER JOIN companies AS c
	ON	f.company = c.company 
WHERE	f.line_item ='total_assets'
	AND f.fiscal_year =2025
ORDER BY c.currency ASC, f.value DESC;


--PART B

--B1

SELECT  	t.company , 
		t.line_item ,
		f.value,
		t.report_value ,
		t.report_unit ,
		t.report_value*CASE 
			WHEN t.report_unit='millions' THEN 1e6 
			WHEN t.report_unit='thousands' THEN 1e3 
			WHEN t.report_unit='units' THEN 1 
			ELSE NULL END AS report_full,
		f.value-(t.report_value*CASE 
			WHEN t.report_unit='millions' THEN 1e6 
			WHEN t.report_unit='thousands' THEN 1e3 
			WHEN t.report_unit='units' THEN 1 
			ELSE NULL END) AS difference
FROM		tieout AS t
INNER JOIN financials_clean AS f
	ON t.company = f.company 
	AND t.fiscal_year =f.fiscal_year 
	AND t.line_item =f.line_item 
ORDER BY		t.company ASC;


--Part C: JOIN + GROUP BY

--C1

SELECT	c.sector AS sector,
		COUNT(DISTINCT f.company) AS n_companies,
		COUNT(f.value) AS n_years,
		COUNT(CASE WHEN f.value<0 THEN 1 END) AS loss_years
FROM		financials_clean AS f
INNER JOIN	companies AS c
	ON f.company =c.company 
WHERE f.line_item ='net_income'
GROUP BY		c.sector 
ORDER BY c.sector ASC;

--
--

/* =========================================================
   TASK 6 · TIMED PRACTICE · 30 min · no AI
   Start time: 16:27
   ========================================================= */

/* Q1 (15 pts) · write
   Question: For FY2024, show each company's revenue next to its full name and sector.
   Columns:  company, name, sector, fiscal_year, value
   Keep:     only revenue; only FY2024
   Sort:     sector ascending, then value descending
   Expect:   5 rows
*/

SELECT	f.company AS company ,
		c.name AS name,
		c.sector AS sector,
		f.fiscal_year AS fiscal_year,
		f.value AS value
FROM		financials_clean AS f
INNER JOIN companies AS c
	ON f.company =c.company 
WHERE	f.fiscal_year =2024
	AND f.line_item ='revenue'
ORDER BY c.sector ASC, f.value DESC;


/* Q2 (25 pts) · write
   Question: For each reporting currency, how many companies are there, how many
             total equity values are stored, and what is the average total equity?
   Columns:  currency, n_companies, n_values, avg_equity
   Keep:     all currencies; only total_equity; all years
   Sort:     currency ascending
   Expect:   2 rows
*/

SELECT	c.currency AS currency,
		COUNT(f.company) AS n_companies,
		COUNT(f.value) AS n_values,
		AVG(f.value) AS avg_equity
FROM		financials_clean AS f
INNER JOIN	companies AS c
	ON f.company =c.company 
WHERE f.line_item ='total_equity'
GROUP BY c.currency 
ORDER BY c.currency ASC;


/* Q3 (25 pts) · predict (don't run: type the answer by hand)
   Mini tables:
     comp                      fin
     company | sector          company | fiscal_year | value
     AAA     | Banks           AAA     | 2024        | 10
     BBB     | IT              AAA     | 2025        | 12
     BBB     | Energy          BBB     | 2025        | 7
                               CCC     | 2025        | 5

   SELECT f.company, c.sector, f.fiscal_year, f.value
   FROM fin AS f
   INNER JOIN comp AS c
       ON f.company = c.company
   ORDER BY f.company ASC, c.sector ASC, f.fiscal_year ASC;

   Answer: (a) the row count; (b) every row and cell in ORDER BY order.
*/

/*
 * Answer 3a : 4 and 
 * Answer 3b
 * company	sector	fiscal_year	value
	AAA	Banks	2024	10
	AAA	Banks	2025	12
	BBB	Energy	2025	7
	BBB	IT	2025	7
 */

/* Q4 (20 pts) · find the bugs · this query has 2 bugs
   SELECT company,
          t.line_item,
          f.value,
          t.report_value * CASE
              WHEN t.report_unit = 'million'   THEN 1e6
              WHEN t.report_unit = 'thousands' THEN 1e3
              WHEN t.report_unit = 'units'     THEN 1
              ELSE NULL END AS report_full
   FROM tieout AS t
   INNER JOIN financials_clean AS f
       ON  f.company     = t.company
       AND f.fiscal_year = t.fiscal_year
       AND f.line_item   = t.line_item
   ORDER BY t.company ASC;

   Answer, for each bug: (a) the corrected line; (b) what the bug does:
   an error (name it) or a wrong result (say which column and what it shows).
*/

/*
 * Bugs:
 * Bug 1 : company is bare, so  sql needs to know which table. 
 * a) Select f.company (another option is t.company)
 * b) since it is ambiguous, sql doesnt know which table to refer to. it would throw ambiguious error.
 * 
 * Bug 2 :  WHEN t.report_unit = 'million'   THEN 1e6 : here the data in single quotes is wrong. 
 * a)  WHEN t.report_unit = 'millions'   THEN 1e6
 * b) this wont show any error. it would simply show wrong output. with million instead of millions, the number would be converted to NULL for the view and will show report full as NULL. 
 */


SELECT t.company,
          t.line_item,
          f.value,
          t.report_value * CASE
              WHEN t.report_unit = 'millions'   THEN 1e6
              WHEN t.report_unit = 'thousands' THEN 1e3
              WHEN t.report_unit = 'units'     THEN 1
              ELSE NULL END AS report_full
FROM tieout AS t
   INNER JOIN financials_clean AS f
       ON  f.company     = t.company
       AND f.fiscal_year = t.fiscal_year
       AND f.line_item   = t.line_item
ORDER BY t.company ASC;



/* Q5 (15 pts) · explain
   Someone writes a tie-out join with only
       ON f.company = t.company AND f.fiscal_year = t.fiscal_year
   tieout has 5 rows; each company has 5 line items per year in financials_clean.
   Answer: (a) the row count this join returns on practice.db; - 25 rows instead of 5. 
           (b) one sentence on why. - join since it doesnt have f.line_item=t.line_item in addition to the existing two conditions, sql takes it as separate. so RBC 2021 revenue form f, is different from RBC 2021 revenue from t. so instead of 5 it shows 25. 
*/
--As per q
SELECT f.company 
FROM financials_clean AS f
INNER JOIN tieout AS t
	ON f.company =t.company 
	AND f.fiscal_year =t.fiscal_year 
ORDER BY f.company ASC;

--corrected
SELECT f.company 
FROM financials_clean AS f
INNER JOIN tieout AS t
	ON f.company =t.company 
	AND f.fiscal_year =t.fiscal_year 
	AND f.line_item =t.line_item 
ORDER BY f.company ASC;

/* End time: 16:53 */


/* =========================================================
   MARKING · Task 6 timed practice · 84/100 (passed)
   Q1 15/15 · Q2 15/25 · Q3 25/25 · Q4 20/20 · Q5 9/15
   ========================================================= */

-- Q2 (15/25) · concept error
-- mine: COUNT(f.company) AS n_companies,   → 10 / 15 (rows, not companies)
SELECT  c.currency                 AS currency,
        COUNT(DISTINCT f.company)  AS n_companies,   -- CAD 2, USD 3
        COUNT(f.value)             AS n_values,      -- CAD 10, USD 15
        AVG(f.value)               AS avg_equity
FROM financials_clean AS f
INNER JOIN companies AS c
    ON f.company = c.company
WHERE f.line_item = 'total_equity'
GROUP BY c.currency
ORDER BY c.currency ASC;
-- why: after a join, COUNT(f.company) counts rows (companies × years); "how many companies" needs DISTINCT.

-- Q3 (25/25) · answer typed here (was only in Excel)
-- (a) 4 rows
-- (b) AAA | Banks  | 2024 | 10
--     AAA | Banks  | 2025 | 12
--     BBB | Energy | 2025 | 7
--     BBB | IT     | 2025 | 7
-- why: CCC has no match, so INNER JOIN drops it; BBB matches 2 comp rows, so its 1 fin row appears twice.

-- Q5 (9/15) · reason incomplete
-- mine: (b) "RBC 2021 revenue from f is different from RBC 2021 revenue from t"
-- (b) Without line_item in ON, each tie-out row matches all 5 of its company's line items
--     for that year, so 5 tie-out rows × 5 matches = 25 rows, with no error. 