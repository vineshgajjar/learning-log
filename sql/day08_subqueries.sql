/* ============================================================
   TASK 8 · SUBQUERIES · 2026-12-19
   WARM-UP: NULL comparisons
   ============================================================ */

-- Setup
DROP TABLE IF EXISTS w_null;
CREATE TABLE w_null (ticker TEXT, our_qty INTEGER, cust_qty INTEGER);
INSERT INTO w_null VALUES
    ('AAA', 30,   30),
    ('BBB', 30,   25),
    ('CCC', NULL, 30),
    ('DDD', NULL, NULL);

-- Question: what does this query return?
SELECT ticker,
       CASE
           WHEN our_qty =  cust_qty THEN 'Matched'
           WHEN our_qty <> cust_qty THEN 'Break'
           ELSE 'Other'
       END AS result
FROM w_null
ORDER BY ticker;

-- MY PREDICTION (before running):
-- AAA |Matched
-- BBB |Break
-- CCC |Other
-- DDD |Other

-- WHY does CCC get that label? (one sentence): I dont understand the question. do you mean why is CCC included in the output table ? because we have an else condition. so if it is not match or break it directly goes to the else condition. 

--Exercise 1: subquery in WHERE, one value

-- MY TURN
-- Question: Which company-years earned more net income than JPM's
--           average net income over its five years?
-- Columns:  company, fiscal_year, value
-- Keep:     only the companies that report in USD (JPM, NVDA, INTC)
-- Sort:     value, highest first
-- Expect:   3 rows


SELECT	f.company, 
		f.fiscal_year ,
		f.value
FROM	financials_clean AS f
INNER JOIN companies AS c
	ON f.company =c.company
WHERE c.currency ='USD'
	AND f.line_item ='net_income'
	AND f.value > (SELECT 	AVG(value)
					FROM	financials_clean 
					WHERE	line_item ='net_income'
					AND company ='JPM'
					)	
ORDER BY	f.value DESC ;

					
/* ============================================================
   EXERCISE 2: subquery in WHERE, a list (IN)
   ============================================================ */

-- Worked example: FY2025 revenue of the companies that report in USD
SELECT company, value
FROM financials_clean
WHERE line_item = 'revenue'
  AND fiscal_year = 2025
  AND company IN (SELECT company          -- returns a list: JPM, NVDA, INTC
                  FROM companies
                  WHERE currency = 'USD')
ORDER BY value DESC;                      -- 3 rows

-- MY TURN
-- Question: What were the FY2025 total assets of the companies whose
--           net income over the five years adds up to more than 60 billion?
-- Columns:  company, value (the total assets)
-- Keep:     only those companies, only FY2025
-- Sort:     value, highest first
-- Expect:   3 rows
-- Note:     use each company's own currency, no conversion


--Ex 2 : 

SELECT	company, 
		value
FROM	financials_clean 
WHERE	line_item ='total_assets'
	AND fiscal_year =2025
	AND company IN (SELECT	company
					FROM 	financials_clean 
					WHERE	line_item='net_income'
					GROUP BY company
					HAVING  sum(value)>60e9
			)
ORDER BY value DESC;



/* ============================================================
   EXERCISE 3: NOT IN, and a NULL in the list
   ============================================================ */

-- Worked example A: companies with no loss year
SELECT company
FROM companies
WHERE company NOT IN (SELECT company
                      FROM financials_clean
                      WHERE line_item = 'net_income'
                        AND value < 0)          -- list: INTC
ORDER BY company;	                            -- 4 rows


-- Setup B (Alt + X once)
DROP TABLE IF EXISTS w_funds;
CREATE TABLE w_funds (fund TEXT);
INSERT INTO w_funds VALUES ('A'), ('B'), ('C');

DROP TABLE IF EXISTS w_closed;
CREATE TABLE w_closed (fund TEXT);
INSERT INTO w_closed VALUES ('B'), (NULL);

-- Worked example B: which funds are not closed?
SELECT fund
FROM w_funds
WHERE fund NOT IN (SELECT fund FROM w_closed)   -- list: 'B', NULL
ORDER BY fund;                                  -- 0 rows, no error

-- The fix: remove NULLs from the list
SELECT fund
FROM w_funds
WHERE fund NOT IN (SELECT fund FROM w_closed
                   WHERE fund IS NOT NULL)      -- list: 'B'
