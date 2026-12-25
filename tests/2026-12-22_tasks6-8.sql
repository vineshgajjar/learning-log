-- =====================================================
-- SELF-TEST: tasks 6-8 (joins, reconciliation, subqueries)
-- Date: 2026-12-22
-- Closed book: no AI, no notes, no earlier SQL files
-- Time limit: 50 minutes | Pass mark: 80/100
-- Time taken: 48 minutes
-- =====================================================


-- =====================================================
-- SETUP: select from here to "END OF SETUP", then Alt + X
-- All data is made up.
-- =====================================================
DROP TABLE IF EXISTS st_accounts;
CREATE TABLE st_accounts (account TEXT, client_name TEXT, currency TEXT);
INSERT INTO st_accounts VALUES
('A1','Maple Pension','CAD'),
('A2','Harbour Trust','USD'),
('A3','North Shore','CAD'),
('A4','Cedar Endowment','USD'),
('A5','Lakeview Family','USD'),
('A6','Summit Foundation','CAD'),
('A7','Pine Street','USD'),
('A8','Birch Insurance','CAD');

DROP TABLE IF EXISTS st_securities;
CREATE TABLE st_securities (ticker TEXT, sector TEXT);
INSERT INTO st_securities VALUES
('SU','Energy'),('CNQ','Energy'),('XOM','Energy'),('ENB','Energy'),
('RY','Financials'),('JPM','Financials'),
('NVDA','IT'),('MSFT','IT');

DROP TABLE IF EXISTS st_trades;
CREATE TABLE st_trades (trade_id INTEGER, account TEXT, ticker TEXT, trade_date TEXT, amount REAL);
INSERT INTO st_trades VALUES
(1,'A1','SU','2026-11-03',300),
(2,'A1','RY','2026-11-10',150),
(3,'A1','NVDA','2026-12-02',250),
(4,'A2','NVDA','2026-11-12',100),
(5,'A2','MSFT','2026-12-04',80),
(6,'A2','JPM','2026-12-09',220),
(7,'A3','CNQ','2026-11-18',120),
(8,'A3','RY','2026-12-01',60),
(9,'A4','JPM','2026-11-20',400),
(10,'A4','XOM','2026-12-03',100),
(11,'A5','MSFT','2026-11-25',40),
(12,'A5','JPM','2026-12-10',90),
(13,'A6','RY','2026-11-27',200),
(14,'A6','NVDA','2026-12-11',140),
(15,'A4','MSFT','2026-12-14',99),
(16,'A8','RY','2026-12-15',50);

DROP TABLE IF EXISTS st_ours;
CREATE TABLE st_ours (account TEXT, ticker TEXT, quantity INTEGER, price REAL);
INSERT INTO st_ours VALUES
('A1','SU',500,52.10),
('A1','RY',200,170.00),
('A2','NVDA',100,180.00),
('A2','JPM',150,300.00),
('A3','CNQ',400,45.00),
('A3','RY',90,170.00),
('A4','XOM',250,115.00),
('A4','JPM',60,300.00),
('A5','MSFT',75,480.00),
('A6','RY',120,170.00);

DROP TABLE IF EXISTS st_cust;
CREATE TABLE st_cust (account TEXT, ticker TEXT, quantity INTEGER, price REAL);
INSERT INTO st_cust VALUES
('A1','SU',500,52.105),
('A1','RY',200,170.00),
('A2','NVDA',1000,18.00),
('A2','JPM',150,300.00),
('A3','CNQ',400,45.50),
('A3','RY',90,170.00),
('A4','XOM',205,115.00),
('A5','MSFT',75,480.00),
('A6','RY',120,170.00),
('A6','NVDA',35,180.00),
('A8','RY',50,170.00);

-- Setup check, expect: 8 | 8 | 16 | 10 | 11
SELECT (SELECT COUNT(*) FROM st_accounts)   AS accounts,
       (SELECT COUNT(*) FROM st_securities) AS securities,
       (SELECT COUNT(*) FROM st_trades)     AS trades,
       (SELECT COUNT(*) FROM st_ours)       AS ours,
       (SELECT COUNT(*) FROM st_cust)       AS cust;
-- ================== END OF SETUP =====================


-- =====================================================
-- Q1 (15 points) WRITE  | tables: financials_clean, companies
-- Question: For each reporting currency, how did net income look
--           over FY2021-2025?
-- Columns:  currency,
--           n_companies    (how many companies),
--           total_ni_bn    (total net income, in billions, 1 decimal),
--           n_losses       (how many company-years had a net loss)
-- Keep:     all currencies, all years
-- Sort:     currency A to Z
-- Expect:   2 rows
-- =====================================================

SELECT 	c.currency AS currency,
		COUNT(*),
		ROUND(SUM(value)/1e9,1) AS total_ni_bn,
		COUNT(CASE WHEN f.value < 0 THEN 1
			END ) AS n_losses
FROM companies AS c
LEFT JOIN financials_clean AS f
	ON f.company =c.company 
