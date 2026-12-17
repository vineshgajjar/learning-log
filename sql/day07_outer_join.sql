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


-- EXTRA PRACTICE: p_ tables (made-up data)
DROP TABLE IF EXISTS p_holdings;
DROP TABLE IF EXISTS p_prices;
DROP TABLE IF EXISTS p_funds;

CREATE TABLE p_funds (fund TEXT PRIMARY KEY, name TEXT, type TEXT);
CREATE TABLE p_holdings (fund TEXT, ticker TEXT, shares INTEGER, PRIMARY KEY (fund, ticker));
CREATE TABLE p_prices (ticker TEXT PRIMARY KEY, price REAL);

INSERT INTO p_funds VALUES
    ('CEQ', 'Canadian Equity Fund', 'Equity'),
    ('UEQ', 'US Equity Fund',       'Equity'),
    ('TEC', 'Technology Fund',      'Equity'),
    ('GRN', 'Green Energy Fund',    'Equity'),
    ('BND', 'Global Bond Fund',     'Bond');

INSERT INTO p_holdings VALUES
    ('CEQ', 'RBC',  500),
    ('CEQ', 'CNQ',  300),
    ('CEQ', 'SHOP',  80),
    ('UEQ', 'JPM',  200),
    ('UEQ', 'NVDA',  50),
    ('UEQ', 'AMZN',  60),
    ('TEC', 'NVDA', 100),
    ('TEC', 'INTC',  90),
    ('BND', 'XBB',  400),
    ('BND', 'ZAG',  250);

INSERT INTO p_prices VALUES
    ('RBC',  180),
    ('CNQ',   45),
    ('JPM',  240),
    ('NVDA', 130),
    ('INTC',  30),
    ('XBB',   28),
    ('TD',    80);


---Practice Extra Question 1:

/*
 * 1: Three line plan : 
 * a) From : p_funds
 * b) Where : f.type='Equity'
 * c) Filter detail : 
 * i) Type Equity will be in WHERE Because we dont want to keep the bond funds. 
 * ii) the ones with holdings less than 100, should be shown as 0. hence, we use this filter in ON.
 * 
 * 2: Answer by eye. 4 out of 5 funds are equity funds. so BND will vanish. 
 * count will help count the holdings more than 100 shares. and since we want the ones under 100 as 0, we use filter ON to keep those too. 
 * 3 columns : fund , name, and large holdings. 
 * 4 rows : CEQ (2), GRN(0), TEC(0), UEQ(1)
 */
--Query : 

SELECT	f.fund,
		f.name,
		COUNT(h.shares) AS large_holdings
FROM p_funds AS f
LEFT JOIN p_holdings AS h 
	ON f.fund=h.fund
	AND h.shares>100
WHERE f.type='Equity'
GROUP BY f.fund
ORDER BY f.fund;
	
	
--Extra Quesiton 2: Date Dec 17, 2026. Start time : 12:15 End Time : 12:25 

/*
 * Two companies dont have share price : AMZN and SHOP
 * filter : Equity only, so we use it in where. we dont want to see the ones with no equity. 
 * p.price IS NULL filter will be in the second ON. 
 */

SELECT	f.name,
		h.ticker,
		h.shares
FROM		p_holdings AS h	
INNER JOIN p_funds AS f
	ON f.fund =h.fund
LEFT JOIN	p_prices AS p
	ON	h.ticker=p.ticker 
WHERE f.type='Equity'
	AND p.ticker IS null
ORDER BY	 h.shares DESC;


--Extra Quesiton 3: Start time : 12:43 End time : 12:48

/*
 * 5 columns
 * 5 rows, one row for each fund, there is no filter so we direcly group the funds and then count the things needed to fill the rows. 
 * BND,2,2,1,650
 * CEQ,3,3,2,880
 * GRN,1,0,0,NULL
 * TEC,2,2,2,190
 * UEQ,3,3,2,310 
 */

SELECT f.fund,
       COUNT(*)        AS n1,
       COUNT(h.ticker) AS n2,
       COUNT(p.price)  AS n3,
       SUM(h.shares)   AS total
FROM p_funds AS f
LEFT JOIN p_holdings AS h
    ON h.fund = f.fund
LEFT JOIN p_prices AS p
    ON p.ticker = h.ticker
GROUP BY f.fund
ORDER BY f.fund ASC;


-- RETEST: OUTER JOINS  2026-12-17     Start: 16:42       End:17:10

-- Q1 (25) Write. Tables: financials_clean, companies, tieout
-- Question: which FY2024 and FY2025 values of Canadian companies have no
--           row in tieout?
-- Columns:  name, fiscal_year, line_item, value
-- Keep:     only companies with country 'Canada'; only fiscal years 2024
--           and 2025; only values with no tieout row. A value that has a
--           tieout row should not appear.
-- Sort:     name A to Z, then fiscal_year newest first, then line_item A to Z
-- Expect:   18 rows


SELECT 	c.name ,
		f.fiscal_year ,
		f.line_item ,
		f.value 
FROM		financials_clean AS f
LEFT JOIN companies AS c
	ON f.company =c.company 
LEFT JOIN	tieout AS t
	ON	f.company =t.company 
	AND f.fiscal_year =t.fiscal_year 
	AND f.line_item =t.line_item 
WHERE c.country ='Canada'
	AND f.fiscal_year IN (2024,2025)
	AND t.company IS null
ORDER BY c.name ASC , f.fiscal_year DESC, f.line_item ASC;


-- Q2 (25) Write. Tables: p_prices, p_holdings
-- Question: for every stock priced above 40, how many funds hold 100 or
--           more shares of it?
-- Columns:  ticker, price, n_funds
-- Keep:     only stocks with a price above 40. Show every one of those
--           stocks, with 0 if no fund holds 100 or more shares of it.
-- Sort:     n_funds highest first, then ticker A to Z
-- Expect:   5 rows