ORDER BY fund;                                  -- 2 rows: A, C



-- Setup (Alt + X once)
DROP TABLE IF EXISTS x_ours;
CREATE TABLE x_ours (ticker TEXT);
INSERT INTO x_ours VALUES ('RY'), ('TD'), ('BNS'), ('BMO'), ('CM');

DROP TABLE IF EXISTS x_cust;
CREATE TABLE x_cust (ticker TEXT);
INSERT INTO x_cust VALUES ('RY'), ('BNS'), (NULL), ('CM');

-- MY TURN
-- Question: Which of our tickers does the custodian not hold?
-- Columns:  ticker
-- Keep:     only our tickers missing from the custodian's list
-- Sort:     ticker, A to Z
-- Expect:   2 rows
-- Use:      NOT IN with a subquery

SELECT	ticker 
FROM	x_ours 
WHERE	ticker NOT IN (SELECT ticker  
						FROM x_cust 
						WHERE ticker IS NOT null
						)
ORDER BY ticker ASC;

-- WHY (before running):
-- 1. How many rows would the query return?  - it will not show any rows, since NOT IN works with AND. therefore, the moment each row of X ours is compared with the each row of the X_cust, ocne it reaches the NULL row , SQL doesnt know that unknown, so there will be no row. 
-- 2. Using TD's row, explain why in one sentence.
--    (TD is checked against the list RY, BNS, NULL, CM.)  - As said in point one, here, TD from x_ours table will be taken, and compared to the rows of x_cust. TD<>RY, okay, it moves to next row, TD <> BNS okay, TD<>NULL, this is unknown, and TD<>CM. So, since TD<>NULL is unknown, and all 4 checks are combined with AND, SQL Doesnt know the Unknown, hence it cant show. Therefore the output will be blank. With using WHERE ticker IS NOT null , TD compares with the row 3 which is NULL, but skips it since its null, and hence only checks against the row 1,2,4. and skips row 3 which has the NULL value.  


/* ============================================================
   EXERCISE 4: subquery in FROM
   ============================================================ */

-- Worked example: count the years by result
SELECT r.result,
       COUNT(*) AS n_years
FROM (SELECT company,
             fiscal_year,
             CASE WHEN value < 0 THEN 'Loss' ELSE 'Profit' END AS result
      FROM financials_clean
      WHERE line_item = 'net_income') AS r      -- 25 rows go in
GROUP BY r.result
ORDER BY r.result;                               -- 2 rows: Loss 1 | Profit 24

-- Variant: filter on the alias (works in every database)
SELECT r.company, r.fiscal_year
FROM (SELECT company,
             fiscal_year,
             CASE WHEN value < 0 THEN 'Loss' ELSE 'Profit' END AS result
      FROM financials_clean
      WHERE line_item = 'net_income') AS r
WHERE r.result = 'Loss';                         -- 1 row: INTC

-- MY TURN
-- Tables:   our_positions (o), custodian_positions (c) in practice.db
--           columns: fund, ticker, quantity, price; key = fund + ticker
--           price tolerance: 0.01
-- Question: How many breaks of each type are there between the two files?
-- Columns:  break_type, n_breaks
-- Keep:     only breaks (no 'Matched' rows)
-- Labels:   'Missing at custodian', 'Missing in our file',
--           'Quantity and price', 'Quantity', 'Price', else 'Matched'
-- Sort:     n_breaks, highest first, then break_type A to Z
-- Expect:   5 rows, adding up to 13
-- Rule:     the inner query has no WHERE; the outer query removes 'Matched'



SELECT break_type, COUNT(*) AS n_breaks
FROM (SELECT
		(CASE WHEN c.ticker IS NULL THEN 'Missing at custodian'
			WHEN ABS(c.price-o.price) > 0.01 AND c.quantity <>o.quantity THEN  'Quantity and price'	
			WHEN o.ticker IS NULL THEN 'Missing in our file'
			WHEN c.quantity <>o.quantity THEN 'Quantity'
			WHEN ABS(c.price-o.price) > 0.01 THEN 'Price'
		ELSE 'Matched' END ) AS break_type
		FROM	our_positions AS o
		FULL JOIN custodian_positions AS c
		ON o.fund =c.fund 
		AND o.ticker =c.ticker) AS b
WHERE break_type <> 'Matched'
GROUP BY break_type 
ORDER BY n_breaks DESC, break_type ASC;


