-- Start: HH:MM 10:08 AM

--Q1

SELECT	fiscal_year , ROUND(value/1e9,1) AS net_income_bn
FROM		financials_clean 
WHERE line_item ='net_income'
	AND company = 'JPM'
	AND fiscal_year >2021
GROUP BY fiscal_year 
ORDER BY fiscal_year DESC;

--Q2

SELECT company, ROUND(value/1e9,2) AS net_income_bn
FROM financials_clean 
WHERE	line_item ='net_income'
	AND fiscal_year =2025
ORDER BY value ASC
LIMIT 1
OFFSET 1;

--Q3

SELECT	company, 
		ROUND(AVG(value)/1e9,1) AS avg_equity_bn, 
		COUNT(fiscal_year) AS years_used
FROM financials_clean 
WHERE line_item ='total_equity'
GROUP BY company
ORDER BY AVG(value) DESC;


--Q4
SELECT	company, 
		line_item ,
		COUNT(*) AS row_count,
		COUNT(CASE WHEN value IS NOT NULL THEN 1 END) AS value_count
FROM		financials_clean 
GROUP BY company , line_item 
ORDER BY		company  ASC, line_item ASC;


--Q5

SELECT	company ,
		COUNT(CASE WHEN value >10e9 THEN 1 END) AS big_years,
		ROUND(SUM(CASE WHEN value>10e9 THEN value ELSE 0 END )/1e9,1) AS big_years_ni_bn
FROM		financials_clean 
WHERE 	line_item ='net_income'
GROUP BY		company 
ORDER BY		COUNT(CASE WHEN value >10e9 THEN 1 END) DESC, company ASC;


--Q6

--excel


--Q7:

/*
 * Bugs:written in excel. 
 */

--Corrected query:

SELECT company, ROUND(AVG(value) / 1e9, 1) AS avg_rev_bn
FROM financials_clean
WHERE line_item = 'revenue' AND fiscal_year>2022
GROUP BY company
HAVING AVG(value) > 50e9
ORDER BY AVG(value) DESC;



--Q8:
/*
 * Q8. Explain (10). Your Q4 check returns 0 rows. Why doesn't that prove the data is complete? Write the query you'd run to prove the check works, and say how many rows it should return (5 companies × 5 line items × 5 years).
 * i dont understand the quesiton. if the check runs 0 rows, then that means the query is wrong, because in the q4 query we wrote for the total rows of each companyxlineitem bucket. so 5 years means that the raw figure of count(*) should show 5, if there is less than 5 then one or more year is missing (talking about row count)
 * value count shows that the cells have value or is null. if there is null, then the value count cell will be 4 or less too. so we know that the row of say jmp revenue 2023 exists but there is no data. lets find the data. simple. 
 * so in either case i cant understand. if the result shows 0 rows that means the syntax is wrong. Q4 asked for non null values. not the IS NULL values. if used IS NULL and then we get 0 rows, then we need to check more. are oyu talking about that ? thats opposite of the search / syntax we did. 
 * lets discuss..
 */

--END Time : 10:55 AM


-- =====================================================
-- MARKING · 2026-12-09 · 61/100 (pass mark 80, not passed)
-- Time: 10:08–10:55, 47 of 50 min
-- =====================================================

-- Q1 (6/10) · concept error + slip
-- Q: JPM net income FY2022–2025, both included, in bn 1 dp, newest first
-- mine:    GROUP BY fiscal_year          (no aggregate → value is a bare column; PostgreSQL would error)
-- mine:    AND fiscal_year > 2021        (no upper bound; breaks when FY2026 is added)
-- why: no aggregate, no GROUP BY (rule 21). Use BETWEEN for "from X to Y, both included".
SELECT fiscal_year, ROUND(value / 1e9, 1) AS net_income_bn
FROM financials_clean
WHERE line_item = 'net_income'
  AND company = 'JPM'
  AND fiscal_year BETWEEN 2022 AND 2025
ORDER BY fiscal_year DESC;

-- Q2 (10/10) ✓

-- Q3 (10/15) · concept error
-- Q: average total equity per company + number of years used, highest first
-- mine:    COUNT(fiscal_year) AS years_used
-- why: AVG skips NULLs, so the count beside it must skip them too.
--      100, NULL, 120 → AVG = 110 from 2 years; COUNT(fiscal_year) says 3.
--      Count the same column that's inside the AVG.
SELECT company,
       ROUND(AVG(value) / 1e9, 1) AS avg_equity_bn,
       COUNT(value) AS years_used