WHERE f.line_item ='net_income'
GROUP BY c.currency 
ORDER BY c.currency ASC;

-- =====================================================
-- Q2 (15 points) WRITE  | tables: st_accounts, st_trades
-- Question: For every USD account, how many trades of 100 or more
--           did it make?
-- Columns:  account, client_name, n_large_trades
-- Keep:     only USD accounts, but every one of them;
--           show 0 if it made no trades of 100 or more
-- Sort:     n_large_trades highest first, then account A to Z
-- Expect:   4 rows
-- =====================================================

SELECT 	a.account , 
		a.client_name ,
		COUNT(CASE WHEN o.quantity>=100 THEN 1 END ) AS n_large_trades
FROM st_accounts AS a
LEFT JOIN st_ours AS o
	ON a.account =o.account 
WHERE a.currency ='USD'
GROUP BY a.account 
ORDER BY n_large_trades DESC, a.account ASC;


-- =====================================================
-- Q3 (20 points) WRITE  | tables: st_ours, st_cust
-- Question: Which positions disagree between our file and the
--           custodian's? A position is one account + one ticker.
-- Columns:  account, ticker (always filled in),
--           our_qty, cust_qty,
--           qty_difference (ours minus custodian),
--           break_type
-- Labels:   'Missing at custodian', 'Missing in our file',
--           'Price', 'Quantity', 'Quantity and price'
-- Keep:     only breaks, from both files. Prices that differ by
--           0.01 or less count as equal.
-- Sort:     break_type A to Z, then account, then ticker
-- Expect:   6 rows
-- =====================================================


SELECT 	COALESCE(o.account , c.account )AS account ,
		COALESCE (o.ticker, c.ticker ) AS ticker ,
		o.quantity AS our_qty,
		c.quantity AS cust_qty,
		o.quantity -c.quantity AS qty_difference ,
		(CASE 
			WHEN c.account IS NULL THEN  'Missing at custodian'
			WHEN o.account IS NULL THEN 'Missing in our file'
			WHEN ABS(o.price-c.price)>0.01 AND o.quantity <> c.quantity THEN 'Quantity and price'
			WHEN ABS(o.price-c.price)>0.01 THEN 'Price'
			WHEN o.quantity <> c.quantity THEN 'Quantity'
			ELSE 'Matched'
		END) AS break_type
FROM st_ours AS o 
FULL JOIN st_cust AS c
	ON o.account =c.account 
	AND o.ticker =c.ticker
WHERE break_type <> 'Matched'
ORDER BY break_type ASC, account ASC, ticker ASC;

-- =====================================================
-- Q4 (15 points) WRITE
-- tables: st_accounts, st_trades, st_securities
-- Question: Which accounts have never traded an Energy security?
-- Columns:  account, client_name
-- Keep:     every account in st_accounts that has never traded
--           an Energy security
-- Sort:     account A to Z
-- Expect:   5 rows
-- =====================================================

--Energy account: 
SELECT account , ticker 
FROM st_trades 
WHERE ticker IN (SELECT	ticker
					FROM st_securities 
					WHERE sector ='Energy')	
ORDER BY account ASC; 

--Final Query : 
SELECT account , client_name 
FROM st_accounts 
WHERE account NOT IN 	(SELECT account
						FROM st_trades 
						WHERE ticker IN (SELECT	ticker
										FROM st_securities 
										WHERE sector ='Energy')	)	
ORDER BY account ASC; 


-- =====================================================
-- Q5 (10 points) PREDICT, before running anything
-- These tables are not in practice.db. Work from what you see.
--
-- funds            holdings                  closed
-- fund             fund | ticker | qty       fund
-- ----             ---- | ------ | ----      ----
-- F1               F1   | RY     | 10        F2
-- F2               F1   | NVDA   | 20        NULL
-- F3               F2   | RY     | NULL
--                  F9   | TD     | 40
--
-- 5a (6 points): write every row and every cell, in order.
--
--   SELECT f.fund,
--          COUNT(*)     AS n_rows,
--          COUNT(h.qty) AS n_qty,
--          SUM(h.qty)   AS total_qty
--   FROM funds AS f
--   LEFT JOIN holdings AS h
--       ON h.fund = f.fund
--   GROUP BY f.fund
--   ORDER BY f.fund;
--
/*
 * Prediction 5a:
 * fund, n_rows, n_qty, total_qty
 * F1,2,2,30
 * F2,1,0,NULL
 * F3,0,0,NULL
 * F9,1,1,40
 * since we used left join, the row in holdings for the fund that doesnt exist , the data doesnt go away, it stays. 
 */


-- 5b (4 points): what number does this return, and why?
--    (the number + 1-2 sentences on the logic)
--
--   SELECT COUNT(*) AS n
--   FROM funds
--   WHERE fund NOT IN (SELECT fund FROM closed);
-- =====================================================
-- 5a:
--
-- 5b number:0
-- 5b why:the subquery's result is f2,null. Now when fund not in (f2,null) will compare each item (f1,f2,f3) against (f2,Null). When comparing F1 with f2 and null, the result is unknown. when comparing f2 with f2 and null the result is unknown again. when comparing f2 with f2, which is equal, hence its false (not in), f2 with null, unknown. hence count of 3 unknowns is zero. WHen using NOT IN with null inside then sql treats as condition 1 and condition two. both have to meet. 



