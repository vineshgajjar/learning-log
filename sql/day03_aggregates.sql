/* practice.db quick reference
financials_clean: company, fiscal_year, period_end, period_type, line_item, value, source, filed_date
companies:        company, name, ticker, sec_number, sector, industry, country, currency, accounting_standard
tieout:           company, fiscal_year, line_item, report_value, report_unit, report_name, report_page, statement_line, note

company codes:  RBC, JPM, CNQ, NVDA, INTC
line_item codes: revenue, net_income, total_assets, total_equity, cash_from_operations
fiscal_year:    2021-2025   (5 x 5 x 5 = 125 rows)
currency:       RBC, CNQ = CAD | JPM, NVDA, INTC = USD
value:          full units (dollars), so divide by 1e9 for billions
*/






-- A1: shape check
-- Prediction: ...
--total rows in financials_clean : 125
--number of distinct companies : 5
--number of distinct line items : i think there are 5 line items. it has been days since i last did this with you, so i dont remember the number of line items. i tried clicking financial clean, and the header line item, but i didnt get the dropdown. maybe i need to go to financials clean and click something other than line item. ?
--number of distinct fiscal years ; 5 - we know it is 5 years.

--A2

--syntax:

SELECT  ROUND(MIN(value)/1e9,1) AS min_revenuebn,
	    ROUND(MAX(value)/1e9,1) AS max_revenuebn,	
		ROUND(SUM(value)/1e9,1) AS sum_revenuebn,
		ROUND(AVG(value)/1e9,1) AS avg_revenuebn
FROM financials_clean ;
WHERE line_item = 'revenue'
	AND company ='NVDA';
LIMIT 1
OFFSET 1

/*Answer 1 : line_item is the name of the column so it doesnt go in single inverted commas. the brackets will have the value and not line item since value is what we convert to billions. and so it will have the value and not the column name line_item
 *Answer 2 : Min will be FY2021 with 16.7 bn, max will be fy2025 with 130.5 bn
 *Answer 3 : if forget line_item = 'revenue' then it will consider min and max and sum and evg from all the datapoints of nvda, ie, revenue, net income, cash from ops, total assets and total equity etc. so we will get a wrong output. 
*Answer 4 : so only 2 years have been more than the avg of 52.4 bn which is 2024 and 2025. Threfore, the latest 2 years actially skew the average a lot. Therefore we may use median or maybe some other statistical metric.
 * */



--Q3
SELECT company , fiscal_year , line_item , Round(MIN(value)/1e9,1) AS min_valuebn
FROM financials_clean ;


--Prediction : of the 5 line items, only one can be negative which is cash from operations. 

--Q3 revised answer
SELECT company , fiscal_year , line_item , Round((value)/1e9,1) AS valuebn
FROM financials_clean 
ORDER BY value ASC 
LIMIT 1;


SELECT filed_date FROM financials_clean LIMIT 5;


SELECT company , fiscal_year , period_end AS earliest_filing
FROM financials_clean 
ORDER BY earliest_filing ASC 
Limit 1;

SELECT company , fiscal_year , period_end AS latest_filing
FROM financials_clean 
ORDER BY latest_filing DESC
Limit 1;

--A3 again : 
SELECT MIN(filed_date) as earliest_filing,
		MAX(filed_date) AS latest_filing
FROM financials_clean ;


--Answer3: 
-3. Count the tie. Write one query, using COUNT and WHERE, that counts how many rows have period_end = '2025-12-31'. Predict first: name the companies and give the number.

SELECT company , period_end 
FROM financials_clean 
WHERE period_end = '2025-12-31';


--Answer 2 from LLM:
SELECT DISTINCT company, period_end
FROM financials_clean
WHERE company = 'NVDA';



--A5 OR
SELECT COUNT(*) AS n_rows
FROM financials_clean 
WHERE company = 'JPM' OR line_item ='net_income';


--A5 AND
SELECT COUNT(*) AS n_rows
FROM financials_clean 
WHERE company = 'JPM' AND line_item ='net_income';

--A5 AND Manager's Question
SELECT ROUND(SUM(value)/1e9,1) AS total_ni_bn
FROM financials_clean 
WHERE company = 'JPM' AND line_item = 'net_income';

--A6.1
SELECT 	COUNT(*) AS total_rows,
		COUNT(value) AS rows_with_values,
		COUNT(*) - COUNT(value) AS missing_values
FROM financials_clean ;

--A6.2 tieout table
SELECT 	COUNT (*) AS total_rows,
		COUNT(note) AS rows_with_note,
		COUNT(*) - COUNT(note) AS missing_notes
FROM tieout ;



---PART B-----

--B1.1 Example
SELECT company,
       COUNT(*)                 AS n_years,
       ROUND(SUM(value)/1e9, 1) AS total_ni_bn
FROM financials_clean
WHERE line_item = 'net_income'
GROUP BY company
ORDER BY total_ni_bn DESC;

--B1.2 MY TURN
SELECT 	company ,
		COUNT(*) AS n_years,
		ROUND(AVG(value)/1e9,1) AS avg_assets_bn
FROM financials_clean 
WHERE line_item ='total_assets'
GROUP BY company 
ORDER BY avg_assets_bn DESC;


--B2.1 Example:
SELECT line_item,
       COUNT(*)                AS n_rows,
       COUNT(DISTINCT company) AS n_companies,
       MIN(fiscal_year)        AS first_year,
       MAX(fiscal_year)        AS last_year
FROM financials_clean
GROUP BY line_item;


