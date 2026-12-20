-- =====================================================================
-- Project   : Chinook Digital Music Store - Sales & Customer Analytics
-- File      : 03_sales_revenue.sql
-- Database  : chinook (MySQL)
-- Purpose   : Measure overall sales performance: revenue, invoices,
--             growth over time, key countries, top customers and genres.
-- Note      : Revenue by country uses Invoice.BillingCountry
--             throughout this project.
-- =====================================================================

USE chinook;

-- ---------------------------------------------------------------------
-- Q1: What is the total revenue?
-- Purpose: headline KPI for the dashboard
-- ---------------------------------------------------------------------
SELECT
    ROUND(SUM(Total), 2) AS Total_Revenue
FROM chinook.invoice;
-- Insight: The store generated a total revenue of $2,328.60 across all years.


-- ---------------------------------------------------------------------
-- Q2: How many invoices were issued?
-- Purpose: measures order volume
-- ---------------------------------------------------------------------
SELECT COUNT(InvoiceId) AS Total_Invoices
FROM chinook.invoice;
-- Insight: The store issued 412 invoices in total.


-- ---------------------------------------------------------------------
-- Q3: What is the average invoice value?
-- Purpose: shows how much a typical order is worth
-- ---------------------------------------------------------------------
SELECT
    ROUND(AVG(Total), 2) AS Average_Invoice_Value
FROM chinook.invoice;
-- Insight: The average invoice is worth $5.65, which is about 6 tracks at $0.99,
-- so a typical order is small.


-- ---------------------------------------------------------------------
-- Q4: What is the revenue for each year?
-- Purpose: shows whether the business is growing or shrinking
-- ---------------------------------------------------------------------
SELECT
    YEAR(InvoiceDate) AS Sales_Year,
    ROUND(SUM(Total), 2) AS Total_Revenue
FROM chinook.invoice
GROUP BY YEAR(InvoiceDate)
ORDER BY Sales_Year;
-- Insight: Revenue was highest in 2022 at $481.45 and lowest in 2021 at $449.46.
-- Yearly revenue stays within a narrow $450-$481 band, so the business is stable
-- but not growing.


-- ---------------------------------------------------------------------
-- Q5: How much did revenue grow or fall compared to the previous year?
-- Purpose: measures growth rate, not just totals
-- Note: the first year shows NULL because it has no previous year
-- ---------------------------------------------------------------------
WITH Yearly_Revenue AS (
    SELECT YEAR(InvoiceDate) AS Sales_Year,
           ROUND(SUM(Total), 2) AS Total_Revenue
    FROM chinook.invoice
    GROUP BY YEAR(InvoiceDate)
),
Revenue_With_Previous_Year AS (
    SELECT Sales_Year,
           Total_Revenue,
           LAG(Total_Revenue) OVER (ORDER BY Sales_Year) AS Previous_Year_Revenue
    FROM Yearly_Revenue
)
SELECT
    Sales_Year,
    Total_Revenue,
    Previous_Year_Revenue,
    ROUND((Total_Revenue - Previous_Year_Revenue)
          / NULLIF(Previous_Year_Revenue, 0) * 100, 2) AS Revenue_Growth_Pct
FROM Revenue_With_Previous_Year
ORDER BY Sales_Year;
-- Insight: Growth peaked at +7.12% in 2022, then moved between -2.47% and +1.69%
-- before dropping 5.64% in 2025. Revenue is flat overall, and 2025 is the weakest
-- year since 2021.


-- ---------------------------------------------------------------------
-- Q6: How does revenue change month by month?
-- Purpose: reveals seasonality and spikes
-- ---------------------------------------------------------------------
SELECT
    YEAR(InvoiceDate)      AS Sales_Year,
    MONTH(InvoiceDate)     AS Sales_Month,
    MONTHNAME(InvoiceDate) AS Month_Name,
    ROUND(SUM(Total), 2)   AS Total_Revenue
FROM chinook.invoice
GROUP BY YEAR(InvoiceDate), MONTH(InvoiceDate), MONTHNAME(InvoiceDate)
ORDER BY Sales_Year, Sales_Month;
-- Insight: Monthly revenue ranges from $23.76 (November 2023) to $52.62 (January 2022),
-- against an average of about $38.81. Two of the three weakest months fall in 2025,
-- which matches its 5.64% annual decline. The highest and lowest months fall in
-- different calendar months each year, so there is no clear seasonal pattern.


