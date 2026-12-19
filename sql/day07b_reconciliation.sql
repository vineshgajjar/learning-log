-- Task 7b setup: mini reconciliation
-- Run the whole file as a script (Alt + X) on practice.db. Safe to re-run.
-- All funds, quantities and prices are made up.
--
-- mini_ours / mini_custodian          small tables for the worked examples
-- our_positions / custodian_positions the two practice files
--
-- One row = one ticker held in one fund. Key = fund + ticker.
-- Our prices have 4 decimals; the custodian rounds to 2.


-- ---------- Worked-example tables ----------

DROP TABLE IF EXISTS mini_ours;
CREATE TABLE mini_ours (
    fund     TEXT,
    ticker   TEXT,
    quantity INTEGER,
    price    REAL
);
INSERT INTO mini_ours VALUES
('A', 'RY',   100, 150.0049),
('A', 'SHOP',  50, 120.0021),
('A', 'TD',   200,  80.0012),
('B', 'ENB',  400,  55.1033),
('B', 'RY',   300, 150.0049);

DROP TABLE IF EXISTS mini_custodian;
CREATE TABLE mini_custodian (
    fund     TEXT,
    ticker   TEXT,
    quantity INTEGER,
    price    REAL
);
INSERT INTO mini_custodian VALUES
('A', 'RY',   100, 150.00),
('A', 'SHOP',  50, 118.00),
('A', 'TD',   250,  80.00),
('B', 'CNQ',   75,  45.20),
('B', 'RY',   300, 150.00);


-- ---------- Practice file 1: our positions ----------

DROP TABLE IF EXISTS our_positions;
CREATE TABLE our_positions (
    fund     TEXT,
    ticker   TEXT,
    quantity INTEGER,
    price    REAL
);
INSERT INTO our_positions VALUES
('BALANCED', 'AAPL',   1200,  248.1312),
('BALANCED', 'BCE',    5400,   33.4163),
('BALANCED', 'BMO',    2100,  171.2285),
('BALANCED', 'BRK.B',   350,  502.6641),
('BALANCED', 'CNQ',    8200,   45.8817),
('BALANCED', 'CNR',    1750,  138.9073),
('BALANCED', 'ENB',    6300,   65.3724),
('BALANCED', 'JPM',     900,  301.4458),
('BALANCED', 'MSFT',    640,  478.9136),
('BALANCED', 'RY',     3100,  212.3476),
('BALANCED', 'TD',     4200,  118.6627),
('BALANCED', 'XIU',   15000,   46.2048),
('GROWTH',   'AAPL',   3500,  248.1312),
('GROWTH',   'CNQ',    4100,   45.8817),
('GROWTH',   'CNR',    2300,  138.9073),
('GROWTH',   'JPM',    1100,  301.4458),
('GROWTH',   'MSFT',   1850,  478.9136),
('GROWTH',   'NVDA',    560, 1762.2910),
('GROWTH',   'RY',     1250,  212.3476),
('GROWTH',   'SHOP',   2750,  161.0839),
('GROWTH',   'TD',     1900,  118.6627),
('GROWTH',   'TRP',    1600,   74.9152),
('GROWTH',   'XIU',    8000,   46.2048),
('INCOME',   'BCE',   12500,   33.4163),
('INCOME',   'BMO',    3900,  171.2285),
('INCOME',   'CNQ',    6700,   45.8817),
('INCOME',   'CNR',    1400,  138.9073),
('INCOME',   'ENB',   14200,   65.3724),
('INCOME',   'JPM',    2600,  301.4458),
('INCOME',   'RY',     5200,  212.3476),
('INCOME',   'TD',     7300,  118.6627),
('INCOME',   'TRP',    9800,   74.9152),
('INCOME',   'XIU',   10500,   46.2048);


-- ---------- Practice file 2: custodian statement ----------

