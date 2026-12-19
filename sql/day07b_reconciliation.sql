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

