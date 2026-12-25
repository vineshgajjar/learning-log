# Learning log

Daily notes while learning SQL, Python and Power BI on Canadian and US financial statement data.


## 2026-12-25 · Task 9 · Self-test: joins and subqueries

- **Result:** Self-test 72/100 (2026-12-22), retest 59/100 (2026-12-24), retest 2 77/100 (2026-12-25), none passed. Final check on the one open topic: passed, all values right (2026-12-25).
- **Learned:** `COUNT(DISTINCT ...)` when a value repeats after a join; writing out the joined rows before predicting a result; every right-table filter goes in ON when the answer should show 0; an average inside a filter needs its own subquery.
- **Built:** tests/2026-12-22_tasks6-8.sql (self-test, two retests and a final check with marking, plus practice on real net income data).
- **Broke / fixed:**
  - Counted companies, funds and portfolios without DISTINCT, so each was counted once per row. **Fix:** before every COUNT after a join, ask "can this value repeat?"
  - Predicted 0 rows for an unmatched left row, and kept a key that was only in the right table. **Fix:** write the joined rows first, one left row at a time.
  - Put AVG inside ON and got an error. **Fix:** calculate the average in a subquery with its own filters.
  - Grouped by sector and company, so Banks appeared twice. **Fix:** group only by the words after "for each".
  - Left one filter in WHERE, so Energy vanished instead of showing 0. **Fix:** move it to ON.
- **Resolved:** GROUP BY removes repeats from the output labels, not from the rows inside each group; "never" questions start from the table that lists everyone (open since task 8).
- **Still confused:** nothing on the concepts. Watch: DISTINCT after a join, answering every part, and comparing check queries with the final result.
- **LinkedIn idea:** "My check query said 3. My final query said 5. Both were on my screen, and I didn't compare them."


## 2026-12-22 · Task 8 · Subqueries
- **Result:** Exercises 1–7 done; timed practice 68/100 (Dec 21), retest 78/100 (Dec 22). Subquery in FROM fixed (34/40); one "never" question carries into the task 9 self-test.
- **Learned:** A WHERE subquery runs once and acts like a typed-in value or list, so I build it in 3 steps; the inner query needs its own filters; IN links two tables through the shared key, and showing columns from both needs a JOIN; NOT IN with one NULL in the list returns 0 rows; a subquery in FROM lets me group or filter on a calculated label and aggregate an aggregate; "never" questions test the client, not each order.
- **Built:** sql/day08_subqueries.sql: warm-up, 7 exercises (including a break count by type on the 7b position files), timed practice and retest, each with marking.
- **Broke / fixed:**
  - Exercise 2: `value > 60e9` in the inner WHERE removed every year below 60 bn before the SUM, so only NVDA was left (1 row instead of 3).
    - **Fix:** filter the total with HAVING, not the rows with WHERE.
  - Exercise 4: no price tolerance, 'Quantity and price' below 'Quantity', and the comparison inside ABS (one direction only); the totals came to 36, then 11, before 13.
    - **Fix:** `ABS(a - b) > 0.01`, most specific WHEN first, and check the total against the card.
  - Timed practice Q5: `WHERE ticker NOT IN (Tech)` returned every account, because each one had at least one non-Tech trade.
    - **Fix:** `account NOT IN (accounts that traded Tech)`.
  - Retest Q2: built the list from the orders table, which dropped C7 (no orders) although the card said to include it.
    - **Fix:** FROM the clients table with `client NOT IN (Crypto clients)`; follow the card, or write `-- assuming:`.
- **Resolved:** Linking two tables without a JOIN (IN on the shared key); where a subquery goes (one value or a list in WHERE, a table of calculated rows in FROM).
- **Still confused:** Nothing major. Watch that the card, not my judgement, decides which rows stay.
- **LinkedIn idea:** "Which clients never bought crypto?" Two queries gave different answers: one checked each order, the other checked each client.


## 2026-12-19 · Task 7b · Mini reconciliation

