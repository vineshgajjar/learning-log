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


--Task 4 ex. 2: first attempt
--Wrong: no GROUP BY, so all 125 rows became one group; HAVING compared text (company, line_item) with a number.
--It returned 0 rows by accident (text always counts as bigger than a number in SQLite), not because nothing was missing.
/*
--Expectation : Since all the companies have all the cells with no NULL in line item column nor no NULL in company name, that means that all the line items and all the company name cells are filled. so when we do <5, it shows zero output.
SELECT	company ,
		line_item ,
		COUNT (*) AS years
FROM financials_clean
HAVING	company < 5
	AND line_item < 5
ORDER BY		company ASC,
			line_item ASC;
*/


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

--2 (test version: proves the 0 rows above is real, not a broken query)

--Expected: 25 rows (one per bucket). 125 rows go in, squashed into 25 buckets of 5 rows each.
--Every bucket has COUNT(*) = 5, so all 25 are kept.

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


/* ============================================
   Task 4 · Part B: NULLs
   ============================================ */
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
--so we should have one row: JPM net income, which has 3 rows (2023, 2024, 2025) but only 2 filled values.
--The 2024 row exists; its value is NULL.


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


/* ============================================
   Task 4 · Part C: CASE WHEN
   ============================================ */

--Excercise 1:
--Expectation: 5 Rows of each year of INTC. there should be 4 rows for profit, and 1 row for loss.

SELECT	fiscal_year ,
		ROUND(value/1e9,1) AS net_income_bn,
		CASE
			WHEN		value IS NULL THEN 'Missing'
			WHEN	 	value>0 THEN		'Profit'
			WHEN	 	value<0 THEN 'Loss'
			ELSE		'Break-even'
		END AS result
FROM		financials_clean
WHERE	company = 'INTC'
	AND	line_item = 'net_income'
ORDER BY		fiscal_year ASC;



--Exercise 2 :
--Expectation: The only company that had a loss was INTC, so it will have 1 in the loss years,
--all other companies will have 5 profit years, and all 5 companies will have total years as 5

SELECT	company ,
		COUNT(CASE WHEN value<0 THEN 1 END) AS loss_years,
		COUNT(CASE WHEN value>0 THEN 1 END) AS profit_years,
		COUNT(*) AS total_years
FROM		financials_clean
WHERE line_item ='net_income'
GROUP BY company
ORDER BY 	loss_years DESC,
			company	ASC ;


/* ============================================
   Task 4 · Timed practice (2026-12-07) · 30 min · closed book
   Score: 64/100 (34 min). Corrections added 2026-12-08.
   Weak spots: HAVING without an aggregate (Q2, Q5); GROUP BY column (Q5);
   COUNT vs SUM with ELSE 0 (Q4, Q6).
   ============================================ */


--Q1 (13/15): total cash_from_operations FY2021–25 above 100 bn, highest first
--Original (wrong: ORDER BY used the rounded alias; rule 30, rounding can create false ties)
/*
SELECT	company ,
		ROUND(sum(value)/1e9,1) AS total_cfo_bn
FROM		financials_clean
WHERE line_item = 'cash_from_operations'
GROUP BY company
HAVING sum(value) >100e9
ORDER BY total_cfo_bn DESC ;
*/

--Correct query (2026-12-08)
SELECT	company,
		ROUND(SUM(value)/1e9, 1) AS total_cfo_bn
FROM financials_clean
WHERE line_item = 'cash_from_operations'
GROUP BY company
HAVING SUM(value) > 100e9
ORDER BY SUM(value) DESC;          -- sort on the raw total, not the rounded alias


--Q2 (12/20): lowest revenue FY2021–22, keep below 30 bn, lowest first
--Original (wrong: HAVING value < 30e9 has no aggregate; worked only because of SQLite's MIN quirk.
--PostgreSQL / SQL Server would reject it. Also sorted by the rounded alias.)
/*
SELECT	company ,
		ROUND(MIN(value)/1e9,1) AS min_revenue_bn
FROM financials_clean
WHERE fiscal_year < 2023
	AND line_item ='revenue'
GROUP BY company
HAVING value < 30e9
ORDER BY		min_revenue_bn ASC ;
*/

--Correct query (2026-12-08)
SELECT	company,
		ROUND(MIN(value)/1e9, 1) AS min_revenue_bn
FROM financials_clean
WHERE line_item = 'revenue'
  AND fiscal_year IN (2021, 2022)
GROUP BY company
HAVING MIN(value) < 30e9           -- the condition is about the group's lowest year
ORDER BY MIN(value) ASC;


--Q3 (20/20): predict COUNT(*), COUNT(value), AVG, AVG(COALESCE) on table t (A: 10, NULL, 20; B: NULL, NULL, 30)
--Expectation (my answer, correct):
/*column names will be company,
 *n_rows showing total rows n_values showing the number of rows that have value (it will ignore NULL cells)
 *avg_raw will be showing the avg / math for the rows that have the values, and will ignore the NULL cells
 * 5th column avg_coalesce column will show the avg / math where if the cell has NULL, it will be converted to 0.
 * 5th column will show lower math than the 4th column avg_raw
 * the data will be taken from the table called t
 * each company will only have one row, since group by is company
 * order by company means that it will default the sort by ascending order of the company names,
 * not the order of values
 *
 * company | n_rows | n_values | avg_raw     | avg_coalesce
 * A       | 3      | 2        | 15 (30 / 2) | 10 (30 / 3)
 * B       | 3      | 1        | 30 (30 / 1) | 10 (30 / 3)
 */


