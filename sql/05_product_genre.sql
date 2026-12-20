-- =====================================================================
-- Project   : Chinook Digital Music Store - Sales & Customer Analytics
-- File      : 05_product_genre.sql
-- Database  : chinook (MySQL)
-- Purpose   : Product performance: track sales distribution, top artists,
--             sold vs unsold catalogue, and genre revenue share.
-- Note      : Genre revenue share also appears in 03_sales_revenue.sql (Q9),
--             which additionally shows tracks sold. Both give the same revenue figures.
-- =====================================================================

USE chinook;

-- Q4: How many tracks were sold once, twice or more?
-- Purpose: checks whether any single track dominates sales.
-- A top-10 track list is not used because 256 tracks tie at the maximum of 2 units.
SELECT
    Units_Sold,
    COUNT(*) AS Tracks,
    ROUND(100 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS Share_Of_Sold_Tracks_Pct
FROM (
    SELECT TrackId, SUM(Quantity) AS Units_Sold
    FROM chinook.InvoiceLine
    GROUP BY TrackId
) AS per_track
GROUP BY Units_Sold
ORDER BY Units_Sold DESC;
-- Insight: No track sold more than 2 units. 1,728 tracks (87.10% of sold tracks) sold once and
-- 256 (12.90%) sold twice, so there are no hit tracks and a top-10 ranking would be arbitrary.
-- Sales come from many tracks selling once, not from a few best-sellers.


-- Q5: Find the top 5 artists based on total revenue generated from their tracks.
-- Purpose: shows which artists drive revenue, since no single track does
SELECT a.ArtistId,
       a.Name AS Artist_Name,
       ROUND(SUM(il.UnitPrice * il.Quantity),2) As Total_Revenue
FROM chinook.Artist AS a
INNER JOIN 
chinook.Album AS al 
ON a.ArtistId=al.ArtistId
INNER JOIN chinook.Track AS t
ON al.AlbumId=t.AlbumId
INNER JOIN chinook.Invoiceline AS il
ON t.TrackID=il.TrackId
GROUP BY a.ArtistId,
       a.Name
ORDER BY Total_Revenue DESC
LIMIT 5;
-- Insight: Iron Maiden is the top artist with $138.60 (5.95% of total revenue), followed by U2
-- ($105.93), Metallica ($90.09), Led Zeppelin ($86.13) and Lost ($81.59). The top 5 artists bring
-- $502.34, or 21.57% of revenue, so revenue is spread across many artists and not dependent on a few.
-- Tie check: artist #6 (The Office, $49.75) is well below #5 ($81.59), so LIMIT 5 does not cut off
-- any tied artist. Lost is a TV show, and ranks 5th because video content sells at $1.99 per unit.


-- Q6: How many tracks have been sold, and how many never have?
-- Purpose: shows how much of the catalogue is earning and how much is not
SELECT
    Sales_Status,
    COUNT(*) AS Tracks,
    ROUND(100 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS Share_Of_Catalogue_Pct
FROM (
    SELECT
        t.TrackId,
        CASE WHEN COUNT(il.InvoiceLineId) = 0 THEN 'Never sold' ELSE 'Sold' END AS Sales_Status
    FROM chinook.Track AS t
    LEFT JOIN chinook.InvoiceLine AS il
        ON t.TrackId = il.TrackId
    GROUP BY t.TrackId
) AS per_track
GROUP BY Sales_Status
ORDER BY Tracks DESC;
-- Insight: 1,984 tracks (56.64%) have been sold at least once, while 1,519 (43.36%) have never
-- been sold, so almost half the catalogue earns nothing. Combined with Q4, where no track sold
-- more than twice, sales are spread thinly across the catalogue instead of concentrated in hits.


-- Q7: Calculate each genre's percentage contribution to total music revenue.
-- Purpose: shows which genres drive revenue
SELECT g.GenreId,
       g.Name AS Genre_Name,
       ROUND(SUM(il.UnitPrice*il.Quantity),2) AS Genre_Revenue,
       ROUND(SUM(il.UnitPrice*il.Quantity)/
       (SELECT SUM(UnitPrice*Quantity)
       FROM chinook.Invoiceline) * 100,
       2
       ) AS Revenue_contribution_percent
      
FROM chinook.Genre AS g
INNER JOIN 
chinook.Track AS t
ON g.GenreId=t.GenreId
INNER JOIN chinook.Invoiceline AS il
ON t.TrackId=il.TrackId       
GROUP BY g.GenreId,
       g.Name
ORDER BY Genre_Revenue DESC;
-- Insight: Rock is the top genre with $826.65 (35.50% of revenue). The top 4 genres (Rock, Latin,
-- Metal, Alternative & Punk) bring 73.50% of revenue, and Rock and Latin alone bring 51.91%.
-- Eleven of the 24 genres contribute less than 1% each.
-- Note: some genres overlap (e.g. Metal / Heavy Metal, Alternative / Alternative & Punk), so
-- individual shares are slightly understated. Genres were not merged in this analysis.



-- Q8: Which genres hold the most never-sold tracks?
-- Purpose: shows where the unsold part of the catalogue sits, so it can be reviewed or promoted
SELECT g.Name AS Genre_Name,
       COUNT(*) AS Never_Sold_Tracks
FROM chinook.Track AS t
INNER JOIN chinook.Genre AS g
    ON t.GenreId = g.GenreId
LEFT JOIN chinook.InvoiceLine AS il
    ON t.TrackId = il.TrackId
WHERE il.TrackId IS NULL
GROUP BY g.Name
ORDER BY Never_Sold_Tracks DESC
LIMIT 5;
-- Insight: Rock holds the most never-sold tracks (552 of 1,519, or 36.34%), followed by Latin (239),
-- Metal (143), Alternative & Punk (129) and Jazz (62). These 5 genres hold 1,125 tracks (74.06%)
-- of the unsold catalogue, and Rock and Latin alone hold 791 (52.07%). Counts follow catalogue
-- size: Rock is also the biggest genre by revenue, so the large count does not mean Rock sells worse.

-- ---------------------------------------------------------------------
-- KEY FINDINGS (products)
-- ---------------------------------------------------------------------
-- 1. There are no hit tracks: no track sold more than 2 units, and 87.10% of sold tracks
--    sold exactly once.
-- 2. 43.36% of the catalogue (1,519 of 3,503 tracks) has never been sold.
-- 3. Artist revenue is spread out: the top artist (Iron Maiden) brings 5.95% of revenue and the
--    top 5 artists together bring 21.57%.
-- 4. Rock is the top genre (35.50%), and the top 4 genres bring 73.50% of revenue.
-- 5. Video content (e.g. Lost, TV Shows) earns well for its volume because it sells at $1.99
--    per unit against $0.99 for music tracks.
-- 6. The never-sold tracks are concentrated in a few genres: Rock (552), Latin (239) and Metal (143)
--    hold 934 of the 1,519 unsold tracks (61.49%).
