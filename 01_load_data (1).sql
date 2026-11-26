-- ============================================================================
-- STEP 1 — Create the table and load the data
--
-- Run this first. It creates the table and inserts all 11 years.
-- MySQL 8.0+  (also works in MariaDB, PostgreSQL with minor syntax changes)
--
-- Data: World Bank Open Data, Nigeria, 2015-2025  (CC BY-4.0)
-- ============================================================================

DROP TABLE IF EXISTS nigeria_macro;
CREATE TABLE nigeria_macro (
    year              INT           PRIMARY KEY,
    cpi_index         DECIMAL(10,2) NOT NULL COMMENT 'Consumer price index, 2010 = 100',
    fx_usd            DECIMAL(12,2) NOT NULL COMMENT 'Naira per US dollar, period average',
    gdp_growth        DECIMAL(6,2)  COMMENT 'Annual GDP growth, %',
    population        BIGINT        COMMENT 'Total population',
    unemployment      DECIMAL(5,2)  COMMENT '% of total labour force'
);

INSERT INTO nigeria_macro
    (year, cpi_index, fx_usd,  gdp_growth, population, unemployment)
VALUES
    (2015, 158.93,   192.44,    2.65,  190671878,  4.13),
    (2016, 183.88,   253.49,   -1.62,  195443700,  4.50),
    (2017, 214.23,   305.79,    0.81,  200254579,  4.83),
    (2018, 240.14,   306.08,    1.92,  204938755,  5.07),
    (2019, 267.51,   306.92,    2.21,  209485641,  5.21),
    (2020, 302.94,   358.81,   -6.37,  213996181,  5.71),
    (2021, 354.30,   401.15,    1.11,  218529286,  5.40),
    (2022, 421.07,   425.98,    4.32,  223150896,  3.83),
    (2023, 524.91,   645.19,    3.32,  227882945,  3.07),
    (2024, 699.39,  1478.97,    4.07,  232679478,  3.04),
    (2025, 860.32,  1518.38,    4.01,  237527782,  3.06);

-- Quick check that everything loaded
SELECT COUNT(*) AS rows_loaded, MIN(year) AS first_year, MAX(year) AS last_year
FROM nigeria_macro;

USE nigeria_analysis;
SHOW TABLES;
SELECT * FROM nigeria_macro ORDER BY year;

SHOW DATABASES;


SELECT TABLE_SCHEMA, TABLE_NAME, TABLE_ROWS
FROM information_schema.TABLES
WHERE TABLE_NAME = 'nigeria_macro';