FROM financials_clean
WHERE line_item = 'total_equity'
GROUP BY company
ORDER BY AVG(value) DESC;

-- Q4 (4/10) · missed requirement
-- Q: return ONLY company/line_item pairs with a missing year or a NULL value
-- mine:    no HAVING → returned all 25 pairs
-- why: the HAVING is the check. Without it, it's a report. Expected 0 rows, got 25: that was the clue.
SELECT company, line_item,
       COUNT(*) AS row_count,
       COUNT(value) AS value_count
FROM financials_clean
GROUP BY company, line_item
HAVING COUNT(*) < 5 OR COUNT(value) < 5
ORDER BY company ASC, line_item ASC;      -- 0 rows

-- Q5 (15/15) ✓

-- Q6 (4/15) · 1 concept error + 3 slips
-- mine (final): only A → 2 | 1 | 40 | 0 | NULL
/*
 Working (pre-HAVING, from Excel), with corrections:
 company | a | b | c    | d    | e
 A       | 2 | 1 | 40   | 20   | NULL → 0   (concept: COUNT never returns NULL)
 B       | 2 | 2 | -10  | -5   | 1    → 2   (slip: 0 <= 0 is true)
 C       | 2 | 0 | NULL | 0    | NULL → 0   (concept: COUNT never returns NULL)

 HAVING COUNT(value) < 2 keeps A (1) and C (0); drops B (2).
 Slip: dropped C in a hurry (b = 0 < 2).
 Slip: A's d copied as 0; Excel formula shifted on paste. Working said 20.

 Correct output:
 company | a | b | c    | d    | e
 A       | 2 | 1 | 40   | 20.0 | 0
 C       | 2 | 0 | NULL | 0.0  | 0
*/
DROP TABLE IF EXISTS t5;
CREATE TABLE t5 (company TEXT, fiscal_year INTEGER, value INTEGER);
INSERT INTO t5 VALUES
  ('A', 2024, 40), ('A', 2025, NULL),
  ('B', 2024, -10), ('B', 2025, 0),
  ('C', 2024, NULL), ('C', 2025, NULL);

SELECT company,
       COUNT(*)                               AS a,
       COUNT(value)                           AS b,
       SUM(value)                             AS c,
       AVG(COALESCE(value, 0))                AS d,
       COUNT(CASE WHEN value <= 0 THEN 1 END) AS e
FROM t5
GROUP BY company
HAVING COUNT(value) < 2
ORDER BY company;

-- Q7 (12/15) · bug 1 partly missed
/*
 My bug table (from Excel):
 1. WHERE fiscal year is 2023 or 2025; question asks for 2023–2025.
    Effect: skips 2024. Fix: fiscal_year IN (2023, 2024, 2025) or > 2022.
 2. HAVING left side divides by 1e9 but right side is 50e9.
    Effect: unit mismatch (80 vs 50,000,000,000), so 0 rows. Fix: AVG(value) > 50e9.
 3. ORDER BY rounded alias. 5.77 bn and 5.78 bn both round to 5.8 → tie, order not reliable.
    Fix: ORDER BY AVG(value) DESC.

 Missed (−3): AND runs before OR, so the WHERE means
   (revenue in 2023) OR (ANY line item in 2025)
 → FY2025 total assets, equity, net income all go into "average revenue".
*/
SELECT company, ROUND(AVG(value) / 1e9, 1) AS avg_rev_bn
FROM financials_clean
WHERE line_item = 'revenue'
  AND fiscal_year BETWEEN 2023 AND 2025
GROUP BY company
HAVING AVG(value) > 50e9
ORDER BY AVG(value) DESC;

-- Q8 (0/10) · not answered
/*
 Q4 returns 0 rows. Why isn't that proof the data is complete?
 1. A broken check also returns 0 rows (typo in a WHERE, > instead of <).
    0 rows is a valid result, not a syntax error. Syntax errors stop with a message.
 2. GROUP BY only builds buckets from rows that exist. A pair with NO rows
    (e.g. a line item never loaded for a company) has no bucket, so it can't appear.
 Proof: flip the condition. Every pair is either complete or has a gap,
 so check + flip must add up to 25. Broken query: 0 + 0 ≠ 25 → exposed.
*/
-- Flip of Q4: should return 25 rows (5 companies × 5 line items)
SELECT company, line_item,
       COUNT(*) AS row_count,
       COUNT(value) AS value_count