-- =====================================================
-- Q6 (10 points) WRITE  | table: st_trades
-- Question: Group accounts by their total traded amount. How many
--           accounts are in each size group, and what is the
--           average account total in that group?
-- Size:     'Large'  = total of 400 or more
--           'Medium' = total of 150 or more, but under 400
--           'Small'  = total under 150
-- Columns:  size_label, n_accounts, avg_account_total
-- Keep:     only accounts that appear in st_trades
-- Sort:     n_accounts highest first, then size_label A to Z
-- Expect:   3 rows
-- =====================================================


--To create labels
SELECT	account , sum(amount),
		CASE 
			WHEN sum(amount)>=400 THEN 'Large'
			WHEN sum(amount) BETWEEN 150 AND 400 THEN 'Medium'
			WHEN sum(amount)<150 THEN 'small'
		END
FROM	st_trades 
GROUP BY account ;

--Final
SELECT 	account_groups.size_label ,
		COUNT(*) AS n_accounts,
		AVG(account_groups.account_total) AS avg_account_total
FROM (SELECT	account , sum(amount) AS account_total,
		CASE 
			WHEN sum(amount)>=400 THEN 'Large'
			WHEN sum(amount) BETWEEN 150 AND 400 THEN 'Medium'
			WHEN sum(amount)<150 THEN 'small'
		END AS size_label
	FROM	st_trades 
	GROUP BY account) AS account_groups
GROUP BY account_groups.size_label 
ORDER BY n_accounts DESC, account_groups.size_label ASC;

-- =====================================================
-- Q7 (15 points) FIND THE BUG: 1 bug in 7a, 1 bug in 7b
-- For each one, give:
--   (1) the corrected query
--   (2) its row count, after running
--   (3) why the original gives the wrong result (1-2 sentences:
--       what happens to the rows, not only what you changed)
--
-- 7a (8 points)
-- Should answer: which securities had no trades in December 2026?
-- Include securities that have never been traded at all.
-- (The data ends in December 2026, so the date test is complete.)
-- =====================================================
SELECT s.ticker, s.sector
FROM st_securities AS s
LEFT JOIN st_trades AS t
    ON t.ticker = s.ticker
WHERE t.trade_date >= '2026-12-01'
  AND t.trade_id IS NULL
ORDER BY s.ticker;

-- 7a corrected:FULL columns showing all the relevant data
SELECT 	COALESCE (t.ticker , s.ticker) AS ticker,
		s.sector, 
		t.account ,
		t.trade_date ,
		t.amount 
FROM st_securities AS s 
FULL JOIN st_trades AS t
	ON t.ticker =s.ticker 
WHERE s.ticker NOT IN (SELECT ticker
						FROM st_trades
						WHERE trade_date >='2026-12-01'
						)
	OR t.ticker IS NULL 
GROUP BY s.ticker 
ORDER BY s.ticker ;

-----SHowing only ticker and sector as shown in the wrong query. ticker and sector column only. 

SELECT 	s.ticker, s.sector 
FROM st_securities AS s 
FULL JOIN st_trades AS t
	ON t.ticker =s.ticker 
WHERE s.ticker NOT IN (SELECT ticker
						FROM st_trades
						WHERE trade_date >='2026-12-01'
						)
	OR t.ticker IS NULL 
GROUP BY s.ticker 
ORDER BY s.ticker ;

-- 7a row count (after running):
-- 7a why:


-- 7b (7 points)
-- Should answer: which trades in CAD accounts were larger than the
-- average trade in CAD accounts?
SELECT t.trade_id, a.client_name, t.amount
FROM st_trades AS t
INNER JOIN st_accounts AS a
    ON a.account = t.account
WHERE a.currency = 'CAD'
  AND t.amount > (SELECT AVG(amount)
                  FROM st_trades)
ORDER BY t.amount DESC;

-- 7b corrected:

-- 7b row count (after running): 3 rows.
-- 7b why: becasue CNQ and SU were traded in NOV, and ENB because we included the ticker that has never been traded at all. 


-- ================== END OF TEST ======================



-- =====================================================
-- MARKING (2026-12-23): 72/100, 48 min, not passed
-- Q1 9 | Q2 8 | Q3 20 | Q4 15 | Q5 6 | Q6 9 | Q7a 5 | Q7b 0
-- =====================================================

-- Q1 mine: COUNT(*)   (concept)
-- why: after a join COUNT(*) counts rows (company-years), not companies
SELECT c.currency,
       COUNT(DISTINCT f.company)                AS n_companies,
       ROUND(SUM(f.value) / 1e9, 1)             AS total_ni_bn,
       COUNT(CASE WHEN f.value < 0 THEN 1 END)  AS n_losses
FROM financials_clean AS f
INNER JOIN companies AS c
    ON c.company = f.company