- **Result:** Timed practice 86/100, passed first time (29 of 30 min).
- **Learned:** FULL JOIN keeps unmatched rows from both tables; COALESCE fills in the key from whichever side has it; labelling each break with CASE; a price tolerance so rounding isn't a break; reading breaks in pairs to find the real cause.
- **Built:** day07b_reconciliation.sql (three exercises and a timed practice, with marking). Two made-up position files of 33 rows each: 13 breaks found in one query.
- **Broke / fixed:**
  - Used LEFT JOIN for the full break list and got 10 breaks instead of 13. **Fix:** FULL JOIN, because LEFT JOIN drops positions that exist only in the custodian's file.
  - Sorted by a second copy of the CASE with old labels. **Fix:** sort by the alias.
  - Put ABS in the difference column and lost the sign. **Fix:** ABS goes in WHERE only.
  - Wrote `> 100` for "100 or more" and lost a row. **Fix:** use `>=`, and compare my row count with the expected one.
  - Predicted that `NULL <> 30` is true. **Fix:** it's unknown, so CASE falls to ELSE and labels a missing position "Matched".
- **Resolved:** IS NULL tests the LEFT JOIN table, because only its columns turn NULL; why one mistake can show up as two breaks (BRK.B / BRK-B, or the wrong fund).
- **Still confused:** what a missing ON column does. It doesn't fill NULLs; it matches the wrong rows. Watch: NULL in comparisons, and `>=` vs `>`.
- **LinkedIn idea:** "Two position files, 33 rows each. The totals matched, and 13 breaks were hiding inside."


## 2026-12-17 · Task 7 · Outer joins

- **Result:** Timed practice 44/100, not passed (2026-12-16). Retest 86/100, passed (2026-12-17, 28 of 30 min).
- **Learned:** LEFT JOIN keeps every row of the FROM table; LEFT JOIN + `IS NULL` finds missing data; joining three tables; counting zeros with `COUNT(column)`; choosing ON or WHERE by asking "if a row fails, should it stay or go?"
- **Built:** day07_outer_join.sql (exercises, timed practice and retest with marking, practice on three made-up fund tables). Tie-out coverage: 5 of 125 values checked (4%).
- **Broke / fixed:**
  - Put `financials_clean` in FROM for "every company, none = 0", so each company counted 25 years. **Fix:** FROM is the table whose rows must not get lost.
  - Filtered `c.currency = 'USD'` in ON, which left 10 CAD values with a NULL name. **Fix:** ON attaches, WHERE removes.
  - Put `IS NULL` in ON, so every price turned NULL. **Fix:** the join creates the NULLs, so test for them in WHERE.
  - Left out GROUP BY and got 7 years out of 5. **Fix:** check the result against what's possible.
  - Grouped by the right table's key, so TD merged into NVDA's row. **Fix:** use the FROM table's key in SELECT, GROUP BY and ORDER BY.
  - Predicted NULL for a COUNT again. **Fix:** COUNT of nothing is 0; full marks on this in the retest.
- **Resolved:** why a name can be NULL when every company has one (the row is attached only if every ON condition passes); when INNER and LEFT give the same result.
- **Still confused:** nothing on the concepts. Watch: the right table's key outside ON, and "100 or more" = `>=`.
- **LinkedIn idea:** "My query said 100% of the data was verified. The real figure was 4%: INNER JOIN had dropped the other 120 rows."


## 2026-12-15 · Task 6 · Keys and INNER JOIN

- **Result:** Timed practice 84/100, passed (26 of 30 min). Lost marks on n_companies (counted rows, not companies) and an incomplete "why" for the 25-row join.
- **Learned:** primary and foreign keys; proving a key is unique before joining (check + flip = total); INNER JOIN with table aliases; ON with several columns; GROUP BY a column from the joined table; tie-out with unit conversion (one WHEN per unit, ELSE NULL) and a ±0.5 million rounding tolerance; operator order (× before −).
- **Built:** day06_inner_join.sql (Parts A–C, timed practice with marking). Tie-out of 5 hand-typed report figures against financials_clean: all 5 match.
- **Broke / fixed:**
  - Missing comma after `t.report_value` gave "near ".": syntax error". **Fix:** "SQL error or missing database" is the generic label; the word after "near" shows where SQLite gave up.
  - Converted millions with `10e6`. **Fix:** `10e6` is ten million; one million is `1e6`.
  - `t.report_value * t.report_unit` returned 0 with no error. **Fix:** SQLite treats text in arithmetic as 0; turn the unit word into a number with CASE first.
  - `ELSE 0` in the unit CASE made a typo look like a full-value mismatch. **Fix:** ELSE NULL, so the row reads as "can't compare".
  - `COUNT(f.value CASE WHEN …)` gave "near "CASE"". **Fix:** the CASE is what gets counted: `COUNT(CASE WHEN f.value < 0 THEN 1 END)`.
  - `COUNT(f.company)` after a join gave 10 companies per sector (and 10 / 15 per currency in the test). **Fix:** after a join it counts rows; "how many companies" is `COUNT(DISTINCT f.company)`.
  - `COUNT(DISTINCT f.fiscal_year)` gave 5 instead of 10 company-years. **Fix:** RBC 2021 and JPM 2021 are two rows, not a duplicate; DISTINCT only where the question means "different".
