-- =====================================================================
-- Project   : Chinook Digital Music Store - Sales & Customer Analytics
-- File      : 02_data_validation.sql
-- Database  : chinook (MySQL)
-- Purpose   : Check that the data is reliable before analysis:
--             totals reconcile, no orphan records, no duplicates,
--             and the date range is what we expect.
-- =====================================================================

USE chinook;

-- ---------------------------------------------------------------------
-- Check 1a: Do invoice totals match the sum of their line items?
-- Purpose: confirms Invoice.Total can be trusted for revenue analysis
-- Expected: 0 rows (no invoice where the two amounts differ)
-- ---------------------------------------------------------------------
SELECT
    i.InvoiceId,
    i.Total AS Invoice_Total,
    ROUND(SUM(il.UnitPrice * il.Quantity), 2) AS Line_Item_Total
FROM chinook.invoice AS i
JOIN chinook.InvoiceLine AS il
    ON i.InvoiceId = il.InvoiceId
GROUP BY i.InvoiceId, i.Total
HAVING ROUND(SUM(il.UnitPrice * il.Quantity), 2) <> ROUND(i.Total, 2);
-- Result: 0 mismatched invoices. Every invoice total equals the sum of its line items.


-- ---------------------------------------------------------------------
-- Check 1b: Do the grand totals match?
-- Purpose: second check on the same question, at the whole-store level
-- Expected: both columns equal (2328.60)
-- ---------------------------------------------------------------------
SELECT
    (SELECT ROUND(SUM(Total), 2) FROM chinook.invoice) AS Invoice_Grand_Total,
    (SELECT ROUND(SUM(UnitPrice * Quantity), 2) FROM chinook.InvoiceLine) AS Line_Item_Grand_Total;
-- Result: invoice total $2,328.60 = line-item total $2,328.60.


-- ---------------------------------------------------------------------
-- Check 2: Are there invoices with no line items?
-- Purpose: an invoice with no lines would be revenue with no products
-- Expected: 0 rows
-- ---------------------------------------------------------------------
SELECT i.InvoiceId, i.Total
FROM chinook.invoice AS i
LEFT JOIN chinook.InvoiceLine AS il
    ON i.InvoiceId = il.InvoiceId
WHERE il.InvoiceLineId IS NULL;
-- Result: 0 invoices without line items.


-- ---------------------------------------------------------------------
-- Check 3: Are there duplicate customer emails?
-- Purpose: duplicates could mean the same customer is counted twice
-- Expected: 0 rows
-- ---------------------------------------------------------------------
SELECT Email, COUNT(*) AS Times_Used
FROM chinook.customer
GROUP BY Email
HAVING COUNT(*) > 1;
-- Result: 0 duplicate emails.


-- ---------------------------------------------------------------------
-- Check 4a: Are there invoices whose customer does not exist?
-- Purpose: orphan invoices would be dropped by joins and understate revenue
-- Expected: 0 rows
-- ---------------------------------------------------------------------
SELECT i.InvoiceId, i.CustomerId
FROM chinook.invoice AS i
LEFT JOIN chinook.customer AS c
    ON i.CustomerId = c.CustomerId
WHERE c.CustomerId IS NULL;
-- Result: 0 invoices without a matching customer.


-- ---------------------------------------------------------------------
-- Check 4b: Are there invoice lines whose track does not exist?
-- Purpose: orphan lines would be dropped by joins and understate genre revenue
-- Expected: 0 rows
-- ---------------------------------------------------------------------
SELECT il.InvoiceLineId, il.TrackId
FROM chinook.InvoiceLine AS il
LEFT JOIN chinook.Track AS t
    ON il.TrackId = t.TrackId
WHERE t.TrackId IS NULL;
-- Result: 0 invoice lines without a matching track.


-- ---------------------------------------------------------------------
-- Check 5: What date range does the data cover?
-- Purpose: confirms the period used in the dashboard subtitle
-- Expected: first invoice in Jan 2021, last in Dec 2025, 5 distinct years
-- ---------------------------------------------------------------------
SELECT
    MIN(InvoiceDate) AS First_Invoice,
    MAX(InvoiceDate) AS Last_Invoice,
    COUNT(DISTINCT YEAR(InvoiceDate)) AS Years_Covered
FROM chinook.invoice;
-- Result: first invoice 2021-01-01, last invoice 2025-12-22, covering 5 calendar years (2021 to 2025).


-- ---------------------------------------------------------------------
-- VALIDATION SUMMARY
-- ---------------------------------------------------------------------
-- All reconciliation, orphan and duplicate checks returned 0. The invoice total and the
-- line-item total both equal $2,328.60, so the revenue figures in files 03 to 06 can be
-- trusted. The data runs from 1 Jan 2021 to 22 Dec 2025 (5 calendar years).
