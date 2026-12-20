-- =====================================================================
-- Project   : Chinook Digital Music Store - Sales & Customer Analytics
-- File      : 06_advanced_analysis.sql
-- Database  : chinook (MySQL)
-- Purpose   : Advanced analysis: leading country per year, cumulative revenue,
--             customer ranking within country.
-- =====================================================================

USE chinook;

-- Q7: Find the highest-revenue customer country for each year.
-- Purpose: shows whether the leading market changes over time
-- Note: RANK() is used so that tied countries are not hidden
WITH Highest_Revenue_Country_by_year AS (
SELECT c.Country, 
       EXTRACT(YEAR FROM i.InvoiceDate) AS Years,
       ROUND(SUM(i.Total),2) AS Total_Revenue
FROM chinook.customer AS c
INNER JOIN 
chinook.invoice AS i
ON c.CustomerId=i.CustomerId
GROUP BY c.Country, 
       EXTRACT(YEAR FROM i.InvoiceDate)
)
SELECT *
FROM
(SELECT *, RANK() OVER(PARTITION BY YEARS
       ORDER BY Total_Revenue DESC) AS Revenue_rank
FROM Highest_Revenue_Country_by_year) AS Ranked_countries
WHERE Revenue_rank=1;
-- Insight: The USA is the top country in every year, with no ties. Its revenue was $103.95 (2021),
-- $102.98 (2022), $103.01 (2023), $127.98 (2024) and $85.14 (2025), which adds up to its total of $523.06.
-- The USA peaked in 2024 (26.80% of that year's revenue) and then fell 33.47% in 2025 (18.90% of
-- that year's revenue). That $42.84 drop is larger than the store's whole 2025 decline of $26.95
-- (from Q5 in file 03), so revenue from all other countries combined grew by $15.89 in 2025.


-- Q7b: What happened to USA revenue each year: fewer invoices or smaller invoices?
-- Purpose: finds out why the USA fell in 2025, since it explains the store's 2025 decline
SELECT YEAR(i.InvoiceDate) AS Sales_Year,
       COUNT(i.InvoiceId) AS Invoices,
       ROUND(AVG(i.Total), 2) AS Avg_Invoice_Value,
       ROUND(SUM(i.Total), 2) AS Revenue
FROM chinook.customer AS c
JOIN chinook.invoice AS i ON c.CustomerId = i.CustomerId
WHERE c.Country = 'USA'
GROUP BY YEAR(i.InvoiceDate)
ORDER BY Sales_Year;
-- Insight: The USA's 2025 drop came from both fewer and smaller invoices. From 2024 to 2025, invoices
-- fell from 21 to 16 (-23.81%) and average invoice value fell from $6.09 to $5.32 (-12.64%). Roughly
-- 70% of the $42.84 revenue loss comes from fewer invoices and 30% from smaller ones. 2024 was the
-- USA's strongest year on both measures and 2025 its weakest. The data shows what changed, not why.


-- Q8: Calculate the cumulative revenue over time, month by month.
-- Purpose: shows how total revenue builds up over the 5 years
WITH Monthly_revenue AS (
SELECT YEAR(InvoiceDate) AS YEAR_,
	   MONTHNAME(InvoiceDate) AS MONTH_,
       MONTH(InvoiceDate) AS MONTH_NUMBER,
       SUM(Total) AS Monthly_revenue
FROM chinook.invoice
GROUP BY YEAR(InvoiceDate),
	   MONTHNAME(InvoiceDate), 
       MONTH(InvoiceDate)
)       
SELECT *, 
ROUND(SUM(Monthly_revenue) OVER(ORDER BY YEAR_,MONTH_NUMBER), 2) AS Cumulative_revenue
FROM Monthly_revenue
ORDER BY YEAR_,
		MONTH_NUMBER;
-- Insight: Cumulative revenue grows steadily and ends at $2,328.60 in December 2025, which equals the
-- total revenue in Q1 of file 03. The year-end totals ($449.46, $930.91, $1,400.49, $1,878.02 and
-- $2,328.60) match the yearly revenue in file 03. The store passed $1,000 in February 2023 and $2,000
-- in April 2025. 43 of the 60 months (71.67%) have exactly $37.62 of revenue, so growth is a flat
-- baseline plus occasional spikes (e.g. $52.62 in January 2022) and dips (e.g. $23.76 in November 2023).
       

-- Q9: Rank customers by their spending within each country.
-- Purpose: shows how spending is ordered inside each market (DENSE_RANK keeps ties)
WITH Customer_total_spending AS(
SELECT c.CustomerId,
       CONCAT(c.FirstName, ' ', c.LastName) AS Customer_name,
       c.Country,
       SUM(i.Total) AS Total_spending
FROM chinook.customer AS c
INNER JOIN 
chinook.invoice AS i
ON c.CustomerId=i.CustomerId
GROUP BY c.CustomerId,
       CONCAT(c.FirstName, ' ', c.LastName),
       c.Country
)
SELECT *,
DENSE_RANK() OVER(PARTITION BY Country
                  ORDER BY Total_spending DESC) AS 
Customer_rank
FROM Customer_total_spending;
-- Insight: The top spender overall is Helena Holý (Czech Republic, $49.62). In the USA, the largest market,
-- the top customer is Richard Cunningham ($47.62). Only the rank-1 customers were checked: the United Kingdom
-- is the one country with a tie at rank 1 (Emma Jones, Phil Hughes and Steve Murray, all $37.62), which
-- DENSE_RANK keeps instead of dropping. The #1 customer in every country spent between $37.62 and $49.62.


-- ---------------------------------------------------------------------
-- KEY FINDINGS (advanced analysis)
-- ---------------------------------------------------------------------
-- 1. The USA is the top country in every year. Its 33.47% drop in 2025 ($42.84) is larger than the
--    store's whole 2025 decline ($26.95), so all other countries combined grew by $15.89.
-- 2. About 70% of the USA's 2025 loss came from fewer invoices (21 to 16) and about 30% from
--    smaller invoices ($6.09 to $5.32).
-- 3. Revenue builds up steadily to $2,328.60. 43 of 60 months sit at exactly $37.62, so the pattern
--    is a flat baseline with occasional spikes and dips, not a seasonal cycle.