-- WHY (before running): suppose you delete line 248 (WHERE break_type <> 'Matched').
-- 1. How many rows would the result have, and what would n_breaks add up to? if no where, then there will be one more row in the result that show the count of the matched too. so row 6 will be matched and n_breaks will be 23.
-- 2. One sentence: why that total? missing at custodian 3, missing in our file 3 ,price 3, quantity 3, quantity and price 1, matched 23.


/* ============================================================
   EXERCISE 5: two tables, no JOIN (IN with a key list)
   ============================================================ */

-- Step 1: the inner query alone. Which companies are banks?
SELECT company FROM companies WHERE sector = 'Banks';     -- RBC, JPM

-- Step 2: the outer query with the list typed in
SELECT company, value
FROM financials_clean
WHERE line_item = 'net_income'
  AND fiscal_year = 2025
  AND company IN ('RBC', 'JPM')
ORDER BY value DESC;                                       -- 2 rows

-- Step 3: replace the typed list with the inner query
SELECT company, value
FROM financials_clean                  -- has the column we show (value)
WHERE line_item = 'net_income'
  AND fiscal_year = 2025
  AND company IN (SELECT company       -- the shared key, from the other table
                  FROM companies
                  WHERE sector = 'Banks')
ORDER BY value DESC;                                       -- same 2 rows



-- MY TURN (write step 1, step 2 and step 3)
-- Question: Which net income values of IT-sector companies were losses?
-- Columns:  company, fiscal_year, value
-- Keep:     only companies whose sector is 'IT'; only net income below 0
-- Sort:     value, lowest first
-- Expect:   1 row
-- Use:      a subquery on companies, no JOIN
-- (If step 1 returns nothing, check the spelling with
--  SELECT DISTINCT sector FROM companies;)


SELECT company 
FROM companies 
WHERE sector ='IT';


SELECT company, fiscal_year, value
FROM	financials_clean 
WHERE	company IN ('NVDA', 'INTC')
	AND line_item ='net_income'
	AND value < 0
ORDER BY value ASC;


SELECT company, fiscal_year, value
FROM	financials_clean 
WHERE	company IN (SELECT company 
					FROM companies 
					WHERE sector ='IT')
	AND line_item ='net_income'
	AND value < 0
ORDER BY value ASC;


/* ============================================================
   EXERCISE 6: an average and a list from another table
   ============================================================ */

-- Setup (safe to rerun; Alt + X once)
DROP TABLE IF EXISTS t8_funds;
CREATE TABLE t8_funds (fund TEXT, manager TEXT, region TEXT);
INSERT INTO t8_funds VALUES
    ('F1','Ana','Canada'), ('F2','Ben','Canada'),
    ('F3','Cara','US'), ('F4','Dev','US'), ('F5','Eli','US');
DROP TABLE IF EXISTS t8_holdings;
CREATE TABLE t8_holdings (fund TEXT, ticker TEXT, mkt_value INTEGER);
INSERT INTO t8_holdings VALUES
    ('F1','RY',120), ('F1','TD',80), ('F1','ENB',100),
    ('F2','RY',50),  ('F2','BNS',60),
    ('F3','AAPL',200), ('F3','MSFT',150), ('F3','NVDA',90),
    ('F4','AAPL',40),  ('F4','JPM',220);

-- Worked example: which Canadian holdings are worth more than the
-- average Canadian holding?
SELECT fund, ticker, mkt_value
FROM t8_holdings
WHERE fund IN (SELECT fund FROM t8_funds
               WHERE region = 'Canada')               -- list: F1, F2
  AND mkt_value > (SELECT AVG(mkt_value)
                   FROM t8_holdings
                   WHERE fund IN (SELECT fund FROM t8_funds
                                  WHERE region = 'Canada'))  -- 82
ORDER BY mkt_value DESC;                              -- 2 rows: F1 RY 120 | F1 ENB 100



-- MY TURN
-- Question: Which holdings of US funds are worth less than the
--           average holding of the Canadian funds?
-- Columns:  fund, ticker, mkt_value
-- Keep:     only holdings of funds whose region is 'US'
-- Sort:     mkt_value, lowest first
-- Expect:   1 row


--US Funds
SELECT fund 
FROM	t8_funds 
WHERE region ='US';

--Canadian Funds
SELECT	fund 
FROM 	t8_funds 
WHERE region ='Canada';

