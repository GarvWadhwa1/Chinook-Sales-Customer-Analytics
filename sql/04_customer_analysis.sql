-- =====================================================================
-- Project   : Chinook Digital Music Store - Sales & Customer Analytics
-- File      : 04_customer_analysis.sql
-- Database  : chinook (MySQL)
-- Purpose   : Understand customer behaviour: purchase frequency,
--             loyalty over time, and spending patterns by country.
-- =====================================================================

USE chinook;

-- Q1: How many invoices does each customer make, and how are customers spread?
-- Purpose: shows purchase frequency. A top-10 list is not used because
-- many customers tie on invoice count.
SELECT Invoice_count,
	   COUNT(*) AS NO_OF_CUST
FROM(
     SELECT CustomerId,
	 COUNT(InvoiceId) AS Invoice_count
FROM chinook.Invoice
GROUP BY CustomerId) AS Per_cust
GROUP BY Invoice_count
ORDER BY Invoice_count DESC;
-- Insight: 58 of the 59 customers (98.3%) made exactly 7 invoices, and one customer made 6.
-- Purchase frequency is almost identical across customers, so it cannot be used to
-- separate high-value from low-value customers. Differences in value come from how much
-- each invoice is worth, not how often customers buy.


-- Q2a: Find customers who have made purchases in more than one year.
-- Purpose: measures loyalty over time
SELECT
    c.CustomerId,
    c.FirstName,
    c.LastName,
    COUNT(DISTINCT YEAR(i.InvoiceDate)) AS Distinct_Purchase_Years
FROM chinook.customer AS c
INNER JOIN chinook.invoice AS i
    ON c.CustomerId = i.CustomerId
GROUP BY c.CustomerId, c.FirstName, c.LastName
HAVING COUNT(DISTINCT YEAR(i.InvoiceDate)) > 1
ORDER BY Distinct_Purchase_Years DESC, c.CustomerId;
-- Insight: All 59 customers bought in more than one year, so the store has no one-time
-- buyers. Every customer was active in at least 3 of the 5 years.


-- Q2b: How many customers were active in 3, 4 or 5 years?
-- Purpose: summarises the Q2a list into a loyalty distribution
SELECT
    Years_Active,
    COUNT(*) AS Number_of_Customers,
    ROUND(100 * COUNT(*) / (SELECT COUNT(DISTINCT CustomerId) FROM chinook.invoice), 2) AS Share_Pct
FROM (
    SELECT CustomerId, COUNT(DISTINCT YEAR(InvoiceDate)) AS Years_Active
    FROM chinook.invoice
    GROUP BY CustomerId
) AS per_customer
GROUP BY Years_Active
ORDER BY Years_Active DESC;
-- Insight: 37 customers (62.71%) were active in 4 years, 13 (22.03%) in 3 years, and
-- only 9 (15.25%) in all 5 years. The average customer is active in about 3.9 of the
-- 5 years. The store has no one-time buyers, but only a small group buys every year.


-- Q3: How many customers, how much revenue and what average spend per customer in each country?
-- Purpose: compares markets by customer base and customer value
-- Note: uses Customer.Country because this is about the customer base, not billing
SELECT c.Country,
       COUNT(DISTINCT c.CustomerId) AS Customers,
       ROUND(100 * COUNT(DISTINCT c.CustomerId) / (SELECT COUNT(*) FROM chinook.customer),2) AS CUST_share_pct,
       ROUND(SUM(i.Total),2) AS Total_Revenue,
       ROUND(SUM(i.Total) / COUNT(DISTINCT c.CustomerId), 2) AS Avg_Spend_Per_Customer
FROM chinook.customer AS c
INNER JOIN
chinook.invoice AS i
ON c.CustomerId=i.CustomerId
GROUP BY c.Country
ORDER BY Customers DESC, Total_Revenue DESC;
-- Insight: The USA has the most customers (13, or 22.03%), followed by Canada (8) and
-- France and Brazil (5 each). The top 5 countries hold 59.32% of customers and 58.78% of
-- revenue, so market size is driven by how many customers a country has, not by how much
-- each one spends. Average spend per customer is similar everywhere ($37.62-$46.62
-- against a store average of $39.47). The highest averages (Chile, Hungary, Ireland,
-- Czech Republic) come from only 1-2 customers each, so they are not reliable trends.
-- 15 countries have a single customer each.



-- Q4: Is spending per customer growing year over year?
-- Purpose: checks whether existing customers spend more or buy more often over time
SELECT YEAR(i.InvoiceDate) AS Sales_Year,
       COUNT(DISTINCT i.CustomerId) AS Active_Customers,
       COUNT(*) AS Invoices,
       ROUND(SUM(i.Total), 2) AS Revenue,
       ROUND(SUM(i.Total) / COUNT(DISTINCT i.CustomerId), 2) AS Spend_per_Customer,
       ROUND(COUNT(*) / COUNT(DISTINCT i.CustomerId), 2) AS Invoices_per_Customer
FROM chinook.invoice AS i
GROUP BY YEAR(i.InvoiceDate)
ORDER BY Sales_Year;
-- Insight: Spend per active customer stayed flat between $9.77 and $10.47 a year, and invoices per
-- customer between 1.74 and 1.80. Invoices were 83 every year from 2021 to 2024 and 80 in 2025.
-- Existing customers are not buying more often or spending more over time.

-- ---------------------------------------------------------------------
-- KEY FINDINGS (customer behaviour)
-- ---------------------------------------------------------------------
-- 1. Purchase frequency is uniform: 58 of 59 customers made exactly 7 invoices.
-- 2. There are no one-time buyers. 62.71% of customers were active in 4 of the 5 years,
--    and only 15.25% bought in all 5 years.
-- 3. The USA is the largest market with 13 customers (22.03%). The top 5 countries hold
--    59.32% of customers and 58.78% of revenue.
-- 4. Spend per customer is similar across countries ($37.62-$46.62 vs a $39.47 average),
--    so revenue growth has to come from adding customers, not from higher spending.
-- 5. Spend per active customer is flat year over year ($9.77 to $10.47) and so is purchase
--    frequency (1.74 to 1.80 invoices per customer a year), so growth needs more frequent or
--    larger purchases, or more customers.