- **Resolved:** why a duplicate key doubles rows with no error (each copy matches); why ON needs every key column (5 tie-out rows → 25 without line_item); INNER JOIN drops rows with no match.
- **Still confused:** nothing on the concepts. Watch: COUNT vs COUNT(DISTINCT) after a join, and typing prediction answers into the SQL file, not only Excel.
- **LinkedIn idea:** "38,762 × 'millions' = 0: SQLite multiplied my annual-report figure by a word and didn't complain."


## 2026-12-12 · Test · Tasks 1–4 retests

- **Result:** Retest 1: 66/100 (2026-12-10). Retest 2: 85/100, passed (2026-12-12). Task 5 done: 61 → 66 → 85.
- **Broke / fixed in retest 1:**
  - Used `COUNT(DISTINCT line_item)` next to an AVG because I'd just practised it. **Fix:** the count beside `AVG(value)` is `COUNT(value)`.
  - Dropped an all-NULL group in a prediction (second time). **Fix:** its rows exist, so it has a bucket; `COUNT(value)` = 0 and HAVING tests it like any other.
  - Wrote "-" for a COUNT. **Fix:** COUNT is always a number; nothing counted = 0.
  - Proved a check by listing counts. **Fix:** flip the condition; check + flip = total groups (0 + 25 = 25).
- **Retest 2:** all four fixed (full marks on the NULL prediction). Lost marks only for missing parts:
  - Didn't write the output rows or the flip's row count (25). **Fix:** when a question asks for a number, write the number; predict it before running.
  - Gave what to run instead of why. **Fix:** a "reason" says why the result isn't proof (a broken check also returns 0 rows; a missing year has no bucket).
- **Learned:** a test question format with a spec card (columns, keep, sort, expected rows) and 2 minutes for questions before the clock.
- **Still confused:** nothing on the concepts. Watch: answering every part, especially "state the number".
- **LinkedIn idea:** "61 → 66 → 85: what changed between my SQL retests wasn't more practice, it was clearer questions and rereading mine."


## 2026-12-09 · Test · Tasks 1–4

- **Result:** 61/100 (pass mark 80, not passed), 47 of 50 minutes. Retest 2026-12-10.
- **Broke / fixed:**
  - `COUNT(fiscal_year)` next to `AVG(value)` said 3 years when AVG used 2. **Fix:** count the same column that's inside the AVG: `COUNT(value)`.
  - Data-quality check with no HAVING returned all 25 pairs. **Fix:** "return only" means a filter; the HAVING is the check.
  - Predicted NULL for a COUNT. **Fix:** COUNT never returns NULL; nothing to count = 0.
  - GROUP BY with no aggregate. **Fix:** no aggregate, no GROUP BY.
  - `AND fiscal_year = 2023 OR fiscal_year = 2025` pulled in every line item for 2025. **Fix:** AND runs before OR; use BETWEEN or IN.
- **Learned:** a 0-row check proves nothing until its flipped version returns the full count (0 + 25 = 25). GROUP BY can't show a pair with no rows; find it one level up with `COUNT(DISTINCT line_item)` per company.
- **Still confused:** nothing on the concepts. Watch: reading and copying slips (swapped labels, cells pasted from Excel).
- **LinkedIn idea:** "My query ran, my test passed on the real data, and it was still wrong: COUNT(fiscal_year) vs COUNT(value) only shows up when a NULL arrives."


## 2026-12-08 · Task 4 · Weak-spot retests