--Q4 (8/20): find the bugs. Goal: each company AND line item with at least one NULL value, plus how many NULLs.
--Query given in the question:
/*
SELECT company, line_item, COUNT(*) AS years
FROM financials_clean
WHERE value = NULL
HAVING COUNT(*) < 5
GROUP BY company, line_item;
*/
--Bugs, classified:
--  1. WHERE value = NULL          -> SILENT: 0 rows, because a comparison with NULL is never true. Use IS NULL.
--  2. HAVING before GROUP BY      -> ERROR: syntax error, clauses must be written in order.
--  3. HAVING COUNT(*) < 5         -> SILENT: wrong test. After WHERE value IS NULL each bucket holds only NULL rows,
--                                    so < 5 would drop a combination where all 5 values are NULL.
--  4. Column named "years"        -> misleading: it counts NULLs, not years.

--My answer (wrong: COUNT(value) is always 0 after WHERE value IS NULL; GROUP BY missing line_item,
--so line_item is a bare column and a company's line items are lumped together; HAVING > 1 drops
--combinations with exactly one NULL. Run on mini it gives 0 rows; the right answer is 1.)
/*
 * Bugs:
 * 1) WHERE should be : WHERE value IS NULL, not value = null.
 * in the current form, sql will try to match the value to unknown.
 * having shouldnt be <5, it should be >1, since we are counting the number of NULLS
 * the order of syntax is wrong, first it is group by an dthen having.

SELECT	company,
		line_item ,
		COUNT(value) AS years
FROM		financials_clean
WHERE	value IS NULL
GROUP BY company
HAVING 	COUNT(*)>1;
 */

--Correct query, version A (filter first, then count; no HAVING needed,
--because WHERE lets only NULL rows through, so every bucket that exists has at least one NULL)
--Expected on financials_clean: 0 rows (it has no NULLs, rule 18)
SELECT	company,
		line_item,
		COUNT(*) AS null_count
FROM financials_clean
WHERE value IS NULL
GROUP BY company, line_item
ORDER BY company, line_item;

--Correct query, version B (keep every row, count the gap)
--Expected on financials_clean: 0 rows
SELECT	company,
		line_item,
		COUNT(*) - COUNT(value) AS null_count
FROM financials_clean
GROUP BY company, line_item
HAVING COUNT(*) - COUNT(value) > 0
ORDER BY company, line_item;

--Proof that version B works (rule 42): same query on mini
--Expected: 1 row, JPM | net_income | 1
SELECT	company,
		line_item,
		COUNT(*) - COUNT(value) AS null_count
FROM mini
GROUP BY company, line_item
HAVING COUNT(*) - COUNT(value) > 0
ORDER BY company, line_item;


--Q5 (8/15): for each fiscal year, count companies with net income above 10 bn and at or below 10 bn, oldest first
--Original (wrong: "for each fiscal year" means GROUP BY fiscal_year, not company; fiscal_year became a bare
--column, so 2021 appeared twice (rule 23). The HAVING line has no aggregate and the question has no group filter,
--so it shouldn't be there. The two COUNT(CASE ...) lines were correct.)
/*
SELECT	fiscal_year ,
		COUNT(CASE WHEN value>10e9 THEN 1 END) AS above_10bn,
		COUNT(CASE WHEN value<=10e9 THEN 1 END) AS at_or_below_10bn
FROM financials_clean
WHERE line_item = 'net_income'
GROUP BY company
HAVING value <= 10e9
ORDER BY fiscal_year ASC;
*/

--Correct query (2026-12-08)
--Expected: 5 rows (2021–2025); each row's two counts add up to 5, one per company.
--Note: 10 bn is CAD for RBC and CNQ, USD for the rest (rule 16).
SELECT	fiscal_year,
		COUNT(CASE WHEN value >  10e9 THEN 1 END) AS above_10bn,
		COUNT(CASE WHEN value <= 10e9 THEN 1 END) AS at_or_below_10bn
FROM financials_clean
WHERE line_item = 'net_income'
GROUP BY fiscal_year
ORDER BY fiscal_year;


--Q6 (3/10): COUNT(CASE WHEN value < 0 THEN 1 ELSE 0 END) AS loss_years gives 5 for every company. Why? Two fixes.
--My answer (wrong explanation; one fix right, second fix missing):
/*they get 5 results because they might not have done group by company
 * I actually dont know the entire picture, what was the colleague looking for and dont know the syntax,
 * so i cant comment on the two different fixes. maybe the colleague should use the else 0 just as :
 * COUNT(CASE WHEN value < 0 THEN 1 END) AS loss_years

COUNT(CASE WHEN value < 0 THEN 1 ELSE 0 END) AS loss_years
 */

--Correct explanation:
--The CASE gives 1 for a loss year and 0 for every other year. COUNT counts everything that isn't NULL,
--and 0 isn't NULL, so all 5 rows are counted whatever their value. GROUP BY isn't the problem.
--Rule 52: COUNT goes with no ELSE; SUM goes with ELSE 0.

--Fix 1: drop the ELSE, so non-losses become NULL and COUNT skips them
--Fix 2: keep ELSE 0 but use SUM: the 1s add up, the 0s add nothing
--Both columns should match (INTC 1, everyone else 0); the third column shows the bug (5 for everyone).
SELECT	company,
		COUNT(CASE WHEN value < 0 THEN 1 END)          AS loss_years_fix1,
		SUM(CASE WHEN value < 0 THEN 1 ELSE 0 END)     AS loss_years_fix2,
		COUNT(CASE WHEN value < 0 THEN 1 ELSE 0 END)   AS loss_years_bug
FROM financials_clean
WHERE line_item = 'net_income'
GROUP BY company
ORDER BY loss_years_fix1 DESC, company;