WHERE f.line_item = 'net_income'
GROUP BY c.currency
ORDER BY c.currency;

-- Q2 mine: LEFT JOIN st_ours, o.quantity >= 100   (slip)
-- why: the question counts trades; st_ours holds positions
SELECT a.account, a.client_name,
       COUNT(t.trade_id) AS n_large_trades
FROM st_accounts AS a
LEFT JOIN st_trades AS t
    ON  t.account = a.account
    AND t.amount >= 100
WHERE a.currency = 'USD'
GROUP BY a.account, a.client_name
ORDER BY n_large_trades DESC, a.account;

-- Q5a mine: F3 n_rows = 0, and a row for F9   (concept)
-- correct: F1 2 2 30 | F2 1 0 NULL | F3 1 0 NULL
-- why: LEFT JOIN keeps all LEFT rows (F3 = 1 row); F9 is only on the right

-- Q5b mine: F2 unknown   (concept)
-- correct: F2 is false; F1 and F3 are unknown; WHERE keeps only true

-- Q6 mine: 'small'   (slip) -> 'Small'

-- Q7a mine: FULL JOIN + NOT IN + GROUP BY (right rows, bug not explained)
-- why: unmatched rows have a NULL trade_date, so the date test in WHERE
--      removes them before IS NULL can find them
SELECT s.ticker, s.sector
FROM st_securities AS s
LEFT JOIN st_trades AS t
    ON  t.ticker = s.ticker
    AND t.trade_date >= '2026-12-01'
WHERE t.trade_id IS NULL
ORDER BY s.ticker;                      -- 3 rows

-- Q7b mine: no corrected query
-- why: the inner query needs its own CAD filter (158.75, not 149.94)
SELECT t.trade_id, a.client_name, t.amount
FROM st_trades AS t
INNER JOIN st_accounts AS a
    ON a.account = t.account
WHERE a.currency = 'CAD'
  AND t.amount > (SELECT AVG(amount)
                  FROM st_trades
                  WHERE account IN (SELECT account
                                    FROM st_accounts
                                    WHERE currency = 'CAD'))
ORDER BY t.amount DESC;                 -- 3 rows





-- =====================================================
-- RETEST (2026-12-24): joins and subqueries
-- Closed book: no AI, no notes, no scrolling up
-- Time limit: 25 minutes | Pass mark: 80/100
-- Time taken: 23 minutes
-- =====================================================

-- SETUP: select from here to "END OF RETEST SETUP", then Alt + X
-- All data is made up.
DROP TABLE IF EXISTS rs_funds;
CREATE TABLE rs_funds (fund TEXT, fund_name TEXT, region TEXT);
INSERT INTO rs_funds VALUES
('G1','Maple Equity','Canada'),
('G2','Liberty Growth','US'),
('G3','Prairie Income','Canada'),
('G4','Hudson Value','US'),
('G5','Pacific Bond','US'),
('G6','Laurentian Balanced','Canada');

DROP TABLE IF EXISTS rs_orders;
CREATE TABLE rs_orders (order_id INTEGER, fund TEXT, order_date TEXT, amount REAL);
INSERT INTO rs_orders VALUES
(1,'G1','2026-10-05',500),
(2,'G1','2026-11-12',200),
(3,'G1','2026-11-20',300),
(4,'G2','2026-10-15',100),
(5,'G2','2026-11-03',900),
(6,'G3','2026-10-22',250),
(7,'G3','2026-10-30',150),
(8,'G4','2026-11-18',400),
(9,'G4','2026-11-25',700),
(10,'G4','2026-10-09',600),
(11,'G6','2026-11-28',220);

-- Setup check, expect: 6 | 11
SELECT (SELECT COUNT(*) FROM rs_funds)  AS funds,
       (SELECT COUNT(*) FROM rs_orders) AS orders;
-- ============== END OF RETEST SETUP ==================
-- All orders are dated October or November 2026.


-- =====================================================
-- R1 (20 points) WRITE  | tables: rs_orders, rs_funds
-- Question: For each region, how many funds placed orders, how many
--           orders did they place, and what was the total amount?
-- Columns:  region,
--           n_funds      (number of funds that placed orders),
--           n_orders     (number of individual orders),
--           total_amount (all order amounts added up)
-- Keep:     only funds with at least one order
-- Sort:     region A to Z
-- Expect:   2 rows
-- =====================================================

SELECT	f.region ,
		COUNT(o.fund) AS n_funds ,
		COUNT(o.order_id) AS n_orders,
		sum(o.amount) AS total_amount 
FROM	rs_funds AS f
LEFT JOIN	rs_orders AS o
	ON	f.fund =o.fund 
GROUP BY f.region 
ORDER BY region ASC;

-- =====================================================
-- R2 (20 points) WRITE  | tables: rs_funds, rs_orders
-- Question: For every fund, how many orders did it place in
--           November 2026?
-- Columns:  fund, fund_name,
--           n_nov_orders (number of individual orders, not amounts)
-- Keep:     every fund; show 0 if it placed none in November
-- Sort:     n_nov_orders highest first, then fund A to Z
-- Expect:   6 rows
-- =====================================================