SELECT	p.ticker , p.price ,count(h.shares) AS n_Funds
FROM	 	p_prices AS p
LEFT JOIN	 p_holdings AS h
	ON p.ticker =h.ticker 
	AND h.shares >100
WHERE p.price >40
GROUP BY h.ticker 
ORDER BY count(h.shares) DESC, h.ticker ASC;


--In Q2 Not sure why TD goes away, it should be there, with price as 80, and n_funds as 0. i didnt use case when then else end, since count (h.shares) should do the same thing. and if i add that >100 filter in where, then i get 3 rows. not sure why. you said i should expect 5 rows. 

-- Q3 (20) Predict every row and cell, in order. Don't run it.
-- clients: client | region      trades: client | amount
--          KIM    | West                KIM    | 100
--          LEE    | West                KIM    | 50
--          MAY    | East                LEE    | NULL
--          ROY    | West                MAY    | 70
--
-- SELECT c.client, COUNT(*) AS n1, COUNT(t.client) AS n2,
--        COUNT(t.amount) AS n3, AVG(t.amount) AS avg_amount
-- FROM clients AS c
-- LEFT JOIN trades AS t ON t.client = c.client
-- WHERE c.region = 'West'
-- GROUP BY c.client
-- ORDER BY c.client DESC;

/*
 * 5 columns, 3 rows. 
 * roy, 1,0,0,null
 * lee, 1,1,0,null
 * kim, 2,2,2,75
 */

-- Q4 (15) Find the 2 bugs. The query runs without an error.
-- Goal: list every FY2025 value in financials_clean that has no row in
--       tieout, showing its company code, line_item and value.
--
-- SELECT t.company, f.line_item, f.value
-- FROM financials_clean AS f
-- LEFT JOIN tieout AS t
--     ON  f.company     = t.company
--     AND f.fiscal_year = t.fiscal_year
-- WHERE f.fiscal_year = 2025
--   AND t.company IS NULL
-- ORDER BY f.company ASC, f.line_item ASC;
--
-- Give: (a) each bug and why it's wrong
--       (b) the corrected query
--       (c) the row count before and after the fix (you may run both)

/*
 * Bugs : 
 * 1a) tieout and financials clean should have one more on. which is ON f.line_item=t.line_item. if not, then sql will duplicate the rows. since it sees tries to match every row of the one table to another table's line item. Hence, it could even enter wrong fields in NULL Fields. therefore , need to match all the 3 common columns of both tables. 
 * 1b) correct synatx below.
 * 1c) before, 0 rows, since the reference is also wrong in select.
 * 
 * 2a) select shoulud have f.company, not t.company. this error shows NULL values to the 20 rows that dont have the values, since remembver tieout only has 5 values out of 25. so 20 show null. once fixed using f.company, it would show the full list. 
 * 2b) correct syntax below.
 * 2c) explained in 2a. before fix, it will show the column company, but will null values, after the fix, it will have proper names instead of null. 
 */

SELECT f.company, f.line_item, f.value
FROM financials_clean AS f
LEFT JOIN tieout AS t
    ON  f.company     = t.company
     AND f.fiscal_year = t.fiscal_year
     AND f.line_item =t.line_item 
 WHERE f.fiscal_year = 2025
   AND t.company IS NULL
 ORDER BY f.company ASC, f.line_item ASC;


-- Q5 (15) Explain. Don't run it. Tables: p_funds, p_holdings
-- Query A:
-- SELECT f.fund, h.ticker, h.shares
-- FROM p_funds AS f
-- LEFT JOIN p_holdings AS h
--     ON  h.fund = f.fund
--     AND h.shares >= 300;
--
-- Query B: the same, but h.shares >= 300 is in WHERE instead of ON.
--
-- Give: (a) the number of rows A returns
--       (b) the number of rows B returns
--       (c) what happens to fund GRN in A and in B, and why (2-3 sentences)	


/*
 * a) This should show 6 rows. with bnd xbb, ceq cnq , ceq rbc showing number of shares. UEQ, TEX, GRN should show null null.  
 * b) if the filter is located in where, then the rows with NULL will vanish, so it should have only 3 rows. 
 * c) GRN would show in A because since the filter is located in ON, the unmatching rows still show, wiht just NULL in their cells., but vanish in B because where runs on the entire final result, so it says that only show the ones with >=300 holdings. nothing else. A is useful, if we want to check what all are null, or if we want to count null then we can add one more thing in seletc with count. with B, it just ignores the values that dont conform to the filter. 
 */

-- MARKING: 86/100 (2026-12-17, 28 min). Passed.
-- Q1 25/25.

-- Q2 15/25. mine: h.shares > 100; GROUP BY h.ticker; ORDER BY ..., h.ticker
SELECT p.ticker, p.price, COUNT(h.shares) AS n_funds
FROM p_prices AS p
LEFT JOIN p_holdings AS h
    ON  p.ticker = h.ticker
    AND h.shares >= 100
WHERE p.price > 40
GROUP BY p.ticker, p.price
ORDER BY COUNT(h.shares) DESC, p.ticker ASC;
-- why: h.ticker is NULL for unmatched stocks, so NVDA and TD became one group.

-- Q3 20/20.

-- Q4 12/15. mine: 0 rows "since the reference is also wrong in select"
-- why: without line_item in ON, all 25 values match their company's one tieout
--      row. None is NULL, so IS NULL finds 0. SELECT never changes the row count.

-- Q5 14/15.
-- why: in B, GRN's shares is NULL, and NULL >= 300 isn't true, so WHERE drops it.