--Avg Mkt Val of Canadian Funds
SELECT AVG(mkt_value )
FROM t8_holdings 
WHERE fund IN 	(SELECT	fund 
				FROM 	t8_funds 
				WHERE region ='Canada');
--Final combined query:		
		
SELECT fund, ticker,mkt_value 
FROM	t8_holdings 
WHERE	fund IN (SELECT fund 
				FROM	t8_funds 
				WHERE region ='US')	
	AND mkt_value < (SELECT AVG(mkt_value )
					FROM t8_holdings 
					WHERE fund IN 	(SELECT	fund 
									FROM 	t8_funds 
									WHERE region ='Canada'))
ORDER BY mkt_value ASC;


/* ============================================================
   EXERCISE 7: HAVING list from one table, show columns from another
   ============================================================ */

-- Worked example: which companies earned more than 60 billion
-- in net income over the five years? Show their names.
SELECT company, name
FROM companies                              -- has the column we show (name)
WHERE company IN (SELECT company            -- the shared key
                  FROM financials_clean     -- has the values to total
                  WHERE line_item = 'net_income'
                  GROUP BY company
                  HAVING SUM(value) > 60e9) -- list: JPM, NVDA, RBC
ORDER BY company;                           -- 3 rows


-- MY TURN
-- Question: Which funds hold less than 300 in total market value?
-- Columns:  fund, manager
-- Keep:     only those funds (funds with no holdings are not included)
-- Sort:     fund, A to Z
-- Expect:   2 rows
-- Use:      subqueries only, no JOIN



--Math added another column mkt value to check what is there. will delete when combining in final query.
SELECT fund , sum(mkt_value) 
FROM t8_holdings 
GROUP BY fund 
HAVING SUM(mkt_value) <300;


--Final Query
SELECT	fund, manager 
FROM	t8_funds 
WHERE	fund IN (SELECT fund
				FROM t8_holdings 
				GROUP BY fund 
				HAVING SUM(mkt_value) <300)		
ORDER BY fund ASC;

/* ============================================================
   TASK 8 · TIMED PRACTICE · 2026-12-21
   30 minutes, no AI. 5 questions, 100 points.
   Start time: 18:32
   ============================================================ */

-- SETUP (select from here to the last INSERT, Alt + X once)
DROP TABLE IF EXISTS tp_securities;
CREATE TABLE tp_securities (ticker TEXT, sector TEXT, country TEXT);
INSERT INTO tp_securities VALUES
    ('RY',  'Banks',  'CA'), ('TD',   'Banks',  'CA'), ('JPM',  'Banks', 'US'),
    ('ENB', 'Energy', 'CA'), ('XOM',  'Energy', 'US'),
    ('MSFT','Tech',   'US'), ('SHOP', 'Tech',   'CA');

DROP TABLE IF EXISTS tp_trades;
CREATE TABLE tp_trades (trade_id INTEGER, account TEXT, ticker TEXT, amount INTEGER);  -- amount in $ thousands
INSERT INTO tp_trades VALUES
    (1, 'A1', 'RY',   50), (2, 'A1', 'ENB',  30), (3, 'A1', 'MSFT', 120),
    (4, 'A2', 'TD',   40), (5, 'A2', 'JPM', 100), (6, 'A2', 'RY',    20),
    (7, 'A3', 'XOM', 200), (8, 'A3', 'SHOP', 80),
    (9, 'A4', 'MSFT', 10), (10,'A4', 'TD',   15);

DROP TABLE IF EXISTS tp_restricted;
CREATE TABLE tp_restricted (ticker TEXT);
INSERT INTO tp_restricted VALUES ('XOM'), ('SHOP'), (NULL);


/* ------------------------------------------------------------
   Q1 (20 points): write
   Question: Which trades in Canadian securities were smaller than the
             average trade across ALL 10 trades?
   Columns:  trade_id, ticker, amount
   Keep:     only trades in securities whose country is 'CA'
   Sort:     amount, lowest first
   Expect:   5 rows
   ------------------------------------------------------------ */

--canadian sec
SELECT ticker 
FROM	tp_securities 
WHERE	country ='CA';

--avg trade
SELECT	AVG(amount)
FROM	tp_trades ;

--Final
SELECT trade_id ,ticker ,amount 
FROM tp_trades 
WHERE ticker IN (SELECT ticker 
				FROM	tp_securities 
				WHERE	country ='CA')	
	AND amount < 	(SELECT	AVG(amount)
					FROM	tp_trades)