SELECT f.fund , f.fund_name , count(o.order_id ) AS n_nov_orders
FROM	rs_funds AS f
LEFT JOIN rs_orders AS o
	ON f.fund =o.fund 
	AND o.order_date >'2026-11-01'
GROUP BY f.fund 
ORDER BY n_nov_orders DESC, f.fund ASC;

-- =====================================================
-- R3 (20 points) PREDICT, before running anything
-- These tables are not in practice.db. Work from what you see.
--
-- desks         desk_trades
-- desk          trade_id | desk | amount
-- ----          -------- | ---- | ------
-- D1            1        | D1   | 50
-- D2            2        | D1   | NULL
-- D3            3        | D2   | 30
--               4        | D7   | 90
--
-- R3a (12 points): write every row and every cell, in order.
--
--   SELECT d.desk,
--          COUNT(*)          AS n_rows,
--          COUNT(t.trade_id) AS n_trades,
--          COUNT(t.amount)   AS n_amounts,
--          SUM(t.amount)     AS total_amount
--   FROM desks AS d
--   LEFT JOIN desk_trades AS t
--       ON t.desk = d.desk
--   GROUP BY d.desk
--   ORDER BY d.desk;
--
-- R3b (8 points):
--   (1) write every row and every cell
--   (2) what happens to D3, and why? (1-2 sentences)
--
--   SELECT d.desk, t.trade_id
--   FROM desks AS d
--   LEFT JOIN desk_trades AS t
--       ON t.desk = d.desk
--   WHERE t.amount >= 40
--   ORDER BY d.desk;
-- =====================================================
-- R3a:
/*
 * D1,2,2,50
 * D2,1,2,30
 * D3,0,0,NULL
 * D7,0,0,NULL
 */
--
--
-- R3b (1):
/*
 * desk, trade_id
 * D1,D1
 * 
 * 
 * 
 */
--
-- R3b (2):
/*
 * D3 BEFORE JOIN IS D3. after join it is d3,null,null. where filters with trade amount >40 and since its null, slq cant decide what this unknown is. therefore is eliminated. 
 */



-- =====================================================
-- R4 (20 points) FIND THE BUG: 1 bug
-- Should answer: list every fund with its October 2026 orders.
-- A fund with no October orders must still appear once, with NULL
-- as its order_id.
--
-- Give:
--   (1) the corrected query: fix the bug, don't rewrite the query
--   (2) its row count, after running
--   (3) which funds the original loses, and why each one is lost
--       (1 sentence per fund)
-- =====================================================
SELECT f.fund, f.fund_name, o.order_id
FROM rs_funds AS f
LEFT JOIN rs_orders AS o
    ON o.fund = f.fund
WHERE o.order_date BETWEEN '2026-10-01' AND '2026-10-31'
ORDER BY f.fund, o.order_id;

-- R4 (1) corrected query: The bu is that the condition filter is in where and not under the ON with AND . 

SELECT f.fund, f.fund_name, o.order_id
FROM rs_funds AS f
LEFT JOIN rs_orders AS o
    ON o.fund = f.fund
    AND o.order_date BETWEEN '2026-10-01' AND '2026-10-31'
ORDER BY f.fund, o.order_id;


-- R4 (2) row count, after running:7
-- R4 (3) funds lost, and why each one:G5 AND G6 both are lost. why : because the filter was in where. where is used to show the final output. andy filter under on as AND stays there but with null values. which we need. the question explicitly states that the NULL rows should stay.
/*
 * G5 was lost because : there were 0 transactions. 
 * g7 was lost because : it had only one transactiuon in nov, not in oct. but with the change of the placement of filter determined what happens with the rows that dont match the filters. if filter is in where, the output just eliminates from the final result. if the filter is under ON as AND, then the rows show, but with NULL values, which is what we need. 
 */



-- =====================================================
-- R5 (20 points) WRITE  | tables: rs_orders, rs_funds
-- Question: Which orders from US funds were larger than the average
--           order from US funds?
--           (average = the average amount of one order, not of one fund)
-- Columns:  order_id, fund_name, amount
-- Keep:     only orders from US funds that are above that average
-- Sort:     amount highest first
-- Expect:   3 rows
-- =====================================================

SELECT	o.order_id ,
		f.fund_name ,
		o.amount 
FROM	rs_funds AS f
LEFT JOIN rs_orders AS o
	ON f.fund =o.fund 
	AND f.region='US'
	AND o.amount >AVG(o.amount )
ORDER BY amount	DESC;


-- ================= END OF RETEST =====================


-- =====================================================
-- RETEST MARKING (2026-12-24): 59/100, 23 min, not passed
-- R1 12 | R2 17 | R3 9 | R4 18 | R5 3
-- =====================================================

-- R1 mine: COUNT(o.fund)   (concept)
-- why: counts order rows (6, 5), not different funds (3, 2)
SELECT f.region,
       COUNT(DISTINCT o.fund) AS n_funds,
       COUNT(o.order_id)      AS n_orders,
       SUM(o.amount)          AS total_amount