- **Result:** Retest 1: 61/100 (HAVING needs an aggregate and GROUP BY column passed). Retest 2: 50/100 (COUNT vs SUM failed). Retest 3: 92/100, passed. All three task 4 weak spots closed.
- **Broke / fixed:** `COUNT(CASE … ELSE 0 END)` counted every row, because 0 isn't NULL. `SUM(CASE … THEN 1 END)` gave NULL when nothing matched. **Fix:** one pattern per job: count with `COUNT(CASE WHEN … THEN 1 END)`, add amounts with `SUM(CASE WHEN … THEN value ELSE 0 END)`.
- **Learned:** COUNT never returns NULL (COUNT of nothing = 0); SUM, AVG, MIN and MAX of nothing return NULL. A bare column is one that's neither in GROUP BY nor inside an aggregate.
- **Still confused:** nothing on task 4. Watch: time limits (overran three tests) and copying slips from working to answer.
- **LinkedIn idea:** "64 → 61 → 50 → 92: what fixed my COUNT vs SUM mistakes was one pattern per job, not more explanation."


## 2026-12-07 · Task 4 · HAVING, NULLs, CASE WHEN

- **Learned:** WHERE filters rows, HAVING filters groups; written vs processing order; IN and BETWEEN; IS NULL / IS NOT NULL; COUNT(*) vs COUNT(col); COALESCE; CASE WHEN; counting with COUNT(CASE … THEN 1 END).
- **Built:** day04_having_nulls_case.sql, plus a `mini` test table with one NULL and one missing row.
- **Broke / fixed:** `HAVING SUM(value)/1e9 > 200e9` mixed billions and dollars and returned 0 rows. Fix: compare dollars with dollars. A 0-row check proved nothing until I ran a `= 5` version that returned 25.
- **Resolved:** GROUP BY can't show a bucket with no rows. A missing row and a NULL value need different checks.
- **Still confused:** putting an aggregate in HAVING under time pressure; COUNT vs SUM with ELSE 0. Timed practice 64/100, retest pending.
- **LinkedIn idea:** "A missing number isn't a zero": the same data gave an average of 54 or 36.


## 2026-12-01 · Task 3 · GROUP BY retest 2 of 2

- **Resolved:** GROUP BY weak spot closed. Grouped by company correctly on the first try (5 rows, as predicted).
- **Broke-fixed:** `ROUND(MIN(value)/1e9)` was missing `, 1`, so it rounded to whole billions. I also missed the "sort" part of the question. Reread the question before running.
- **Learned:** Aggregates work in ORDER BY because it runs after them. Sort on `MAX(value)`, not the rounded alias, to avoid false ties.