ORDER BY amount ASC;


/* ------------------------------------------------------------
   Q2 (20 points): write
   Question: Which securities had 100 or more traded in total?
   Columns:  ticker, sector
   Keep:     only those securities
   Sort:     ticker, A to Z
   Expect:   3 rows
   Use:      subqueries only, no JOIN
   ------------------------------------------------------------ */

--ticker and sector
SELECT ticker, sector
FROM tp_securities 
WHERE	ticker IN ('JPM','MSFT','XOM')
ORDER BY ticker ASC;

--More than 100 traded in total. 
SELECT ticker
FROM tp_trades 
GROUP BY ticker 
HAVING sum(amount)>=100;

--final combined
SELECT ticker, sector
FROM tp_securities 
WHERE	ticker IN  (SELECT ticker
					FROM tp_trades 
					GROUP BY ticker 
					HAVING sum(amount)>=100)
ORDER BY ticker ASC;


/* ------------------------------------------------------------
   Q3 (25 points): write
   Question: Label each account by its total traded amount, then count
             the accounts in each label.
             'Large'  = 200 or more
             'Medium' = 100 to 199
             'Small'  = everything else
   Columns:  size_label, n_accounts
   Keep:     all labels that have at least one account
   Sort:     n_accounts, highest first, then size_label A to Z
   Expect:   3 rows, adding up to 4 accounts
   Use:      a subquery in FROM
   ------------------------------------------------------------ */

--Total traded 
SELECT	account, SUM(amount) AS total_traded		
FROM	tp_trades
GROUP BY account ;

--labelling
SELECT 	
		(CASE 
			WHEN SUM(amount)>=200 THEN 'Large'
			WHEN SUM(amount) BETWEEN 100 AND 199 THEN 'Medium'
			ELSE 'Small'
		END) AS size_label
FROM	tp_trades 
GROUP BY account ;


--Count query 
SELECT Count(*)
FROM tp_trades 
GROUP BY account;

--final
SELECT account , Count((CASE 
			WHEN SUM(amount)>=200 THEN 'Large'
			WHEN SUM(amount) BETWEEN 100 AND 199 THEN 'Medium'
			ELSE 'Small'
		END) AS size_label)
FROM tp_trades 
GROUP BY account;

-- okay i know i just need to add the count query which i have written above,but im not sure how to combine. where does the thing go. 

/* ------------------------------------------------------------
   Q4 (15 points): predict (before running)
   Write the number each query returns.
   Then one sentence: why does Query A return that number?
   ------------------------------------------------------------ */

-- Query A
SELECT COUNT(*) FROM tp_trades
WHERE ticker NOT IN (SELECT ticker FROM tp_restricted);

/*
 * Prediction A: It will give 0. 
 * Why does it return a number: since that table tp_restricted has a null, the tickers will be checked against ticker in tprestricted, and that table has a NULL row, since comparision against NULL is unknown, the count(*) gives 0. 
 */

-- Query B
SELECT COUNT(*) FROM tp_trades
WHERE ticker NOT IN (SELECT ticker FROM tp_restricted
                     WHERE ticker IS NOT NULL);

/*
 * Prediciton B: It should give 10-2=8 Explanation : COUNT (*) is 10. Where ticker not in etc etc.. gives 2, so we subract those, hence 8. 
 */

-- Query C
SELECT COUNT(*) FROM tp_trades
WHERE ticker IN (SELECT ticker FROM tp_restricted);

/*
 * Prediciton C: answer : 2. COUNT (*) is 10. But WHERE ticker IN (SELECT ticker FROM tp_restricted) gives 2, so those 2 out of 10 will be used other 8 will be filtered out. 
 */

/* ------------------------------------------------------------
   Q5 (20 points): find the bugs (2 bugs)
   Intended question: Which accounts have never traded a Tech security?
                      (account, A to Z)
   This query has 2 bugs. Write the fixed query, its row count
   (after running), and one sentence per bug saying what it did wrong.
   ------------------------------------------------------------ */

SELECT account
FROM tp_trades
WHERE ticker NOT IN (SELECT ticker
                     FROM tp_securities
                     WHERE sector = 'Tech')
ORDER BY account ;

-- FIXED QUERY:


