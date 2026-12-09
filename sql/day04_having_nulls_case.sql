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



/* ============================================
   Task 4 · Retest of weak spots (2026-12-08) · closed book · 20 min
   Score: 61/100 within time (71 if Q4 counted; Q4 finished at 24 min).
   Weak spot 1 (HAVING needs an aggregate): passed.
   Weak spot 2 (GROUP BY column): passed.
   Weak spot 3 (COUNT vs SUM with ELSE 0): not passed. Retest next session.
   ============================================ */

--Q1 (19/25): for each fiscal year, highest net income (bn, 1 dp), keep years above 50 bn, oldest first
--Original (wrong: company is a bare column, not in GROUP BY or an aggregate, and not asked for;
--columns not in the question's order)
/*
SELECT	company ,
		ROUND(MAX(value)/1e9,1) AS max_ni_bn,
		fiscal_year 
FROM financials_clean 
WHERE line_item ='net_income'
GROUP BY		fiscal_year
HAVING MAX(value)>50e9
ORDER BY fiscal_year ASC ;
*/

--Correct query (2026-12-08)
SELECT	fiscal_year,
		ROUND(MAX(value)/1e9, 1) AS max_ni_bn
FROM financials_clean
WHERE line_item = 'net_income'
GROUP BY fiscal_year
HAVING MAX(value) > 50e9
ORDER BY fiscal_year;


--Q2 (19/25): predict COUNT vs SUM, with and without ELSE 0, on t2
--My answer: A 1,1,1,1 · B 2,2,2,2 · C 0,0,0,0
--Wrong cells: A c1, C c1, C c4.
--  c1 = COUNT(... ELSE 0): the 0s are real values, so COUNT counts every row (A = 4, C = 2).
--  c4 = SUM(... THEN 1 END): C has no positives, so SUM of only NULLs = NULL, not 0.
--Correct:
--  company | c1 | c2 | c3 | c4
--  A       | 4  | 1  | 1  | 1
--  B       | 2  | 2  | 2  | 2
--  C       | 2  | 0  | 0  | NULL
--Rule: COUNT goes with no ELSE; SUM goes with ELSE 0.

--Proof: build t2 and run the query
DROP TABLE IF EXISTS t2;
CREATE TABLE t2 (company TEXT, value REAL);
INSERT INTO t2 VALUES
('A', -5), ('A', 0), ('A', 8), ('A', NULL),
('B', 3), ('B', 7),
('C', -2), ('C', NULL);

SELECT	company,
		COUNT(CASE WHEN value > 0 THEN 1 ELSE 0 END) AS c1,
		COUNT(CASE WHEN value > 0 THEN 1 END)        AS c2,
		SUM(CASE WHEN value > 0 THEN 1 ELSE 0 END)   AS c3,
		SUM(CASE WHEN value > 0 THEN 1 END)          AS c4
FROM t2
GROUP BY company
ORDER BY company;


--Q3 (23/30): find the bugs. Goal: each company's average total_equity (bn, 1 dp), keep averages above 100 bn, highest first
--Query given in the question:
/*
SELECT fiscal_year, company, ROUND(AVG(value)/1e9, 1) AS avg_equity_bn
FROM financials_clean
WHERE line_item = 'total_equity'
  AND value > 100e9
GROUP BY fiscal_year
ORDER BY avg_equity_bn DESC;
*/
--Bugs, classified:
--  1. GROUP BY fiscal_year       -> SILENT: the question says "for each company".
--  2. AND value > 100e9 in WHERE -> SILENT: drops individual years before AVG runs, so the average changes.
--                                   The condition is about the average, so it goes in HAVING AVG(value) > 100e9.
--  3. company in SELECT          -> SILENT in SQLite, ERROR in PostgreSQL: bare column with GROUP BY fiscal_year.
--  4. ORDER BY avg_equity_bn     -> SILENT: sorts on the rounded alias, possible false ties (rule 30). I missed this one.

--My fix (wrong: still sorted by the rounded alias)
/*
SELECT 	company, 
		ROUND(AVG(value)/1e9, 1) AS avg_equity_bn
FROM financials_clean
WHERE line_item = 'total_equity'
GROUP BY company 
HAVING AVG(value)>100e9
ORDER BY avg_equity_bn DESC;
*/

--Correct query (2026-12-08)
SELECT	company,
		ROUND(AVG(value)/1e9, 1) AS avg_equity_bn
FROM financials_clean
WHERE line_item = 'total_equity'
GROUP BY company
HAVING AVG(value) > 100e9
ORDER BY AVG(value) DESC;


--Q4 (0/20 within time; 10/20 if counted): why is HAVING value < 0 unreliable for "at least one loss year"? Two correct HAVING lines.
--My answer (written after the 20 minutes): HAVING needs an aggregate; use MIN(value) < 0. Second line not known.
--Correct explanation: HAVING value < 0 runs without an error. value is a bare column, so SQLite tests one
--row per company, not all five. A company with one loss year can pass or fail depending on which row is picked.
--Silent error.

--Line 1: the worst year is a loss (my answer, correct)
SELECT company
FROM financials_clean
WHERE line_item = 'net_income'
GROUP BY company
HAVING MIN(value) < 0;

--Line 2: count the loss years; at least one (weak spot 3)
--(SUM(CASE WHEN value < 0 THEN 1 ELSE 0 END) > 0 also works)
SELECT company
FROM financials_clean
WHERE line_item = 'net_income'
GROUP BY company
HAVING COUNT(CASE WHEN value < 0 THEN 1 END) >= 1;



/* ============================================
   Task 4 · Retest 2: weak spot 3, COUNT vs SUM (2026-12-08) · 12 min
   Score: 50/100 within time (finished at 18 min; 58 if Q3 counted).
   Weak spot 3 still open. Retest 3 next session.
   Concept errors: COUNT of nothing = 0 (not NULL); SUM needs ELSE 0; COUNT(... ELSE 0) is not a fix.
   Slips: two copying errors from working to answer (X e, Y a).
   ============================================ */


--Q1 (30/40): predict a, b, c, d, e, f on t3 (X: 4, NULL, -1; Y: NULL, NULL)
--My answer (worked in Excel):
--  company | a | b    | c | d    | e | f
--  X       | 3 | 2    | 3 | 1    | 3 | 3
--  Y       | 3 | NULL | 2 | NULL | 2 | NULL
--Wrong cells:
--  X e = 1, not 3   (SLIP: my working said 0 + 1 + 0 = 1)
--  Y a = 2, not 3   (SLIP: Y has only 2 rows)
--  Y b = 0, not NULL (CONCEPT: COUNT never returns NULL; COUNT of nothing = 0)
--Correct:
--  company | a | b | c | d    | e | f
--  X       | 3 | 2 | 3 | 1    | 1 | 3
--  Y       | 2 | 0 | 2 | NULL | 2 | NULL

--Proof:
DROP TABLE IF EXISTS t3;
CREATE TABLE t3 (company TEXT, value REAL);
INSERT INTO t3 VALUES ('X', 4), ('X', NULL), ('X', -1), ('Y', NULL), ('Y', NULL);

SELECT	company,
		COUNT(*)                                       AS a,
		COUNT(value)                                   AS b,
		COUNT(CASE WHEN value < 0 THEN 1 ELSE 0 END)   AS c,
		SUM(CASE WHEN value < 0 THEN 1 END)            AS d,
		SUM(CASE WHEN value IS NULL THEN 1 ELSE 0 END) AS e,
		SUM(value)                                     AS f
FROM t3
GROUP BY company
ORDER BY company;


--Q2 (20/30): for each company, count net income years above 10 bn with COUNT and with SUM, plus total years, A→Z
--Original (wrong, CONCEPT: SUM without ELSE 0; worked only because every company has a year above 10 bn.
--A company with none would show NULL instead of 0.)
/*
SELECT	company ,
		COUNT(CASE WHEN value>10e9 THEN 1 END) AS above_10bn_count,
		SUM(CASE WHEN value>10e9 THEN 1 END) AS above_10bn_sum,
		COUNT(*) AS total_years
FROM		financials_clean  
WHERE line_item ='net_income'
GROUP BY company 
ORDER BY company ASC;
*/

--Correct query (2026-12-08)
SELECT	company,
		COUNT(CASE WHEN value > 10e9 THEN 1 END)       AS above_10bn_count,
		SUM(CASE WHEN value > 10e9 THEN 1 ELSE 0 END)  AS above_10bn_sum,
		COUNT(*) AS total_years
FROM financials_clean
WHERE line_item = 'net_income'
GROUP BY company
ORDER BY company;


--Q3 (0/30, written after the 12 minutes): JPM shows loss_years = NULL. Which expression, why, and two fixes?
--My answer (wrong, CONCEPT):
/*
 * 1: COUNT(CASE WHEN value<0 THEN 1 END) AS loss_years
 * in this since all the years net income is > 0, but those will be NULL, and since there is no loss
 * year there will not be a single 0, all the 5 rows for each year will be NULL, and so NULL counting Null is Null. 
 * 
 * 2: 
 * Way 1: COUNT(CASE WHEN value<0 THEN 1 ELSE 0 END) AS loss_years
 * Way 2: SUM(CASE WHEN value<0 then 1 ELSE 0 END) as loss_years
 */
--What was wrong:
--  Part 1: COUNT(CASE ... THEN 1 END) gives 0, not NULL. COUNT never returns NULL.
--  Way 1: COUNT(... ELSE 0) counts every row, so JPM would show 5. That's the trap, not a fix.
--  Way 2: correct.
--Correct answer:
--  1. The NULL came from SUM(CASE WHEN value < 0 THEN 1 END). JPM had no loss years, so every row's
--     CASE gave NULL, and SUM of only NULLs = NULL.
--  2. Fixes:
--     SUM(CASE WHEN value < 0 THEN 1 ELSE 0 END)          give SUM real 0s to add
--     COUNT(CASE WHEN value < 0 THEN 1 END)               COUNT of nothing = 0
--     (COALESCE(SUM(CASE WHEN value < 0 THEN 1 END), 0) also works)


--ONE PATTERN PER JOB (from now on):
--  Count matching rows:  COUNT(CASE WHEN ... THEN 1 END)            never write ELSE inside COUNT
--  Add up amounts:       SUM(CASE WHEN ... THEN value ELSE 0 END)   never SUM without ELSE 0
--  COUNT never returns NULL. SUM, AVG, MIN, MAX of nothing return NULL.

/* ============================================
   Task 4 · Retest 3: weak spot 3, COUNT vs SUM (2026-12-08) · 12 min
   Score: 92/100. PASSED. Weak spot 3 closed.
   Concept error: counted the NULL row in COUNT(value) (Q1, P's a).
   ============================================ */


--Q1 (36/40): predict a, b, c, d, e on t4 (P: 0, 5, NULL; Q: -3, -1)
--My answer (worked in Excel):
--  company | a | b | c | d    | e
--  P       | 3 | 1 | 5 | 5    | 3
--  Q       | 2 | 0 | 0 | NULL | 2
--Wrong cell:
--  P a = 2, not 3 (CONCEPT: COUNT(value) skips the NULL row; only 0 and 5 are counted)
--Working note: in column c, P's NULL row gives 0 (NULL > 0 is not true, so it goes to ELSE 0), not SKIP.
--  Same total, but the step matters.
--Correct:
--  company | a | b | c | d    | e
--  P       | 2 | 1 | 5 | 5    | 3
--  Q       | 2 | 0 | 0 | NULL | 2
--Traps I got right: e = COUNT(... ELSE 0) counts every row; Q d = SUM of nothing is NULL; Q b = COUNT of nothing is 0.

--Proof:
DROP TABLE IF EXISTS t4;
CREATE TABLE t4 (company TEXT, value REAL);
INSERT INTO t4 VALUES ('P', 0), ('P', 5), ('P', NULL), ('Q', -3), ('Q', -1);

SELECT	company,
		COUNT(value)                                    AS a,
		COUNT(CASE WHEN value > 0 THEN 1 END)           AS b,
		SUM(CASE WHEN value > 0 THEN value ELSE 0 END)  AS c,
		SUM(CASE WHEN value > 0 THEN value END)         AS d,
		COUNT(CASE WHEN value > 0 THEN 1 ELSE 0 END)    AS e
FROM t4
GROUP BY company
ORDER BY company;


--Q2 (30/30): for each company, loss years (count) and total amount lost (bn, 1 dp, 0 not NULL),
--most negative first, then company A→Z
--My answer (correct: COUNT pattern for the count, SUM ... ELSE 0 pattern for the amount, sorted on the raw SUM)
SELECT	company ,
		COUNT(CASE WHEN value<0 THEN 1 END ) AS loss_years,
		ROUND(SUM(CASE WHEN value<0 THEN value ELSE 0 END )/1e9,1) AS total_losses_bn
FROM		financials_clean 
WHERE	line_item ='net_income'
GROUP BY		company 
ORDER BY		SUM(CASE WHEN value<0 THEN value ELSE 0 END ) ASC, company ASC;


--Q3 (26/30): COUNT(CASE WHEN value > 50e9 THEN 1 ELSE 0 END) AS big_years. What does it show, why, two fixes.
--My answer (explanation and both fixes correct; missing the number itself: 5 for every company,
--because every row gives 1 or 0 and COUNT counts all five):
/*
 * so with this syntax, the issue is that else results in 0, and count will add up 0 too. 
 * so this will not help in identifying the goal. rather, there shoulud be no else. 
 * in this case, it will show the value > 50bn as 1 and value <= 50bn as 0, and count
 * will count 1 and 0. so if a company has one result as 1, and another as 0, 
 * the result will be 2, which is wrong. 
 * therefore the correct syntax would be : 
 * COUNT(CASE WHEN value > 50e9 THEN 1 END) AS big_years
 * with this, the values below 50e9 will be simply skipped. 
 * another correct version : 
 * SUM(CASE WHEN value > 50e9 THEN 1 ELSE 0 END) AS big_years
 * Here, since it is the sum, the cells with 0, will not increase the total. so one with 
 * 1, and another with 0, will result as 1+0 = 1. 
 */

