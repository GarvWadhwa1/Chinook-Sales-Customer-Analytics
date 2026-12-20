-- =====================================================================
-- Project   : Chinook Digital Music Store - Sales & Customer Analytics
-- File      : 01_data_exploration.sql
-- Database  : chinook (MySQL)
-- Purpose   : Understand table structure, row counts, relationships
--             and data quality (NULL values) before any analysis.
-- =====================================================================

USE chinook;

-- ---------------------------------------------------------------------
-- SECTION 1: DATABASE STRUCTURE
-- ---------------------------------------------------------------------

SHOW TABLES;

DESCRIBE chinook.Customer;
DESCRIBE chinook.Invoice;
DESCRIBE chinook.InvoiceLine;
DESCRIBE chinook.Track;
DESCRIBE chinook.Album;
DESCRIBE chinook.Artist;
DESCRIBE chinook.Genre;
DESCRIBE chinook.Employee;

-- ---------------------------------------------------------------------
-- SECTION 2: ROW COUNTS
-- ---------------------------------------------------------------------

SELECT 'Customer'    AS table_name, COUNT(*) AS total_rows FROM chinook.Customer
UNION ALL
SELECT 'Invoice',      COUNT(*) FROM chinook.Invoice
UNION ALL
SELECT 'InvoiceLine',  COUNT(*) FROM chinook.InvoiceLine
UNION ALL
SELECT 'Track',        COUNT(*) FROM chinook.Track
UNION ALL
SELECT 'Album',        COUNT(*) FROM chinook.Album
UNION ALL
SELECT 'Artist',       COUNT(*) FROM chinook.Artist
UNION ALL
SELECT 'Genre',        COUNT(*) FROM chinook.Genre
UNION ALL
SELECT 'Employee',     COUNT(*) FROM chinook.Employee;

-- ---------------------------------------------------------------------
-- SECTION 3: SAMPLE RECORDS
-- ---------------------------------------------------------------------

SELECT * FROM chinook.Customer     LIMIT 5;
SELECT * FROM chinook.Invoice      LIMIT 5;
SELECT * FROM chinook.InvoiceLine  LIMIT 5;
SELECT * FROM chinook.Track        LIMIT 5;

-- ---------------------------------------------------------------------
-- SECTION 4: TABLE RELATIONSHIPS
-- ---------------------------------------------------------------------

-- Customer -> Invoice (one customer, many invoices)
SELECT CustomerId, COUNT(InvoiceId) AS total_invoices
FROM chinook.Invoice
GROUP BY CustomerId
LIMIT 10;

-- Invoice -> InvoiceLine (one invoice, many line items)
SELECT InvoiceId, COUNT(InvoiceLineId) AS total_items
FROM chinook.InvoiceLine
GROUP BY InvoiceId
LIMIT 10;

-- Track -> Album (each track belongs to an album)
SELECT TrackId, Name, AlbumId
FROM chinook.Track
LIMIT 10;

-- Check for duplicate primary keys (all values should be 0)
SELECT 'Customer' AS table_name, COUNT(*) - COUNT(DISTINCT CustomerId) AS duplicate_ids
FROM chinook.Customer
UNION ALL
SELECT 'Invoice', COUNT(*) - COUNT(DISTINCT InvoiceId)
FROM chinook.Invoice
UNION ALL
SELECT 'Track', COUNT(*) - COUNT(DISTINCT TrackId)
FROM chinook.Track;

-- ---------------------------------------------------------------------
-- SECTION 5: NULL VALUE CHECKS (DATA QUALITY)
-- ---------------------------------------------------------------------

-- 5.1 Customer
SELECT
    COUNT(*)                  AS total_rows,
    SUM(FirstName  IS NULL)   AS null_first_name,
    SUM(LastName   IS NULL)   AS null_last_name,
    SUM(Company    IS NULL)   AS null_company,
    SUM(Address    IS NULL)   AS null_address,
    SUM(City       IS NULL)   AS null_city,
    SUM(State      IS NULL)   AS null_state,
    SUM(Country    IS NULL)   AS null_country,
    SUM(PostalCode IS NULL)   AS null_postal_code,
    SUM(Phone      IS NULL)   AS null_phone,
    SUM(Email      IS NULL)   AS null_email