## 2026-11-27 · Task 3 · Aggregates and GROUP BY
- **Learned:** COUNT(*), COUNT(column), COUNT(DISTINCT), SUM, AVG, MIN, MAX; GROUP BY on one and two columns; processing order FROM → WHERE → GROUP BY → aggregates → SELECT → ORDER BY → LIMIT; flows can be summed across years, snapshots can't; MIN/MAX work on text and YYYY-MM-DD dates; 52/53-week fiscal years (INTC, NVDA).
- **Built:** day03_aggregates.sql (Parts A–C, timed practice 82/100)
- **Broke / fixed:**
  - OR instead of AND summed 45 rows (all JPM line items + every company's net income) instead of JPM's 5. **Fix:** AND narrows, OR widens; check the input with COUNT(*) before trusting a SUM.
  - Reused aliases in the same SELECT (total_rows - rows_with_data) gave "no such column". **Fix:** SELECT builds all columns at once, so repeat the expressions: COUNT(*) - COUNT(value).
  - Expected OFFSET 1 on an aggregate to drop a year from the calculation. **Fix:** WHERE trims the input; LIMIT/OFFSET trim the output (aggregate + OFFSET 1 = 0 rows).
  - Queried period_end when the question was about filed_date. **Fix:** check the column the question names before writing SELECT.
  - Assumed period_end = '2025-12-31' covered every December year-end; Intel was missing (2025-12-27). **Fix:** filter years with fiscal_year, not period_end.
  - Put fiscal_year next to SUM with GROUP BY company, so 2021 appeared next to a 5-year total. **Fix:** every SELECT column is in an aggregate or GROUP BY; use MIN/MAX(fiscal_year) for the range.
  - GROUP BY fiscal_year when the question said "for each company" (JPM appeared twice). **Fix:** GROUP BY the words after "for each"; repeated labels mean the wrong grouping.
- **Resolved:** OFFSET, flagged in the tasks 1–2 test (15/15 in timed practice).
- **Still confused about:** choosing the GROUP BY column under time pressure.
- **LinkedIn post idea:** "My SQL query answered the wrong question, and SQLite didn't complain."


## 2026-10-27 · Test · Tasks 1–2
- **Result:** 36 → 67 → 83/100 (passed on the second retest)
- **Broke / fixed:**
  - Unquoted text values (net_income, revenue). **Fix:** column names have no quotes; text values inside them do.
  - Used line_item instead of value. **Fix:** line_item = what (filter on it); value = how much (show, calculate, sort).
  - ORDER BY line_item after filtering on one line item. **Fix:** sort by what the question ranks: value for highest/lowest, fiscal_year for newest/oldest.
- **Still confused about:** OFFSET. LIMIT 1 OFFSET 1 = second row.
- **LinkedIn post idea:** "I scored 36% on my first SQL test. Three rules got me to 83%."


## 2026-10-19 · Task 2 · Sorting and shaping results
- **Learned:** ORDER BY (multiple levels, ASC/DESC), LIMIT/OFFSET, DISTINCT on several columns, ROUND, ABS, CAST, typeof, UPPER, LENGTH, SUBSTR, REPLACE, ||.
- **Built:** day02_order_by_limit.sql
- **Broke / fixed:**
  - LENGTH(sec_len) measured the length of a length (LENGTH(10) = 2), so all 5 SEC numbers were flagged. **Fix:** use the real column in WHERE (LENGTH(sec_number) <> 10), and test a check with a condition that should fail (<> 9).
  - DISTINCT with a typed-in '2025' turned 25 mislabelled rows into 5 that looked right. **Fix:** build labels from columns (company, fiscal_year), filter the year in WHERE, and use DISTINCT only when I mean to remove duplicates.
  - period_end in the SELECT stopped DISTINCT from collapsing anything (25 rows, not 5). **Fix:** DISTINCT compares every selected column, so select only the columns that define a unique row.
  - CAST in SELECT didn't change the sort (pages still 144, 167, 56…). **Fix:** alias the CAST in SELECT (AS page_number) and ORDER BY the alias.
  - 'Intel' instead of 'INTC' returned zero rows. **Fix:** filter on company codes; full names live in companies.name.
  - A comma before AS gave a syntax error. **Fix:** AS goes straight after the thing it names; commas only separate columns.
- **Still confused about:** nothing yet
- **LinkedIn post idea:** "LIMIT 1 gave me the right answer for the wrong reason", or "DISTINCT hid my mistake"

## 2026-10-15 · Task 1 · Create your first database
- **Learned:** SELECT, FROM, WHERE; AND conditions; aliases with AS; DISTINCT; checking a table's columns with PRAGMA table_info; integer vs decimal division (7/2 vs 7/2.0)
- **Built:** practice.db in DBeaver with three tables (companies, financials_clean, tieout) imported from CSV; tieout values typed by hand from five annual reports
- **Broke / fixed:**
  -  NVIDIA: used the fiscal 2026 10-K and recorded revenue (215,938) instead of cash from operations. **Fix:** took FY2025 "Net cash provided by operating activities" (64,089) from the Cash Flow Statement in the fiscal 2025 10-K, page 56.
  - JPMorgan: total assets came from the unaudited "Three-year summary" (page 46). **Fix:** same 4,424,900, but from the audited Consolidated balance sheets on page 167; corrected the report name to "JPMorgan Chase 2025 Form 10-K". **Lesson:** tie out to audited statements only.
  - Excel saved numbers as `139,151.00` (would import as text) and headers had leading spaces. **Fix:** retyped the CSV in Notepad with plain numbers (139151) and clean headers, saved as UTF-8.
  - My laptop shut down mid-import. **Fix:** checked that Tables was empty (nothing half-imported, because I never clicked Proceed), redid the import and re-ticked "empty strings to NULL" and "trim whitespaces".
  - 'Net Income' returned zero rows with no error, because the stored value is net_income. **Fix:** run SELECT DISTINCT on a column before filtering on its text.
- **Still confused about:** nothing yet
- **LinkedIn post idea:** When SQL returns zero rows with no error, it can be hiding a mistake.