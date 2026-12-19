<img width="1703" height="865" alt="01_executive_overview png" src="https://github.com/user-attachments/assets/5a7fc17f-1460-43cb-a739-4b9ab3842e91" />
<img width="1701" height="883" alt="02_customers_and_markets png" src="https://github.com/user-attachments/assets/b00ad674-0916-4cf2-9ccb-78756ecb8e4e" />
<img width="1705" height="886" alt="03_Products_and_catalogue png" src="https://github.com/user-attachments/assets/e74426db-5fbd-468e-bace-1075051dcceb" />
# Chinook Music Store: Sales, Customer & Catalogue Analytics

**Tools:** MySQL · Power BI (DAX)  
**Dataset:** Chinook, an open-source digital music store database (1 Jan 2021 to 22 Dec 2025)

## Summary

Revenue is flat at about $450 to $480 a year ($2,328.60 in total). Existing customers are not buying more or more often (about $10 and 1.8 invoices per customer a year), the USA fell 33.47% in 2025, and 43.36% of the catalogue has never sold. Revenue is not dependent on a few customers or artists.

## Dashboard

### Page 1: Executive Overview
![Executive Overview](screenshots/01_executive_overview.png)

### Page 2: Customers & Markets
![Customers & Markets](screenshots/02_customers_and_markets.png)

### Page 3: Products & Catalogue
![Products & Catalogue](screenshots/03_products_and_catalogue.png)

## Business Questions

1. How much revenue does the store make, and is it growing?
2. Which markets and customers drive that revenue?
3. How dependent is the business on a few customers?
4. Which genres and artists earn the most, and how much of the catalogue earns nothing?

## Dataset

| Item | Count |
|---|---|
| Customers | 59 |
| Invoices | 412 |
| Invoice lines | 2,240 |
| Tracks | 3,503 |
| Albums / Artists / Genres | 347 / 275 / 25 |

The last invoice is dated 22 Dec 2025, so December 2025 is a partial month.

## How to Reproduce

1. Create the database by running `data/Chinook_MySql.sql` in MySQL (it creates the `chinook` database and loads all tables).
2. Run the analysis files in `sql/` in order, from `01_data_exploration.sql` to `06_advanced_analysis.sql`.
3. Open `dashboard/chinook_dashboard.pbix` in Power BI Desktop. The data is already stored inside the file, so no database connection is needed to view it.

The data comes from the open-source Chinook sample database. See `data/README.md` for the source.

## Data Checks (SQL)

Files `01_data_exploration.sql` and `02_data_validation.sql` were run before any analysis:

- No duplicate customer, invoice or track IDs.
- Invoice total ($2,328.60) equals the line-item total ($2,328.60), with 0 mismatched invoices.
- 0 invoices without line items, 0 invoices without a customer, 0 invoice lines without a track, 0 duplicate emails.
- Missing values appear only in optional fields (Company 49 of 59, State 29, PostalCode 4, Phone 1, Composer 977 of 3,503 tracks), which the analysis does not use.

## Key Findings

**Sales & revenue**
- Total revenue is **$2,328.60** across 412 invoices (average invoice **$5.65**).
- Yearly revenue is flat: $449.46, $481.45, $469.58, $477.53 and $450.58 (2021 to 2025).
- 2025 revenue fell **5.64%** vs 2024. The USA fell **$42.84 (-33.47%)**, from $127.98 to $85.14, while all other countries combined grew **4.55%**.
- The USA is the largest market at **$523.06 (22.46%)** of revenue.

**Customers & markets**
- Revenue is not concentrated: the top 10 of 59 customers bring **19.38%** ($451.20).
- The top 10 customers each spent $42.62 to $49.62. The top 5 markets average $38.00 to $40.24 per customer.
- 46 to 47 customers are active every year. The USA has the most customers (13), followed by Canada (8).
- Existing customers are not growing: spend per active customer stayed between **$9.77 and $10.47** a year and invoices per customer between **1.74 and 1.80** (Q4 in `04_customer_analysis.sql`). Invoices were 83 every year from 2021 to 2024 and 80 in 2025.

