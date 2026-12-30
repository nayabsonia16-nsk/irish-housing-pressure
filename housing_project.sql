-- =====================================================================
-- Irish Housing Pressure Analysis
-- Author: Nayab Sonia
-- Question: Which Irish counties face the most housing pressure, and is
--           it driven by rising prices, rising rents, or too few new homes?
-- Tool: MySQL 8
-- =====================================================================


-- =====================================================================
-- STEP 1: IMPORT THE RAW DATA
-- Every column is loaded as text first, then converted in Step 2.
-- =====================================================================

SET GLOBAL local_infile = 1;
CREATE DATABASE IF NOT EXISTS housing;
USE housing;

-- House sales: Residential Property Price Register
DROP TABLE IF EXISTS ppr_raw;
CREATE TABLE ppr_raw (
  sale_date       VARCHAR(20),
  address         VARCHAR(300),
  county          VARCHAR(50),
  eircode         VARCHAR(20),
  price           VARCHAR(40),
  not_full_market VARCHAR(10),
  vat_exclusive   VARCHAR(10),
  description     VARCHAR(120),
  size_desc       VARCHAR(120)
);
LOAD DATA LOCAL INFILE 'C:/housing/ppr_all.csv'
INTO TABLE ppr_raw
CHARACTER SET latin1
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES;

-- Rents: CSO table RIA02
DROP TABLE IF EXISTS rent_raw;
CREATE TABLE rent_raw (
  stat_code     VARCHAR(50),
  stat_label    VARCHAR(100),
  year_code     VARCHAR(20),
  rent_year     VARCHAR(20),
  bedrooms_code VARCHAR(50),
  bedrooms      VARCHAR(50),
  type_code     VARCHAR(50),
  property_type VARCHAR(50),
  location_code VARCHAR(50),
  location      VARCHAR(150),
  unit          VARCHAR(20),
  rent_value    VARCHAR(30)
);
LOAD DATA LOCAL INFILE 'C:/housing/rent.csv'
INTO TABLE rent_raw
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES;

-- New homes: CSO table NDQ05
DROP TABLE IF EXISTS completions_raw;
CREATE TABLE completions_raw (
  stat_code       VARCHAR(50),
  stat_label      VARCHAR(100),
  quarter_code    VARCHAR(20),
  quarter_name    VARCHAR(20),
  authority_code  VARCHAR(50),
  local_authority VARCHAR(100),
  unit            VARCHAR(20),
  homes           VARCHAR(30)
);
LOAD DATA LOCAL INFILE 'C:/housing/completions.csv'
INTO TABLE completions_raw
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES;

-- Check: 824,399 sales, 337,176 rent rows and 2,016 completions rows
SELECT (SELECT COUNT(*) FROM ppr_raw)         AS sales_rows,
       (SELECT COUNT(*) FROM rent_raw)        AS rent_rows,
       (SELECT COUNT(*) FROM completions_raw) AS completions_rows;


-- =====================================================================
-- STEP 2: CLEAN THE DATA
-- =====================================================================

-- 2a. Turn text into years and prices, keep full-market sales up to 2025,
--     and add 13.5% VAT to homes listed without it
DROP TABLE IF EXISTS sales;
CREATE TABLE sales AS
SELECT TRIM(county)                                AS county,
       YEAR(STR_TO_DATE(sale_date, '%d/%m/%Y'))    AS sale_year,
       IF(description LIKE 'New%', 1, 0)           AS is_new,
       CAST(REGEXP_REPLACE(price, '[^0-9.]', '') AS DECIMAL(14,2))
         * IF(vat_exclusive = 'Yes', 1.135, 1)     AS price_eur
FROM ppr_raw
WHERE not_full_market = 'No'
  AND RIGHT(sale_date, 4) <= '2025';

-- 2b. Remove the cheapest 1% and dearest 1% of each year
DROP TABLE IF EXISTS sales_clean;
CREATE TABLE sales_clean AS
SELECT county, sale_year, is_new, price_eur
FROM (SELECT s.*, PERCENT_RANK() OVER (PARTITION BY sale_year ORDER BY price_eur) AS pct
      FROM sales s) AS ranked
WHERE pct BETWEEN 0.01 AND 0.99;

-- 2c. One average rent per county per year
DROP TABLE IF EXISTS rent;
CREATE TABLE rent AS
SELECT location                          AS county,
       CAST(rent_year AS UNSIGNED)       AS rent_year,
       CAST(rent_value AS DECIMAL(8,2))  AS avg_monthly_rent
FROM rent_raw
WHERE property_type = 'All property types'
  AND bedrooms = 'All bedrooms'
  AND rent_value <> ''
  AND location IN (SELECT DISTINCT county FROM sales_clean);

-- 2d. New homes per county per year (31 local councils joined into 26 counties)
DROP TABLE IF EXISTS completions;
CREATE TABLE completions AS
SELECT CASE
         WHEN local_authority LIKE 'South Dublin%'  THEN 'Dublin'
         WHEN local_authority LIKE 'Fingal%'        THEN 'Dublin'
         WHEN local_authority LIKE 'D%Laoghaire%'   THEN 'Dublin'
         ELSE SUBSTRING_INDEX(local_authority, ' ', 1)
       END                                      AS county,
       CAST(LEFT(quarter_name, 4) AS UNSIGNED)  AS comp_year,
       SUM(CAST(homes AS UNSIGNED))             AS homes_built