-- ---------------------------------------------------------------------
-- Q7: Which countries generate the most revenue?
-- Purpose: identifies the key markets
-- Note: uses Invoice.BillingCountry (see file header)
-- ---------------------------------------------------------------------
SELECT
    BillingCountry AS Country,
    COUNT(InvoiceId) AS Total_Invoices,
    ROUND(SUM(Total), 2) AS Total_Revenue,
    ROUND(AVG(Total), 2) AS Average_Invoice_Value,
    ROUND(100 * SUM(Total) / (SELECT SUM(Total) FROM chinook.invoice), 2) AS Revenue_Share_Pct
FROM chinook.invoice
GROUP BY BillingCountry
ORDER BY Total_Revenue DESC;
-- Insight: The USA is the largest market with $523.06 (22.46% of revenue), followed by
-- Canada (13.05%) and France (8.38%). The top 3 countries bring 43.89% of revenue and
-- the top 5 bring 58.78%. Average invoice value is similar everywhere ($5.37-$6.66),
-- so revenue differences come from order volume, not order size. About 15 countries
-- have only 7 invoices each, forming a long tail of small markets.


-- ---------------------------------------------------------------------
-- Q8a: Who are the top 10 customers by total spending?
-- Purpose: identifies the most valuable customers
-- ---------------------------------------------------------------------
SELECT
    c.CustomerId,
    CONCAT(c.FirstName, ' ', c.LastName) AS Customer_Name,
    c.Country AS Customer_Country,
    COUNT(i.InvoiceId) AS Total_Invoices,
    ROUND(SUM(i.Total), 2) AS Total_Spending
FROM chinook.customer AS c
JOIN chinook.invoice AS i
    ON c.CustomerId = i.CustomerId
GROUP BY c.CustomerId, c.FirstName, c.LastName, c.Country
ORDER BY Total_Spending DESC
LIMIT 10;
-- Insight: Helena Holy (Czech Republic) is the top customer at $49.62, which is $7.00
-- more than the 10th customer ($42.62). All top 10 customers have 7 invoices each,
-- so the ranking is driven by order value, not purchase frequency.
-- Tie check: customer #11 spent $41.62, below #10 ($42.62), so LIMIT 10 does not
-- cut off any tied customer.


-- ---------------------------------------------------------------------
-- Q8b: What share of total revenue comes from the top 10 customers?
-- Purpose: measures customer concentration risk
-- ---------------------------------------------------------------------
SELECT
    ROUND(SUM(spend), 2) AS Top10_Revenue,
    ROUND(100 * SUM(spend) / (SELECT SUM(Total) FROM chinook.invoice), 2) AS Top10_Share_Pct
FROM (
    SELECT SUM(Total) AS spend
    FROM chinook.invoice
    GROUP BY CustomerId
    ORDER BY spend DESC
    LIMIT 10
) AS top_customers;
-- Insight: The top 10 customers (out of 59) bring $451.20, or 19.38% of total revenue.
-- Revenue is spread evenly across customers, so the store has low dependence on any
-- small group of buyers.


-- ---------------------------------------------------------------------
-- Q9: Which music genres generate the most revenue?
-- Purpose: shows which catalogue to promote
-- ---------------------------------------------------------------------
SELECT
    g.Name AS Genre,
    SUM(il.Quantity) AS Tracks_Sold,
    ROUND(SUM(il.UnitPrice * il.Quantity), 2) AS Total_Revenue,
    ROUND(100 * SUM(il.UnitPrice * il.Quantity)
          / SUM(SUM(il.UnitPrice * il.Quantity)) OVER (), 2) AS Revenue_Share_Pct
FROM chinook.InvoiceLine AS il
JOIN chinook.Track AS t
    ON il.TrackId = t.TrackId
JOIN chinook.Genre AS g
    ON t.GenreId = g.GenreId
GROUP BY g.GenreId, g.Name
ORDER BY Total_Revenue DESC;
-- Insight: Rock is the top genre with $826.65 (35.50% of revenue). The top 4 genres
-- (Rock, Latin, Metal, Alternative & Punk) bring about 73.5% of revenue, and Rock and
-- Latin alone bring about 51.9%. Video genres such as TV Shows sell at $1.99 per unit
-- versus $0.99 for music tracks, so TV Shows ranks 5th with only 47 units sold.
-- Eleven of the 24 genres contribute less than 1% each.
-- Note: some genres overlap (e.g. Metal / Heavy Metal, Alternative / Alternative & Punk),
-- so individual shares are slightly understated. Genres were not merged in this analysis.