**Products & catalogue**
- **43.36% of the catalogue (1,519 of 3,503 tracks) has never been sold.**
- No track sold more than 2 units, and 87.10% of sold tracks sold exactly once. There are no hit tracks.
- Rock brings **35.50%** ($826.65) of revenue. Rock and Latin together bring 51.91%, and the top 4 genres bring 73.50%.
- The top 5 artists bring 21.57% of revenue (Iron Maiden is first at $138.60), so no single artist dominates.
- Never-sold tracks sit mostly in the largest genres: Rock 552, Latin 239, Metal 143. Rock's never-sold rate (42.56%) is close to the catalogue average (43.36%), so this is a catalogue-wide issue, not a Rock problem (Q9 in `05_product_genre.sql`).

## What I Would Recommend

| Finding | Suggested action |
|---|---|
| Revenue has been flat for five years | Look for growth in new customers and higher spend per customer, not only existing buyers |
| The USA fell 33.47% in 2025 (21 to 16 invoices, average invoice $6.09 to $5.32) | Investigate USA customers first and test re-engagement |
| Only 46 to 47 of 59 customers are active each year | Win back inactive customers |
| Spend per customer (about $10 a year) and purchase frequency (about 1.8 invoices a year) are flat | Raise frequency and basket size, for example re-engagement messages and bundles or offers. Test any discount on a small group first, because this data cannot show whether a discount would raise revenue |
| 43.36% of tracks never sold | Review why they never sold (discoverability, playlists, pricing) before buying more content |
| Revenue is spread across customers and artists | Low dependence on any single customer or artist, which is a strength |

These are hypotheses from a single sample dataset, not proven causes.

**Illustration of the opportunity:** if each of the 46 active customers made just 0.1 more invoices a year at the 2025 average invoice of $5.63, revenue would rise by about $25.90, roughly 5.7% of 2025 revenue ($450.58). This is a simple what-if, not a forecast.

## SQL Files

| File | Purpose |
|---|---|
| `01_data_exploration.sql` | Table sizes, duplicates, missing values |
| `02_data_validation.sql` | Revenue reconciliation, orphan and duplicate checks, date range |
| `03_sales_revenue.sql` | Revenue totals, yearly and country trends |
| `04_customer_analysis.sql` | Customer spending, concentration, markets |
| `05_product_genre.sql` | Track sales distribution, artists, genres, never-sold tracks |
| `06_advanced_analysis.sql` | Window functions: top country per year, cumulative revenue, customer ranking per country |

SQL used: joins, anti-joins, CTEs, subqueries, window functions (RANK, DENSE_RANK, LAG, running totals).

## Power BI

- 3 pages: Executive Overview, Customers & Markets, Products & Catalogue.
- DAX measures include year-over-year comparisons (SAMEPERIODLASTYEAR), Top 10 Customer Share % (TOPN), and Never Sold Tracks / Never Sold %.
- Revenue by genre uses `SUMX(InvoiceLine, UnitPrice * Quantity)` on invoice-line level.
- Year and Country slicers are not synced between pages. Catalogue counts on the Products page are all-time.

## Limitations

- Chinook is a sample dataset covering 59 customers and about 5 years, so the findings show the method, not a real business.
- The data is unusually uniform (for example, 58 of 59 customers made exactly 7 invoices, and there were 83 invoices a year from 2021 to 2024). Real data is usually less regular, so patterns here are cleaner than they would be in practice.
- The USA decline in 2025 is based on small numbers (21 invoices in 2024 and 16 in 2025), so treat the cause as a hypothesis.
- The data has revenue only, with no costs or margins, so it cannot show whether unsold tracks are costly or whether a discount would be profitable.
- December 2025 is a partial month (data ends 22 Dec 2025).
- Some genres overlap (for example Metal and Alternative & Punk), so individual genre shares are slightly understated. Genres were not merged.

## Repository Structure

```
├── README.md
├── sql/
│   ├── 01_data_exploration.sql
│   ├── 02_data_validation.sql
│   ├── 03_sales_revenue.sql
│   ├── 04_customer_analysis.sql
│   ├── 05_product_genre.sql
│   └── 06_advanced_analysis.sql
├── data/
│   ├── README.md
│   └── Chinook_MySql.sql
├── dashboard/
│   └── chinook_dashboard.pbix
└── screenshots/
    ├── 01_executive_overview.png
    ├── 02_customers_and_markets.png
    └── 03_products_and_catalogue.png
```

## Author

**Garv Wadhwa** | [LinkedIn](https://www.linkedin.com/in/garv-wadhwa-data-analyst) | garvwadhwa2005@gmail.com