FROM financials_clean
GROUP BY company, line_item
HAVING COUNT(*) = 5 AND COUNT(value) = 5
ORDER BY company ASC, line_item ASC;      -- 25 rows

-- Catches a whole missing pair: one level up
SELECT company, COUNT(DISTINCT line_item) AS line_items
FROM financials_clean
GROUP BY company
HAVING COUNT(DISTINCT line_item) < 5;     -- 0 rows (prove it with = 5 → 5 rows)



-- =====================================================
-- RETEST 1 · 2026-12-10
-- Start: 18:47
-- =====================================================

--Q1

SELECT	company,
		ROUND(AVG(value)/1e9,1) AS avg_ni_bn,
		count(DISTINCT line_item ) AS values_used
FROM 	financials_clean 
WHERE fiscal_year IN (2024,2025)
	AND line_item ='net_income'
GROUP BY company 
ORDER BY AVG(value) ASC;


--Q2

--Excel

--Q3a

SELECT	company ,
		COUNT(DISTINCT line_item) AS line_items
FROM		financials_clean 
GROUP BY company 
HAVING 	COUNT(DISTINCT line_item)<5
ORDER BY company ASC;

--Above syntax shows that if ther are any compnaie that have fewer than the stated line items in the question, then it will show. the output is 0 as expected. 

--Q3b
SELECT	company , 
		COUNT(DISTINCT line_item) AS line_items
FROM		financials_clean  
GROUP BY company 
ORDER BY		company ASC;

--THis shows that total line items within each company is 5. So even if the stated number in the question is wrong, we know here that all the companies have 5 line items each. this above query was to check and show how many rows it should return. so 5 rows each line item. And in Q3a all line items were 5, having <5 proved that ther is no company that has a missing line item. 

--Q3c

/*
 * In one sentence: why can't a GROUP BY company, line_item check find a whole missing line item?
 * Answer: if we do this, then if there is a line item missing, say, revenue for RBC, it will not show in the count, since there is no row anyways. the row for rbc x line_item is non existent. simple. so we wont be able to check. 
 */

--Q4

SELECT 	company, 
		line_item, 
		ROUND(value / 1e9, 1) AS value_bn
FROM financials_clean
WHERE company = 'JPM' 
	AND line_item = 'revenue' OR line_item = 'net_income' AND fiscal_year = 2025
GROUP BY line_item
ORDER BY line_item ASC;

/*
 * Bugs: 
 * 1) ANd OR sequencing problem. because it is rev or ni and fiscal year, it will take, ni and fiscal year, or rev. so rev can be any year mostlikely the first year. so the number will be wrong. although the result looks correct. 
 * 2) Group BY is not needed. even if we make a group the thing is, it will be a group of line items. so rev group which has all the 5 companies. and that just adds more things we dont need a group for this. 
 */

SELECT	company ,
		line_item ,
		ROUND(value/1e9,1) AS value_bn
FROM		financials_clean 
WHERE	fiscal_year =2025
	AND company ='JPM'
	AND line_item IN ('revenue','net_income') 
ORDER BY line_item ASC;

--END TIME : 19:20



-- =====================================================
-- MARKING · RETEST 1 · 66/100 (pass mark 80, not passed)
-- =====================================================

-- R1 (12/20) · concept error
-- mine:    COUNT(DISTINCT line_item) AS values_used   (always 1: WHERE keeps only net_income)
-- why: "values that went into AVG(value)" = COUNT(value). Count the same column that's inside the AVG.
SELECT company,
       ROUND(AVG(value) / 1e9, 1) AS avg_ni_bn,
       COUNT(value) AS values_used
FROM financials_clean
WHERE line_item = 'net_income'
  AND fiscal_year IN (2024, 2025)
GROUP BY company
ORDER BY AVG(value) ASC;

-- R2 (15/30) · 1 concept error + 1 slip
/*
 mine: only S | revenue | 2 | 1 | 60 | -
 correct:
 company | line_item  | n_rows | n_vals | avg_v | big
 R       | net_income | 2      | 0      | NULL  | 0
 S       | revenue    | 2      | 1      | 60.0  | 0
  - R net_income dropped (slip, in a hurry; working had it right): n_vals 0 < n_rows 2 is TRUE → kept. An all-NULL group still exists.
 - big "-": COUNT never returns NULL or blank → 0.
 Right: R revenue dropped (2 < 2 false); S net_income absent (no rows, no bucket).
*/