DROP TABLE IF EXISTS custodian_positions;
CREATE TABLE custodian_positions (
    fund     TEXT,
    ticker   TEXT,
    quantity INTEGER,
    price    REAL
);
INSERT INTO custodian_positions VALUES
('INCOME',   'JPM',    2600,  301.45),
('GROWTH',   'XIU',    8000,   46.20),
('BALANCED', 'CNR',    1750,  138.91),
('GROWTH',   'AAPL',   3500,  248.13),
('INCOME',   'TRP',    9800,   74.95),
('BALANCED', 'TD',     4200,  118.66),
('INCOME',   'BCE',   12500,   33.42),
('GROWTH',   'RY',     1520,  212.35),
('BALANCED', 'AAPL',   1200,  248.13),
('GROWTH',   'ENB',    2200,   63.87),
('INCOME',   'CNQ',    6700,   45.88),
('BALANCED', 'BRK-B',   350,  502.66),
('GROWTH',   'MSFT',   1850,  478.91),
('BALANCED', 'XIU',   15000,   46.20),
('INCOME',   'TD',     7300,  118.66),
('GROWTH',   'NVDA',   5600,  176.23),
('BALANCED', 'BMO',    2100,  171.23),
('INCOME',   'ENB',   14200,   63.87),
('GROWTH',   'CNR',    2300,  138.91),
('BALANCED', 'RY',     3100,  212.35),
('INCOME',   'XIU',   10505,   46.20),
('BALANCED', 'MSFT',    640,  478.91),
('GROWTH',   'SHOP',   2750,  161.08),
('INCOME',   'BMO',    3600,  171.23),
('BALANCED', 'TRP',    1600,   74.95),
('GROWTH',   'CNQ',    4100,   45.88),
('BALANCED', 'JPM',     900,  301.45),
('INCOME',   'RY',     5200,  212.35),
('BALANCED', 'CNQ',    8200,   45.88),
('GROWTH',   'TD',     1900,  118.66),
('BALANCED', 'ENB',    6300,   63.87),
('GROWTH',   'JPM',    1100,  301.45),
('BALANCED', 'BCE',    5400,   33.42);


-- ---------- Setup check: expect 5 | 5 | 33 | 33 ----------

SELECT (SELECT COUNT(*) FROM mini_ours)           AS mini_ours_rows,
       (SELECT COUNT(*) FROM mini_custodian)      AS mini_custodian_rows,
       (SELECT COUNT(*) FROM our_positions)       AS our_rows,
       (SELECT COUNT(*) FROM custodian_positions) AS custodian_rows;


--Exercise 1:

SELECT 	o.fund ,
		o.ticker ,
		o.quantity AS our_qty,
		c.quantity AS cust_qty,
		o.quantity -c.quantity AS qty_diff,
		o.price AS our_price,
		c.price AS cust_price,
		o.price -c.price AS price_diff
FROM		our_positions AS o
INNER JOIN	custodian_positions AS c
	ON o.fund =c.fund 
	AND o.ticker =c.ticker 
WHERE ABS(o.price - c.price) > 0.01
   OR o.quantity <> c.quantity
ORDER BY o.fund ASC, o.ticker ASC;

/*
 * Total rows before filter : 30. if only qty filter: 4, if only price filter 4. so total 8 or less if there is a common row that has a difference between both.
 * Qty only breaks : 4
 * Price only breaks :4
 * Rows with both :8 or less if there is a common row that has a difference between both.
 */

-- MARKING Exercise 1: 16/18
-- mine:    qty only 4, price only 4
-- correct: qty only 3, price only 3, both 1 (NVDA), total 7
-- why:     NVDA fails both tests, so it isn't an "only" row in either group


--Exercise 2:	
--Q2a:

SELECT	o.fund AS our_fund,
		o.ticker AS our_ticker,
		o.quantity AS our_qty,
		o.price AS our_price,
		(o.quantity *o.price ) AS our_mkt_val
FROM our_positions AS o
LEFT JOIN	custodian_positions AS c
	ON c.fund =o.fund 
	AND c.ticker =o.ticker 
WHERE c.fund IS null
ORDER BY (o.quantity *o.price ) DESC;

--Q2b:
SELECT	c.fund AS c_fund,
		c.ticker AS c_ticker,
		c.quantity AS c_qty,
		c.price AS c_price,
		(c.quantity *c.price ) AS c_mkt_val
FROM custodian_positions AS c
LEFT JOIN	our_positions AS o
	ON c.fund =o.fund 
	AND c.ticker =o.ticker 