FROM rs_orders AS o
INNER JOIN rs_funds AS f
    ON f.fund = o.fund
GROUP BY f.region
ORDER BY f.region;

-- R2 mine: o.order_date > '2026-11-01'   (boundary)
-- correct: >= '2026-11-01'; > misses orders placed on Nov 1

-- R3a mine: 4 values per row, D3 n_rows = 0, extra row D7   (concept)
-- correct: D1 2 2 1 50 | D2 1 1 1 30 | D3 1 0 0 NULL
-- why: D3 is still one row; D7 is only in the right table
-- R3b mine: D1,D1   (slip) -> D1,1

-- R4 (3): G5 has no orders, so order_date is NULL and the test is unknown
--         G6 has only a November order, so the test is false

-- R5 mine: AVG() inside ON   (concept, error)
-- why: ON and WHERE check one row at a time; the average needs a subquery
SELECT o.order_id, f.fund_name, o.amount
FROM rs_orders AS o
INNER JOIN rs_funds AS f
    ON f.fund = o.fund
WHERE f.region = 'US'
  AND o.amount > (SELECT AVG(amount)
                  FROM rs_orders
                  WHERE fund IN (SELECT fund
                                 FROM rs_funds
                                 WHERE region = 'US'))
ORDER BY o.amount DESC;

-- =====================================================

-- PRACTICE (2026-12-25)
-- Practice 1: in which company-years did a USD company earn more
-- net income than the average USD company-year?
--USD Company
SELECT company
FROM companies 
WHERE currency  ='USD';

--avg usd : 

SELECT AVG(value)
FROM financials_clean 
WHERE company IN (SELECT company
					FROM companies 
					WHERE currency ='USD')
	AND line_item ='net_income';

-- Final: company-years above the USD average (7 rows)
SELECT company , fiscal_year , value
FROM financials_clean 
WHERE line_item ='net_income'
	AND company IN (SELECT company
					FROM companies 
					WHERE currency  ='USD')
	AND value > (SELECT AVG(value)
				FROM financials_clean 
				WHERE company IN (SELECT company
									FROM companies 
									WHERE currency ='USD')
				AND line_item ='net_income')
ORDER BY value DESC;


--Count version: 
--Expectation : 3 USD companies, 5 years. Therefore : 15
SELECT count(value)
FROM financials_clean 
WHERE company IN (SELECT company
					FROM companies 
					WHERE currency ='USD')
	AND line_item ='net_income';


-- Practice 2: for each sector, how many companies, and how many
-- company-years with net income above 10 bn? (all sectors, 0 if none)

-- Check: count per company (CNQ 2, INTC 1, JPM 5, NVDA 2, RBC 5 = 15)
SELECT company, COUNT(fiscal_year) AS n_years_above_10bn
FROM financials_clean
WHERE value > 10e9
  AND line_item = 'net_income'
GROUP BY company
ORDER BY company ASC;

-- mine: GROUP BY c.sector, c.company
-- why:  one bucket per company, so Banks and IT appeared twice
-- mine: FROM financials_clean, with the filters in WHERE
-- why:  looked right at 10e9, but at 30e9 Energy vanished
--       and Banks and IT showed 1 company instead of 2

-- Final: line_item and value both in ON, so a company with no match stays, with 0
-- Result: Banks 2 | 10, Energy 1 | 2, IT 2 | 3
-- At 30e9: Banks 2 | 5, Energy 1 | 0, IT 2 | 1
SELECT c.sector,
       COUNT(DISTINCT c.company) AS n_companies,
       COUNT(f.fiscal_year)      AS n_years_above_10bn
FROM companies AS c
LEFT JOIN financials_clean AS f
    ON  f.company = c.company
    AND f.value > 10e9
    AND f.line_item = 'net_income'
GROUP BY c.sector
ORDER BY c.sector ASC;



-- =====================================================
-- RETEST 2 (2026-12-25): joins and subqueries
-- Closed book: no AI, no notes, no scrolling up
-- Time limit: 20 minutes | Pass mark: 80/100
-- Start time: 12:40
-- End time:12:59
-- =====================================================

-- SETUP: select from here to "END OF RETEST 2 SETUP", then Alt + X
-- All data is made up.
DROP TABLE IF EXISTS r2_portfolios;
CREATE TABLE r2_portfolios (portfolio TEXT, desk TEXT, currency TEXT);
INSERT INTO r2_portfolios VALUES
('P1','Equity','CAD'),
('P2','Equity','USD'),
('P3','Income','CAD'),
('P4','Income','USD'),
('P5','Balanced','CAD'),
('P6','Balanced','USD'),
('P7','Equity','CAD');