-- R3 (20/25) · (b) partial
-- mine (b): no HAVING; listed all counts
-- why: the proof flips the condition, so it also tests the HAVING. Check 0 + flip 5 = 5 companies.
SELECT company, COUNT(DISTINCT line_item) AS line_items
FROM financials_clean
GROUP BY company
HAVING COUNT(DISTINCT line_item) = 5
ORDER BY company ASC;                     -- 5 rows

-- R4 (19/25) · bug effects partly missed
/*
 Bug 1: WHERE = (JPM AND revenue, any year) OR (net_income AND 2025, ANY company)
        → 5 JPM revenue rows + 5 companies' FY2025 net income = 10 rows.
 Bug 2: GROUP BY with no aggregate squashes 10 rows into 2; company and value come
        from an arbitrary row in each group. That's why the wrong result looked right.
 Corrected query above: full marks.
*/



-- =====================================================
-- RETEST 2 · 2026-12-12
-- Start: 15:55
-- =====================================================


--Q1: 
DROP TABLE IF EXISTS t8;
CREATE TABLE t8 (company TEXT, fiscal_year INTEGER, value INTEGER);
INSERT INTO t8 VALUES
  ('K', 2023, 100), ('K', 2024, NULL), ('K', 2025, 140),
  ('L', 2023, 50),  ('L', 2024, 70),   ('L', 2025, 90),
  ('M', 2023, NULL), ('M', 2024, NULL), ('M', 2025, NULL);

SELECT * FROM t8;

SELECT	company,
		AVG(value) AS avg_value,
		count(value) AS values_used,
		count(*) AS total_rows
FROM		t8
GROUP BY company 
HAVING count(*) - count(value) >=1
ORDER BY company ASC;


--Q2:

--In excel

--Q3a:
SELECT	company,
		fiscal_year,
		count(value) AS values_found
FROM		financials_clean 
GROUP BY		company , fiscal_year 
HAVING COUNT(value)<5
ORDER BY  company ASC, fiscal_year ASC;

--Q3b:
SELECT	company,
		fiscal_year,
		count(value) AS values_found
FROM		financials_clean 
GROUP BY		company , fiscal_year 
HAVING COUNT(value)=5
ORDER BY  company ASC, fiscal_year ASC;

--Q4:
SELECT company, fiscal_year, COUNT(value) AS values_found, COUNT(fiscal_year)
FROM financials_clean
GROUP BY company, fiscal_year
HAVING COUNT(value) = 5;

/*
 * Is that proven by this result alone? Answer yes or no, plus 2 reasons.
 * Answer : No, simply not by that. Have to do two other things to be sure. One is to do change in the having
 * having count(value) =5 so we know for sure that there are 5 in all the years. 
 * for number of years,  maybe we do a new query altogether: This below one proves that there are 5 distinct fiscal years for each company
 * SELECT company,  COUNT(DISTINCT fiscal_year)
 * FROM financials_clean
 * GROUP BY company;
 * and the earlier one proves that each year has all the 5 values of line items. 
 * so 5 companies, yes , 5 fiscal years proved yes, and 5 line items with values proved yes. 
 *
 */

-- END: 16:20

-- =====================================================
-- MARKING · RETEST 2 · 85/100 (pass mark 80, PASSED)
-- Time: 15:55–16:20, 25 of 30 min
-- =====================================================

-- Q1 (20/25) · output not submitted
-- query right: COUNT(value) beside AVG; HAVING keeps the all-NULL company M
/*
 company | avg_value | values_used | total_rows
 K       | 120.0     | 2           | 3
 M       | NULL      | 0           | 3
*/

-- Q2 (30/30) ✓
/*
 company | n_rows | n_vals | total | avg_v | losses
 B       | 2      | 0      | NULL  | NULL  | 0
 C       | 2      | 2      | 20    | 10.0  | 0
 A dropped: losses = 1, not 0.
*/

-- Q3 (20/25) · row count for (b) not stated
-- (b) returns 25 rows (5 companies × 5 years). Check 0 + flip 25 = 25.

-- Q4 (15/20) · remedies given, not reasons
/*
 No. Two reasons:
 1. A broken check also returns 0 rows. Only the flip (HAVING COUNT(value) = 5 → 25 rows) proves it works.
 2. A year with NO rows has no bucket, so the check can't flag it.
    Check one level up: GROUP BY company HAVING COUNT(DISTINCT fiscal_year) < 5.
*/