WHERE o.fund IS null
ORDER BY (c.quantity *c.price ) DESC;


-- MARKING Exercise 2: 20/20
-- counts:   expected 3 and 3 (33 - 30), actual 3 and 3
-- remember: IS NULL tests the LEFT JOIN table, because only its columns
--           become NULL when there is no match


--Exercise 3:

SELECT 	COALESCE(o.fund,c.fund) AS fund,
		COALESCE(o.ticker ,c.ticker ) AS ticker,
		o.quantity AS our_qty,
		c.quantity AS c_qty,
		o.price AS our_price,
		c.price AS c_price,
		CASE 
			WHEN (c.fund IS NULL OR c.ticker IS NULL) THEN 	'Missing at custodian'
			WHEN (o.fund IS NULL OR o.ticker IS NULL) THEN  'Missing in our file'
			WHEN (ABS (o.quantity - c.quantity)>0.01 AND ABS(o.price-c.price)>0.01) THEN 'Quantity and price'
			WHEN (ABS (o.quantity-c.quantity)>0.01) THEN 'Quantity'
			WHEN (ABS(o.price-c.price)>0.01) THEN 'Price'
			ELSE 'Matched'
		END AS break_type
FROM	our_positions AS o
FULL JOIN	custodian_positions AS c
	ON o.fund =c.fund 
	AND o.ticker =c.ticker 
WHERE c.ticker IS NULL
   OR o.ticker IS NULL
   OR o.quantity <> c.quantity
   OR ABS(o.price - c.price) > 0.01
ORDER BY break_type, fund, ticker;


-- MARKING Exercise 3: 13/20 (first attempt), corrected version above
-- mine:    LEFT JOIN custodian_positions AS c   -> 10 rows
-- correct: FULL JOIN custodian_positions AS c   -> 13 rows
-- why:     LEFT JOIN drops positions that exist only in the custodian's file
-- check:   7 + 3 + 3 = 13 breaks from Exercises 1 and 2
-- also:    sort by the alias (break_type), not by a second copy of the CASE

--Data for Timed Practice:

-- ---------- Timed practice setup ----------

DROP TABLE IF EXISTS test_ours;
CREATE TABLE test_ours (
    account  TEXT,
    ticker   TEXT,
    quantity INTEGER,
    price    REAL
);
INSERT INTO test_ours VALUES
('1001', 'BNS',  1500,  78.2046),
('1001', 'CP',    900, 112.3371),
('1001', 'ENB',  4000,  65.3724),
('1001', 'FTS',  2200,  68.9145),
('1001', 'SU',   3000,  58.4416),
('1001', 'T',    5000,  22.6139),
('2002', 'BNS',  2600,  78.2046),
('2002', 'CP',   1200, 112.3371),
('2002', 'MFC',  4500,  47.1828),
('2002', 'NA',    800, 139.5562),
('2002', 'SU',   2400,  58.4416),
('2002', 'XIC',  6000,  48.3317),
('3003', 'ENB',  3500,  65.3724),
('3003', 'FTS',  1800,  68.9145),
('3003', 'L',     500,  20.20),
('3003', 'MFC',  7000,  47.1828),
('3003', 'NA',    650, 139.5562),
('3003', 'T',    3200,  22.6139),
('3003', 'XIC',  9000,  48.3317);

DROP TABLE IF EXISTS test_custodian;
CREATE TABLE test_custodian (
    account  TEXT,
    ticker   TEXT,
    quantity INTEGER,
    price    REAL
);
INSERT INTO test_custodian VALUES
('3003', 'MFC',  7000,  47.18),
('1001', 'L',    2500,  20.00),
('2002', 'SU',   2400,  58.44),
('3003', 'T',    3203,  22.61),
('1001', 'ENB',  4000,  65.37),
('2002', 'FTS',   300,  68.91),
('2002', 'CP',   1200, 115.90),
('3003', 'XIC',  8100,  48.33),
('1001', 'BNS',  1500,  78.20),
('2002', 'ENB',  1500,  65.37),
('3003', 'L',     500,  20.00),
('2002', 'NA',    801, 139.56),
('1001', 'T',    5000,  22.61),
('3003', 'BNS',   700,  78.20),
('1001', 'SU',   3300,  58.44),
('2002', 'XIC',  6000,  48.33),
('3003', 'ENB',  3500,  65.37),
('2002', 'BNS',  2600,  78.20),
('1001', 'FTS',  2200,  68.91),
('3003', 'FTS',  1800,  68.91),
('2002', 'MFC',  4500,  47.18);