DROP TABLE IF EXISTS r2_trades;
CREATE TABLE r2_trades (trade_id INTEGER, portfolio TEXT, quantity INTEGER, commission REAL);
INSERT INTO r2_trades VALUES
(1,'P1',1500,40),
(2,'P1',1000,25),
(3,'P1',300,10),
(4,'P2',2000,90),
(5,'P2',800,30),
(6,'P2',1200,60),
(7,'P3',500,20),
(8,'P3',900,15),
(9,'P4',400,50),
(10,'P4',950,35),
(11,'P5',2500,45);

-- Setup check, expect: 7 | 11
SELECT (SELECT COUNT(*) FROM r2_portfolios) AS portfolios,
       (SELECT COUNT(*) FROM r2_trades)     AS trades;
-- ============= END OF RETEST 2 SETUP =================


-- =====================================================
-- S1 (35 points) WRITE  | tables: r2_portfolios, r2_trades
-- Question: For each desk, how many portfolios does it have, and how
--           many trades of 1,000 shares or more did they make?
--           (shares = the quantity column)
-- Columns:  desk,
--           n_portfolios   (number of portfolios on the desk),
--           n_large_trades (number of individual trades, not shares)
-- Keep:     all desks and all their portfolios, with or without
--           trades; show 0 if a desk made no large trades
-- Sort:     desk A to Z
-- Expect:   3 rows
-- =====================================================

-----1000 shares or more per portfolio 
SELECT	portfolio , quantity 
FROM r2_trades 
WHERE quantity >=1000
ORDER BY portfolio ASC;

-----1000 shares or more per portfolio COUNT
SELECT	portfolio , count(quantity )
FROM r2_trades 
WHERE quantity >=1000
GROUP BY portfolio 
ORDER BY portfolio ASC;

---portfolio in each desk. 
SELECT	desk ,portfolio 
FROM r2_portfolios 
ORDER BY desk ASC;

---portfolio in each desk. COUNT
SELECT	desk ,COUNT(portfolio)
FROM r2_portfolios 
GROUP BY desk 
ORDER BY desk ASC;

--Final
SELECT p.desk, COUNT(p.portfolio) AS n_portfolios, COUNT(t.quantity) AS n_large_trades
FROM	r2_portfolios AS p
LEFT JOIN r2_trades AS t
	ON	p.portfolio =t.portfolio 
	AND t.quantity >=1000
GROUP BY desk 
ORDER BY desk ASC;

-- =====================================================
-- S2 (25 points) PREDICT, before running anything
-- These tables are not in practice.db. Work from what you see.
--
-- teams         tickets
-- team          ticket_id | team | hours
-- ----          --------- | ---- | -----
-- T1            1         | T1   | 4
-- T2            2         | T1   | NULL
-- T3            3         | T1   | 6
--               4         | T2   | NULL
--               5         | T8   | 3
--
--   SELECT a.team,
--          COUNT(*)           AS n_rows,
--          COUNT(k.ticket_id) AS n_tickets,
--          COUNT(k.hours)     AS n_hours,
--          SUM(k.hours)       AS total_hours
--   FROM teams AS a
--   LEFT JOIN tickets AS k
--       ON k.team = a.team
--   GROUP BY a.team
--   ORDER BY a.team;
--
-- S2a (10 points): write the joined rows, before GROUP BY.
--                  3 values per row: team, ticket_id, hours
-- S2b (15 points): write the output of the query, in order.
--                  5 values per row
-- =====================================================
-- S2a:
/*
 * team, ticket_id, hours
 * T1,1,4
 * T1,2,NULL
 * T1,3,6
 * T2,4,NULL
 * T3,NULL,NULL
 */


-- S2b:
/*
 * team, n_rows, n_tickets,n_hours,total_hours
 * T1,3,3,2,10
 * T2,1,1,0,NULL
 * T3,1,0,0,NULL
 */



-- =====================================================
-- S3 (40 points) WRITE  | tables: r2_trades, r2_portfolios
-- Question: Which trades in USD portfolios had a commission above
--           the average commission of trades in USD portfolios?
--           (average = per trade, not per portfolio)
-- Columns:  trade_id, portfolio, desk, commission
-- Keep:     only trades in USD portfolios that are above that average
-- Sort:     commission highest first
-- Expect:   2 rows
--
-- S3a (6 points): before running, how many trades go into that
--                 average? Write the number.
-- S3b (34 points): write the query.
-- =====================================================
-- S3a number (before running):
/*
 * There are 3 portfolios that as in USD currency : P2, P4, P6. 
 * P2 has has 3 trades so their commission is : 90,30,60
 * P4 has one trade with 50 as commission. 
 * P6 has 0 trade with null as commission. so in avg it will be ignored. 
 * avg will be : 57.5
 * therefore we need to see the commission that is more than 57.5 which are P2 (trade id 4 : 90, trade id 6:60) p4 trade id 9 has 50 commission so since we need to keep the trades that are more than avg usd committion, p4 trade is 9 will also not show, and no p6 since no trade. 
 */
-- S3b query:

--USD portfolios

SELECT	portfolio 
FROM	r2_portfolios 
WHERE currency ='USD';