--B2.2 MY TURN
SELECT 	fiscal_year ,
		ROUND(MIN(value)/1e9,1) AS min_ni_bn,
		ROUND(MAX(value)/1e9,1) AS max_ni_bn
FROM financials_clean 
WHERE line_item = 'net_income'
GROUP BY fiscal_year 
ORDER BY fiscal_year ASC ;



--B3 MY Turn
SELECT company , fiscal_year, ROUND(VALUE/1e9,1) AS ni_bn
FROM financials_clean 
WHERE line_item ='net_income' and value<0
ORDER BY fiscal_year DESC;

--C1
SELECT company, COUNT(*) AS n_rows
FROM financials_clean
WHERE company = 'JPM'
GROUP BY company;

SELECT company, line_item, COUNT(*) AS n_rows
FROM financials_clean
WHERE company = 'JPM'
GROUP BY company, line_item;


--C1 MY TURN
SELECT	company,		
		line_item ,
		ROUND(AVG(value)/1e9,1) AS avg_bn
FROM financials_clean 
GROUP BY company , line_item 
ORDER BY company ASC, line_item ASC;



--TASK 3 - TIMED PRACTCE

--Q1
SELECT	ROUND(SUM(VALUE)/1E9,1) AS total_ni_bn , 
		ROUND(AVG(VALUE)/1E9,1)	AS avg_ni_bn		
FROM financials_clean 
WHERE company = 'RBC'
	AND line_item ='net_income';


--Q2

--Q2 prediction : There should be 5 rows one for each company.column 1 : 5 rows of 1 company, column 2 should have 5 rows that says 5. since the count should do the total count of years for each years company. 2021,2022,2023,2024,2025
--and column 3 should have max cfo value of each company.


SELECT 	company , 
		COUNT(fiscal_year) AS n_years,  
		ROUND(MAX(value)/1e9,1) AS max_cfo_bn
FROM financials_clean 
WHERE line_item ='cash_from_operations'
GROUP BY fiscal_year;


-- Q2 corrected (original attempt grouped by fiscal_year: wrong, JPM and NVDA repeated)
--Prediction : 5 rows, each company once, JPM on top
SELECT 	company, 
		COUNT(fiscal_year ) AS n_years,
		ROUND(MAX(value)/1e9,1) AS max_cfo_bn
FROM financials_clean 
WHERE line_item = 'cash_from_operations'
GROUP BY company 
ORDER BY max_cfo_bn DESC;



--Q3:
--Q3 prediction : two columns : fiscal year and revenue_bn ; since we have limit 2, there will be only 2 rows. and order is desc. so it will be from highest to lowest order.and due to offset it will be second highest and third highest. row 1 : 2024 60.9 , row 2: 2023 : 27.0

--now running the syntax : 

SELECT fiscal_year, ROUND(value/1e9, 1) AS revenue_bn
FROM financials_clean
WHERE company = 'NVDA' AND line_item = 'revenue'
ORDER BY value DESC
LIMIT 2 OFFSET 1;



--Q4: 
--Bugs : 
--Bug 1) Group by should be years, since we are squashing all the years revenue into one math aggregate which is sum
--Bug 2) OR company ='INTC' should not be there. We want the total revenue for all companies. With this syntax, it will check that it should ve revenue or intc. so it might total up all line items of intc, and all revenue line item of all companies. 
-- Correction: GROUP BY company was right. The real bug 1 was the bare fiscal_year column (fixed with MIN/MAX).

SELECT 	company , 
		MIN(fiscal_year) AS min_fy,
		MAX(fiscal_year) AS max_fy,
		ROUND(SUM(value)/1e9,1) AS total_rev_bn
FROM financials_clean 
WHERE line_item ='revenue'
GROUP BY company;


--Q5
--Q5 Prediction:
--So the data structure would be two columns : column 1 as line item, and column 2 as the count. So 5 line items meaning 5 rows.  and n is how many times that line item is repeating. for example, how many times is revenue repeating - it should be 25 times since the 5 companies have one revenue per year so 5 companies 5 years means 25 times revenue mentioned, same with other line items. But, the where>=2024 means that only 2 years. so only 10 mentions of each line item. so n will be 10. 

SELECT line_item, COUNT(*) AS n
FROM financials_clean
WHERE fiscal_year >= 2024
GROUP BY line_item;



--Q6
--a : count(*) shows all the counts. count (value) shows the cells that have the values in it. therefore a subtraction would mean all - the cells that have the value , which results into the cells without value. 
--b : So net income of 2022 doesnt include the net income of 2021. etc etc. it is for the year. however, most of the items on the balance sheet are already aggregate. so usually, for balance sheet items, people usually either take average of the current and preceding year. or the latest year values only. for everything : ratio calculations, etc etc. 



/* ============================================
   Retest 2 of 2: choosing the GROUP BY column (2026-12-01)
   ============================================ */
-- Expected rows: 5 rows one for each company. 4 columns : company, best_ni_bn, worst_ni_bn, and years

SELECT	company ,
		ROUND(MAX(value)/1e9,1) AS best_ni_bn,
		ROUND(MIN(value)/1e9,1) AS worst_ni_bn,
		COUNT(fiscal_year) AS years
FROM financials_clean 
WHERE line_item ='net_income'
GROUP BY company
ORDER BY MAX(value) DESC; -- safer: sorts on the full value (rule 30)

-- ORDER BY best_ni_bn DESC;   -- works, but sorts on the rounded value (ties possible)