-- Setup check: expect 19 | 21
SELECT (SELECT COUNT(*) FROM test_ours)      AS our_rows,
       (SELECT COUNT(*) FROM test_custodian) AS custodian_rows;

-- =====================================================
-- TASK 7b TIMED PRACTICE (30 min, 100 marks, pass 80)
-- Start time: 14:40
-- =====================================================
-- Tables: test_ours, test_custodian
-- Columns in both: account, ticker, quantity, price
-- One row = one ticker in one account. No duplicates.
-- Market value = quantity * price

-- Q1 (25 marks)
-- Question: For positions in both files, which market values differ
--           by 100 or more, in either direction?
-- Columns:  account, ticker, our market value, custodian market value,
--           difference (ours - custodian)
-- Keep:     only positions in both files, and only those that differ
--           by 100 or more
-- Sort:     difference, lowest first (most negative at the top)
-- Expect:   5 rows

SELECT	COALESCE (o.account ,c.account ) AS account,
		COALESCE (o.ticker, c.ticker ) AS ticker,
		(o.quantity *o.price ) AS our_market_value,
		(c.quantity *c.price ) AS custodian_market_value,
		ABS((o.quantity *o.price )- (c.quantity *c.price )) AS difference
FROM	test_ours AS o
FULL JOIN test_custodian AS c
	ON o.account =c.account 
	AND o.ticker =c.ticker 
WHERE ABS((o.quantity *o.price )- (c.quantity *c.price ))>100
	AND o.quantity IS NOT NULL 
	AND c.quantity IS NOT null
ORDER BY difference ASC;

-- Q2 (20 marks)
-- Question: Which positions does the custodian have that we don't,
--           where the custodian's market value is more than 50,000?
-- Columns:  account, ticker, quantity, price, market value
-- Keep:     only positions missing from our file, and only those
--           worth more than 50,000
-- Sort:     market value, smallest first
-- Expect:   2 rows

SELECT 	c.account , 
		c.ticker ,
		c.quantity ,
		c.price ,
		ABS(c.quantity *c.price) AS market_value
FROM	test_custodian AS c
LEFT JOIN test_ours AS o 
	ON c.account =o.account 
	AND c.ticker =o.ticker 
WHERE ABS(c.quantity *c.price)>50000
	AND ABS(o.quantity *o.price) IS NULL
ORDER BY ABS(c.quantity *c.price) ASC;

-- Q3 (25 marks)
-- Question: What are all the quantity breaks and missing positions,
--           from either side, in one list?
-- Columns:  account, ticker (both always filled in), our quantity,
--           custodian quantity, break type
-- Types:    'Missing at custodian', 'Missing in our file', 'Quantity'
-- Keep:     only breaks, no matched rows. Ignore prices completely.
-- Sort:     account A-Z, then ticker A-Z
-- Expect:   10 rows


SELECT	COALESCE (o.account ,c.account ) AS account,
		COALESCE (o.ticker ,c.ticker ) AS ticker,
		o.quantity AS our_quantity,
		c.quantity AS custodian_quantity,
		CASE 
			WHEN (c.ticker IS NULL OR c.account IS NULL) THEN 'Missing at custodian'
			WHEN (o.ticker IS NULL OR o.account IS NULL) THEN 'Missing in our file'
			WHEN (c.quantity <> o.quantity) THEN 'Quantity'
		ELSE 	'Matched'
		END AS break_type
FROM	test_ours AS o
FULL JOIN 	test_custodian AS c
	ON	o.account =c.account 
	AND o.ticker =c.ticker 
WHERE break_type <> 'Matched'
ORDER BY account ASC, ticker ASC;