--Average commission. 
SELECT	trade_id , portfolio , commission 
FROM r2_trades 
WHERE	portfolio IN 	(SELECT	portfolio 
						FROM	r2_portfolios 
						WHERE currency ='USD')	
	AND commission > (	SELECT AVG(commission) 
						FROM r2_trades
						WHERE portfolio IN (SELECT	portfolio 
											FROM	r2_portfolios 
											WHERE currency ='USD'))
ORDER BY portfolio ASC;

--final 
SELECT	t.trade_id , p.portfolio , p.desk, t.commission
FROM r2_portfolios AS p
LEFT JOIN r2_trades AS t
	ON 	p.portfolio =t.portfolio 
WHERE	p.portfolio IN 	(SELECT	portfolio 
						FROM	r2_portfolios 
						WHERE currency ='USD')	
	AND t.commission > (	SELECT AVG(commission) 
						FROM r2_trades
						WHERE portfolio IN (SELECT	portfolio 
											FROM	r2_portfolios 
											WHERE currency ='USD'))
ORDER BY p.portfolio ASC;


-- ================ END OF RETEST 2 ====================

-- =====================================================
-- RETEST 2 MARKING (2026-12-25): 77/100, 19 min, not passed
-- S1 22 | S2 25 | S3a 0 | S3b 30
-- Closed: LEFT JOIN prediction, subquery with its own filter
-- Open:   COUNT(DISTINCT ...) after a join
-- =====================================================

-- S1 mine: COUNT(p.portfolio)   (concept)
-- why: P1 and P2 repeat once per trade, so Equity showed 5, not 3
SELECT p.desk,
       COUNT(DISTINCT p.portfolio) AS n_portfolios,
       COUNT(t.trade_id)           AS n_large_trades
FROM r2_portfolios AS p
LEFT JOIN r2_trades AS t
    ON  t.portfolio = p.portfolio
    AND t.quantity >= 1000
GROUP BY p.desk
ORDER BY p.desk;                   -- Balanced 2|1, Equity 3|4, Income 2|0

-- S3a mine: an average (57.5) from 4 trades   (slip)
-- correct: 5 trades (4, 5, 6, 9, 10); average 53

-- S3b mine: ORDER BY p.portfolio ASC   (slip)
-- correct: ORDER BY t.commission DESC


-- =====================================================
-- FINAL CHECK (2026-12-25): counting after a join
-- Closed book: no AI, no notes, no scrolling up
-- Time limit: 10 minutes | Pass: every value in the output is right
-- Start time:14:18
-- End time:14:23
-- =====================================================

-- SETUP: select from here to "END OF FINAL CHECK SETUP", then Alt + X
-- All data is made up.
DROP TABLE IF EXISTS fc_clients;
CREATE TABLE fc_clients (client TEXT, branch TEXT);
INSERT INTO fc_clients VALUES
('C1','Calgary'),
('C2','Calgary'),
('C3','Montreal'),
('C4','Toronto'),
('C5','Toronto'),
('C6','Toronto');

DROP TABLE IF EXISTS fc_trades;
CREATE TABLE fc_trades (trade_id INTEGER, client TEXT, ticker TEXT);
INSERT INTO fc_trades VALUES
(1,'C1','RY'),
(2,'C1','RY'),
(3,'C2','TD'),
(4,'C2','RY'),
(5,'C4','SHOP'),
(6,'C4','SHOP'),
(7,'C5','RY'),
(8,'C5','TD'),
(9,'C5','SHOP');

-- Setup check, expect: 6 | 9
SELECT (SELECT COUNT(*) FROM fc_clients) AS clients,
       (SELECT COUNT(*) FROM fc_trades)  AS trades;
-- ============ END OF FINAL CHECK SETUP ===============


-- =====================================================
-- F1 WRITE  | tables: fc_clients, fc_trades
-- Question: For each branch, how many clients does it have, how many
--           trades did they make, and how many securities did they
--           trade?
-- Columns:  branch,
--           n_clients    (number of clients at the branch),
--           n_trades     (number of individual trades),
--           n_securities (number of securities traded, not trades)
-- Keep:     all branches and all their clients, with or without
--           trades; show 0 if there were none
-- Sort:     branch A to Z
-- Expect:   3 rows
-- =====================================================
-- F1 query:
--count of clients per branch : 
SELECT branch, COUNT(client )
FROM fc_clients
GROUP BY branch ; 

--no of trades per client 
SELECT c.branch , count(DISTINCT c.client) , count(t.trade_id ), COUNT(DISTINCT t.ticker)
FROM	fc_clients AS c
LEFT JOIN fc_trades AS t
	ON c.client =t.client 
GROUP BY c.branch 
ORDER BY c.branch ASC;


-- F1 output (after running), one line per row:
/*
 * Calgary	2	4	2
 * Montreal	1	0	0
 * Toronto	3	5	3
 */


-- ================ END OF FINAL CHECK =================

-- =====================================================
-- FINAL CHECK MARKING (2026-12-25): passed, 5 min, all 9 values right
-- Task 9 closed
-- =====================================================
-- F1 mine: no column names   (slip)
-- correct: AS n_clients, AS n_trades, AS n_securities