FROM completions_raw
WHERE local_authority NOT IN ('Ireland', 'State')
  AND homes <> ''
GROUP BY county, comp_year;

-- Check: 714,031 clean sales, and 26 counties in all three tables
SELECT (SELECT COUNT(*) FROM sales_clean)               AS clean_sales,
       (SELECT COUNT(DISTINCT county) FROM sales_clean) AS sales_counties,
       (SELECT COUNT(DISTINCT county) FROM rent)        AS rent_counties,
       (SELECT COUNT(DISTINCT county) FROM completions) AS completions_counties;


-- =====================================================================
-- STEP 3: ANALYSE PRICES, RENTS AND NEW HOMES
-- =====================================================================

-- 3a. Average price and number of sales per county per year
CREATE OR REPLACE VIEW v_county_year AS
SELECT county, sale_year,
       COUNT(*)                    AS sales,
       ROUND(AVG(price_eur))       AS avg_price,
       ROUND(100 * AVG(is_new), 1) AS pct_new
FROM sales_clean
GROUP BY county, sale_year;

-- 3b. Price change from one year to the next
CREATE OR REPLACE VIEW v_growth AS
SELECT county, sale_year, avg_price,
       ROUND(100 * (avg_price / LAG(avg_price) OVER (PARTITION BY county ORDER BY sale_year) - 1), 1) AS growth_pct
FROM v_county_year;

-- 3c. Prices and rents side by side, with a year of rent as a % of the price
CREATE OR REPLACE VIEW v_yield AS
SELECT v.county, v.sale_year, v.avg_price, r.avg_monthly_rent,
       ROUND(100 * 12 * r.avg_monthly_rent / v.avg_price, 2) AS gross_yield_pct
FROM v_county_year v
JOIN rent r ON r.county = v.county AND r.rent_year = v.sale_year;

-- 3d. Homes sold for each new home built
CREATE OR REPLACE VIEW v_supply AS
SELECT v.county, v.sale_year, v.sales, c.homes_built,
       ROUND(v.sales / NULLIF(c.homes_built, 0), 1) AS sales_per_new_home
FROM v_county_year v
JOIN completions c ON c.county = v.county AND c.comp_year = v.sale_year;

-- 3e. Price and rent growth from 2019 to 2025
CREATE OR REPLACE VIEW v_measures AS
SELECT a.county,
       ROUND(100 * (b.avg_price / a.avg_price - 1), 1)               AS price_growth_pct,
       ROUND(100 * (b.avg_monthly_rent / a.avg_monthly_rent - 1), 1) AS rent_growth_pct
FROM v_yield a
JOIN v_yield b ON b.county = a.county
WHERE a.sale_year = 2019 AND b.sale_year = 2025;


-- =====================================================================
-- STEP 4: RANK THE COUNTIES
-- Each county is ranked on all three measures (1 = most pressure).
-- The three ranks are added together, so a lower score = more pressure.
-- =====================================================================

CREATE OR REPLACE VIEW v_pressure AS
SELECT r.*, price_rank + rent_rank + supply_rank AS pressure_score
FROM (SELECT m.county, m.price_growth_pct, m.rent_growth_pct, s.avg_sales_per_new_home,
             RANK() OVER (ORDER BY m.price_growth_pct DESC)       AS price_rank,
             RANK() OVER (ORDER BY m.rent_growth_pct DESC)        AS rent_rank,
             RANK() OVER (ORDER BY s.avg_sales_per_new_home DESC) AS supply_rank
      FROM v_measures m
      JOIN (SELECT county, AVG(sales_per_new_home) AS avg_sales_per_new_home
            FROM v_supply
            WHERE sale_year BETWEEN 2019 AND 2025
            GROUP BY county) s ON s.county = m.county) r;

-- THE ANSWER: the 5 counties under the most pressure
SELECT * FROM v_pressure ORDER BY pressure_score LIMIT 5;


-- =====================================================================
-- STEP 5: TEST HYPOTHESIS 2
-- Do prices and rents grow faster where new homes are scarcer?
-- =====================================================================

SELECT IF(supply_rank <= 13, 'Scarcer', 'Less scarce') AS new_homes,
       COUNT(*)                        AS counties,
       ROUND(AVG(price_growth_pct), 1) AS avg_price_growth,
       ROUND(AVG(rent_growth_pct), 1)  AS avg_rent_growth
FROM v_pressure
GROUP BY new_homes;


-- =====================================================================
-- STEP 6: EXPORT FOR POWER BI
-- =====================================================================

CREATE OR REPLACE VIEW v_dashboard AS
SELECT g.county, g.sale_year, v.sales, v.avg_price, v.pct_new, g.growth_pct,
       y.avg_monthly_rent, y.gross_yield_pct, s.homes_built, s.sales_per_new_home
FROM v_growth g
JOIN v_county_year v ON v.county = g.county AND v.sale_year = g.sale_year
JOIN v_yield y       ON y.county = g.county AND y.sale_year = g.sale_year
JOIN v_supply s      ON s.county = g.county AND s.sale_year = g.sale_year;

-- Saved as dashboard.csv
SELECT * FROM v_dashboard ORDER BY county, sale_year;

-- Saved as pressure.csv
SELECT * FROM v_pressure ORDER BY pressure_score;