SELECT account
FROM tp_trades
WHERE ticker NOT IN (SELECT ticker
                     FROM tp_securities
                     WHERE sector = 'Tech')
GROUP BY account 
ORDER BY account ASC;

--Tried to reverse engineer and also use the group by. I think we need to use count in the outer query. Maybe case when tech then 0, else 1 end ? 
SELECT account
FROM tp_trades
WHERE ticker NOT IN ('MSFT', 'SHOP')
GROUP BY account 
ORDER BY account ASC;

-- Row count (after running):
-- Bug 1:Order by account should have ASC. correct : ORDER BY account ASC;
-- Bug 2:I dont know, i tried even by labelling the companies, but still the outer query has some mistake which i cant figure out. 

--The correct answer should show A2 and A4

/* End time: 19:00
   ============================================================ */


/* ============================================================
   MARKING · 68/100 · 2026-12-21
   Q1 20/20 · Q2 20/20 · Q3 10/25 · Q4 14/15 · Q5 4/20
   ============================================================ */

-- Q3 (concept): mine: COUNT((CASE … END) AS size_label) … GROUP BY account
-- why: label each account in a FROM subquery, then count per label outside.
SELECT a.size_label, COUNT(*) AS n_accounts
FROM (SELECT account,
             CASE WHEN SUM(amount) >= 200 THEN 'Large'
                  WHEN SUM(amount) >= 100 THEN 'Medium'
                  ELSE 'Small'
             END AS size_label
      FROM tp_trades
      GROUP BY account) AS a
GROUP BY a.size_label
ORDER BY n_accounts DESC, a.size_label ASC;      -- Large 2 | Medium 1 | Small 1

-- Q4 (why A): one NULL makes NOT IN unknown for every non-restricted row;
-- WHERE keeps only true rows, so COUNT(*) counts nothing = 0.

-- Q5 (concept): mine: WHERE ticker NOT IN (Tech tickers)  + no DISTINCT
-- why bug 1: tested each trade, not each account (A1, A3, A4 traded Tech but have other trades).
-- why bug 2: no DISTINCT, one row per trade (7 rows).
SELECT DISTINCT account
FROM tp_trades
WHERE account NOT IN (SELECT account                 -- accounts that traded Tech
                      FROM tp_trades
                      WHERE ticker IN (SELECT ticker
                                       FROM tp_securities
                                       WHERE sector = 'Tech'))
ORDER BY account;                                    -- 1 row: A2


/* ============================================================
   TASK 8 · RETEST · 2026-12-22
   Weak spots: subquery in FROM over grouped data; "never" questions.
   20 minutes, no AI. 3 questions, 100 points.
   Start time: 18:10
   ============================================================ */

-- SETUP (select from here to the last INSERT, Alt + X once)
DROP TABLE IF EXISTS rt_clients;
CREATE TABLE rt_clients (client TEXT, region TEXT);
INSERT INTO rt_clients VALUES
    ('C1','East'), ('C2','West'), ('C3','East'), ('C4','West'),
    ('C5','East'), ('C6','West'), ('C7','East');          -- C7 has no orders

DROP TABLE IF EXISTS rt_orders;
CREATE TABLE rt_orders (order_id INTEGER, client TEXT, product TEXT, amount INTEGER);
INSERT INTO rt_orders VALUES
    (1,'C1','Equity',500), (2,'C1','Bond',200),  (3,'C1','Equity',300),
    (4,'C2','Bond',400),   (5,'C2','Crypto',100),
    (6,'C3','Equity',250),
    (7,'C4','Bond',150),   (8,'C4','Bond',350),  (9,'C4','Equity',50),
    (10,'C5','Crypto',600),
    (11,'C6','Equity',120);


/* ------------------------------------------------------------
   Q1 (40 points): write
   Question: Label each client by how many orders they placed, then
             count the clients in each label.
             'Active'     = 3 or more orders
             'Occasional' = 2 orders
             'One-off'    = 1 order
   Columns:  activity, n_clients
   Keep:     only clients who placed at least one order
   Sort:     n_clients, highest first, then activity A to Z
   Expect:   3 rows, adding up to 6 clients
   Use:      a subquery in FROM
   ------------------------------------------------------------ */

--Step 1.
SELECT 	client ,
		CASE WHEN COUNT(amount) >=3 THEN 'Active'
		WHEN	COUNT(amount) =2 THEN 'Occasional'
		WHEN COUNT(amount) =1 THEN 'One-off'
		END ,
		COUNT(amount )