FROM chinook.Customer;

-- 5.2 Invoice
SELECT
    COUNT(*)                         AS total_rows,
    SUM(CustomerId         IS NULL)  AS null_customer_id,
    SUM(InvoiceDate        IS NULL)  AS null_invoice_date,
    SUM(BillingAddress     IS NULL)  AS null_billing_address,
    SUM(BillingCity        IS NULL)  AS null_billing_city,
    SUM(BillingState       IS NULL)  AS null_billing_state,
    SUM(BillingCountry     IS NULL)  AS null_billing_country,
    SUM(BillingPostalCode  IS NULL)  AS null_billing_postal_code,
    SUM(Total              IS NULL)  AS null_total
FROM chinook.Invoice;

-- 5.3 InvoiceLine
SELECT
    COUNT(*)                  AS total_rows,
    SUM(InvoiceId  IS NULL)   AS null_invoice_id,
    SUM(TrackId    IS NULL)   AS null_track_id,
    SUM(UnitPrice  IS NULL)   AS null_unit_price,
    SUM(Quantity   IS NULL)   AS null_quantity
FROM chinook.InvoiceLine;

-- 5.4 Track
SELECT
    COUNT(*)                    AS total_rows,
    SUM(Name        IS NULL)    AS null_name,
    SUM(AlbumId     IS NULL)    AS null_album_id,
    SUM(MediaTypeId IS NULL)    AS null_media_type_id,
    SUM(GenreId     IS NULL)    AS null_genre_id,
    SUM(Composer    IS NULL)    AS null_composer
FROM chinook.Track;

-- 5.5 Album
SELECT
    COUNT(*)                  AS total_rows,
    SUM(Title    IS NULL)     AS null_title,
    SUM(ArtistId IS NULL)     AS null_artist_id
FROM chinook.Album;

-- 5.6 Artist
SELECT
    COUNT(*)                  AS total_rows,
    SUM(Name IS NULL)         AS null_artist_name
FROM chinook.Artist;

-- 5.7 Genre
SELECT
    COUNT(*)                  AS total_rows,
    SUM(Name IS NULL)         AS null_genre_name
FROM chinook.Genre;

-- ---------------------------------------------------------------------
-- SECTION 6: HANDLING NULLS (EXAMPLES)
-- ---------------------------------------------------------------------

-- Replace missing company names with a readable label
SELECT CustomerId, FirstName, LastName,
       COALESCE(Company, 'Not Provided') AS Company
FROM chinook.Customer
LIMIT 10;

-- Customers with no postal code
SELECT CustomerId, FirstName, LastName, City, State, Country, PostalCode
FROM chinook.Customer
WHERE PostalCode IS NULL;

-- Invoices missing both billing state and postal code
SELECT COUNT(*) AS invoices_missing_state_and_postal
FROM chinook.Invoice
WHERE BillingState IS NULL
  AND BillingPostalCode IS NULL;

-- Replace missing composers with 'Unknown'
SELECT Name, AlbumId,
       COALESCE(Composer, 'Unknown') AS Composer
FROM chinook.Track
LIMIT 10;

-- ---------------------------------------------------------------------
-- FINDINGS
-- ---------------------------------------------------------------------
-- Row counts       : 59 customers, 412 invoices, 2,240 invoice lines, 3,503 tracks,
--                    347 albums, 275 artists, 25 genres, 8 employees
-- Duplicate keys   : none found (0 duplicate CustomerId, InvoiceId or TrackId)
-- Missing values   : Company 49 of 59 customers, State 29, PostalCode 4, Phone 1,
--                    Composer 977 of 3,503 tracks. These are optional fields, not errors.
-- Key fields clean : InvoiceDate, Total, CustomerId and TrackId have 0 NULLs
-- Conclusion       : data is suitable for analysis; missing values are only in optional
--                    descriptive fields that the revenue analysis does not use