-- Q4 (16 marks) PREDICTION: do not run
-- mini_o                        mini_c
-- account | ticker | quantity   account | ticker | quantity
-- A       | ENB    | 100        A       | ENB    | 100
-- A       | RY     | 200        B       | RY     | 80
-- B       | RY     | 50         B       | TD     | 30
/*
SELECT COALESCE(o.account, c.account) AS account,
       COALESCE(o.ticker, c.ticker)   AS ticker,
       o.quantity - c.quantity        AS qty_diff,
       CASE
           WHEN c.ticker IS NULL         THEN 'Missing at custodian'
           WHEN o.quantity <> c.quantity THEN 'Quantity'
           ELSE 'Matched'
       END AS status
FROM mini_o AS o
FULL JOIN mini_c AS c
    ON  c.account = o.account
    AND c.ticker  = o.ticker
ORDER BY account, ticker;
*/
-- Write every output row and every cell, in order.
-- Write NULL where a cell is NULL.
-- account | ticker | qty_diff | status

/*
 * A,ENB,0,Matched
 * A,RY,NULL,Quantity
 * B,RY,-30,Quantity
 * B,TD,NULL,Quantity
 * 
 */

-- Q5 (14 marks) FIND THE BUGS: do not run
-- Goal: list every position in our file that the custodian
--       doesn't have. The query below has 2 bugs.
/*
SELECT o.account, o.ticker, o.quantity
FROM test_ours AS o
LEFT JOIN test_custodian AS c
    ON c.ticker = o.ticker
WHERE o.ticker IS NULL
ORDER BY o.account, o.ticker;
*/
-- For each bug: write the corrected line, and one sentence on
-- why the original gives a wrong answer.
-- Bug 1:
-- Bug 2:

/*
 * Bugs : 
 * 1a) Bug : Where o.ticker is NULL 
 * 1b) Corrected line: WHERE c.ticker is NULL
 * 1c) Why original gives wrong answer : So the original query tried to check the null rows. however, the from is our table, and left join is custodian. so if our table has x, but custodian table doesnt have x, that row will be null. so we need to check null in that custodian side. Here, SQL will check for null rows, and will show that there is not a single null row and wont show error.
 * ON c.ticker = o.ticker
 * AND c.account=c.ticker
 * 2a) Bug : The ON has only one ON match i.e., ticker. Need to add one more which is account. 
 * 2b) Corrected line: Add line under existing ON line. it should be : AND o.account = c.account
 * 
 * 2c) Why original gives wrong answer : So we have repeatedly seen that the two tables should have the names of the common columns matched in the ON line and under it with AND. Otherwise, SQL will try to match the data multiple times, and wherever there is a NULL value might even add a value there, giving duplicaiton / triplicaiton of data. which is wrong. 
 */

-- End time: 15:09

-- =====================================================
-- MARKING: 86/100, passed (29 of 30 min)
-- =====================================================

-- Q1 (15/25) · two slips
-- mine:    ABS(...) AS difference      and      WHERE ABS(...) > 100
-- why:     ABS hides which side has more; > drops L, which differs by exactly 100
SELECT o.account,
       o.ticker,
       o.quantity * o.price AS our_market_value,
       c.quantity * c.price AS custodian_market_value,
       (o.quantity * o.price) - (c.quantity * c.price) AS difference
FROM test_ours AS o
INNER JOIN test_custodian AS c
    ON  o.account = c.account
    AND o.ticker  = c.ticker
WHERE ABS((o.quantity * o.price) - (c.quantity * c.price)) >= 100
ORDER BY difference;                                  -- 5 rows

-- Q2 (20/20)
-- Q3 (25/25)

-- Q4 (14/16) · concept error: NULL in a comparison
-- mine:    A,RY = Quantity               B,TD = Quantity
-- correct: A,RY = Missing at custodian   B,TD = Matched
-- why:     c.ticker IS NULL is checked first; NULL <> 30 is unknown, so B,TD
--          falls to ELSE

-- Q5 (12/14) · concept error in the reason for bug 2
-- mine:    "wherever there is a NULL value might even add a value there"
-- why:     a join never fills NULLs. On ticker alone, our 1001 CP matches the
--          custodian's 2002 CP, so a missing position looks found (0 rows, not 2)