FROM	rt_orders 
GROUP BY client; 

--Final Query
SELECT 	a.activity 	, count(a.activity) AS n_clients
FROM (SELECT 	CASE WHEN COUNT(amount) >=3 THEN 'Active'
		WHEN	COUNT(amount) =2 THEN 'Occasional'
		WHEN COUNT(amount) =1 THEN 'One-off'
		END AS activity
		FROM	rt_orders 
		GROUP BY client)  AS a
GROUP BY a.activity 
ORDER BY n_clients DESC;


/* ------------------------------------------------------------
   Q2 (35 points): write
   Question: Which clients have never placed a Crypto order?
   Columns:  client, region
   Keep:     every client in rt_clients, including clients with no
             orders, unless they placed at least one Crypto order
   Sort:     client, A to Z
   Expect:   5 rows
   ------------------------------------------------------------ */

--placed crypto ORDER :
SELECT client, product
FROM rt_orders 
WHERE product = 'Crypto'
GROUP BY client;

--Didnt place crypto order : 
SELECT 	client
FROM rt_orders 
WHERE client NOT IN (SELECT client
					FROM rt_orders 
					WHERE product = 'Crypto'
					GROUP BY client)		
GROUP BY client 
ORDER BY client ASC;

--Final: 
SELECT	client, region
FROM rt_clients 
WHERE client IN (SELECT client
				FROM rt_orders 
				WHERE client NOT IN (SELECT client
									FROM rt_orders 
									WHERE product = 'Crypto'
									GROUP BY client)		
				GROUP BY client )
ORDER BY client ASC;

--Note, i am gettin gthe same result with using distinct and without using distinct, so i chose the one without distinct. 
/* ------------------------------------------------------------
   Q3 (25 points): predict (before running)
   For each query, list every client it returns, in ORDER BY order.
   Then one sentence: why does C1 appear in Query A but not in Query B?
   ------------------------------------------------------------ */

-- Query A
SELECT DISTINCT client
FROM rt_orders
WHERE product <> 'Bond'
ORDER BY client;

/*
 * sql uses <> as AND. so if C1 has Bond in row 3, but has other things in row one and row two, then sql will just check it with one row, and then move on to the next. SO C1's first row doesnt have a bond, simple, so show c1. now check c2. etc etc. 
 * The output this will show is : C1,C2,C3,C4, C5,C6	
 */


-- Query B
SELECT client
FROM rt_clients
WHERE client NOT IN (SELECT client
                     FROM rt_orders
                     WHERE product = 'Bond')
ORDER BY client;

/*
 * here the subquery checks the list of companies that have bond, and then we use not in. to see out of 6 names, which has the bond (based on subqiery) lets not take them. 
 * And hence, it will show correct output, and ignore the ones that have the bonds. which are C1,C2,C4
 * Output will be : C3,C5,C6,C7
 */

-- MY PREDICTION (before running):
-- Query A:
-- Query B:
-- Why C1:


/* End time: 18:28
   ============================================================ */


/* ============================================================
   RETEST MARKING · 78/100 · 2026-12-22 · Q1 34/40 · Q2 22/35 · Q3 22/25
   ============================================================ */

-- Q1: mine: COUNT(amount) … ORDER BY n_clients DESC
-- why: count orders with COUNT(*); the card asks for a second sort level.
SELECT a.activity, COUNT(*) AS n_clients
FROM (SELECT client,
             CASE WHEN COUNT(*) >= 3 THEN 'Active'
                  WHEN COUNT(*) = 2  THEN 'Occasional'
                  ELSE 'One-off'
             END AS activity
      FROM rt_orders
      GROUP BY client) AS a
GROUP BY a.activity
ORDER BY n_clients DESC, a.activity ASC;      -- One-off 3 | Active 2 | Occasional 1

-- Q2: mine: WHERE client IN (clients from rt_orders NOT IN Crypto list)
-- why: that list only holds clients with orders, so C7 was dropped (4 rows, not 5).
SELECT client, region
FROM rt_clients
WHERE client NOT IN (SELECT client
                     FROM rt_orders
                     WHERE product = 'Crypto')
ORDER BY client;                              -- C1, C3, C4, C6, C7

-- Q3 why C1: A checks each order (C1's Equity orders pass); B checks the client
-- against the Bond-client list, and C1 is on it (order 2).
