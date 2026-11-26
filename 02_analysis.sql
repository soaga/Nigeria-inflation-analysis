-- ============================================================================
-- STEP 2 — The analysis
--
-- These are the queries that produce every number in the dashboard.
-- Run them in order. Each one has a comment explaining what question it answers.
--
-- Author: Soaga Sherifdeen Olanrewaju  ·  github.com/soaga
-- ============================================================================


-- ---------------------------------------------------------------------------
-- Q1. What was the inflation rate each year?
--
-- Inflation is NOT stored in the table. It is calculated from the CPI index.
-- LAG() pulls the previous year's CPI, so:
--     inflation = (this year CPI / last year CPI - 1) * 100
--
-- 2015 returns NULL because there is no 2014 row to compare against.
-- ---------------------------------------------------------------------------
SELECT
    year,
    cpi_index,
    LAG(cpi_index) OVER (ORDER BY year)                          AS previous_cpi,
    ROUND((cpi_index / LAG(cpi_index) OVER (ORDER BY year) - 1) * 100, 2)
                                                                  AS inflation_pct
FROM nigeria_macro
ORDER BY year;


-- ---------------------------------------------------------------------------
-- Q2. The same calculation, written as a self-join.
--
-- Same answer, different technique. Included to show both approaches:
-- LAG() is cleaner, the self-join works on older databases without window functions.
-- ---------------------------------------------------------------------------
SELECT
    c.year,
    ROUND((c.cpi_index / p.cpi_index - 1) * 100, 2) AS inflation_pct
FROM nigeria_macro c
JOIN nigeria_macro p ON p.year = c.year - 1
ORDER BY c.year;


-- ---------------------------------------------------------------------------
-- Q3. How much did the naira lose against the dollar, compared with 2015?
--
-- FIRST_VALUE() anchors the comparison to 2015. This gives 689% by 2025,
-- meaning one dollar cost almost 8x more naira than it did a decade earlier.
-- ---------------------------------------------------------------------------
SELECT
    year,
    fx_usd AS naira_per_usd,
    ROUND((fx_usd / FIRST_VALUE(fx_usd) OVER (ORDER BY year) - 1) * 100, 2)
        AS depreciation_pct
FROM nigeria_macro
ORDER BY year;


-- ---------------------------------------------------------------------------
-- Q4. Which years were the worst for inflation?
--
-- RANK() orders years from highest to lowest inflation.
-- 2024 ranks #1 at 33.24%.
--
-- NOTE: a window function cannot sit inside another window function's ORDER BY,
-- so the inflation calculation goes in a CTE first, then RANK() is applied on top.
-- ---------------------------------------------------------------------------
WITH yearly AS (
    SELECT
        year,
        ROUND((cpi_index / LAG(cpi_index) OVER (ORDER BY year) - 1) * 100, 2) AS inflation_pct
    FROM nigeria_macro
)
SELECT
    year,
    inflation_pct,
    RANK() OVER (ORDER BY inflation_pct DESC) AS worst_rank
FROM yearly
WHERE inflation_pct IS NOT NULL
ORDER BY worst_rank
LIMIT 5;


-- ---------------------------------------------------------------------------
-- Q5. How many years had inflation above 20%?
--
-- SUM(CASE WHEN ...) counts without filtering. If I had used
-- WHERE inflation > 20, I would lose the other rows and could not report
-- "3 out of 10 years" — only "3 years".
-- ---------------------------------------------------------------------------
SELECT
    COUNT(*)                                                  AS years_measured,
    SUM(CASE WHEN inflation_pct > 20 THEN 1 ELSE 0 END)        AS years_above_20pct,
    ROUND(100 * SUM(CASE WHEN inflation_pct > 20 THEN 1 ELSE 0 END)
                / COUNT(*), 1)                                 AS pct_of_years,
    ROUND(MAX(inflation_pct), 2)                              AS peak_inflation
FROM (
    SELECT year,
           (cpi_index / LAG(cpi_index) OVER (ORDER BY year) - 1) * 100 AS inflation_pct
    FROM nigeria_macro
) AS t
WHERE inflation_pct IS NOT NULL;


-- ---------------------------------------------------------------------------
-- Q6. THE KEY FINDING — did inflation lead the currency, or follow it?
--
-- Split the decade at 2022 and compare the two halves.
--
-- Result: inflation nearly doubled (14.96% -> 26.97%) while the average
-- exchange rate moved far more slowly. Inflation was already rising before
-- the naira broke in 2023.
-- ---------------------------------------------------------------------------
SELECT
    CASE WHEN year <= 2022 THEN '2015-2022' ELSE '2023-2025' END AS period,
    ROUND(AVG(inflation_pct), 2)   AS avg_inflation,
    ROUND(AVG(fx_usd), 2)          AS avg_naira_per_usd,
    COUNT(*)                       AS years
FROM (
    SELECT year, fx_usd,
           (cpi_index / LAG(cpi_index) OVER (ORDER BY year) - 1) * 100 AS inflation_pct
    FROM nigeria_macro
) AS t
WHERE inflation_pct IS NOT NULL
GROUP BY CASE WHEN year <= 2022 THEN '2015-2022' ELSE '2023-2025' END
ORDER BY period;


-- ---------------------------------------------------------------------------
-- Q7. The growth paradox — did the economy grow while people got poorer?
--
-- GDP grew in most years, but growth was below inflation. When GDP growth
-- is lower than inflation, the average person's real income falls even
-- though the economy is "growing".
-- ---------------------------------------------------------------------------
SELECT
    year,
    ROUND(inflation_pct, 2)                        AS inflation_pct,
    gdp_growth,
    ROUND(gdp_growth - inflation_pct, 2)            AS real_growth_gap,
    CASE
        WHEN gdp_growth < 0            THEN 'Economy shrank'
        WHEN gdp_growth < inflation_pct THEN 'Grew, but people got poorer'
        ELSE 'Genuine real growth'
    END                                             AS what_it_means
FROM (
    SELECT year, gdp_growth,
           (cpi_index / LAG(cpi_index) OVER (ORDER BY year) - 1) * 100 AS inflation_pct
    FROM nigeria_macro
) AS t
WHERE inflation_pct IS NOT NULL
ORDER BY year;


-- ---------------------------------------------------------------------------
-- Q8. What is NGN 100 from 2015 worth in each later year?
--
-- The headline number. Divide the 2015 CPI by each later year's CPI.
-- 2015 = 100. By 2025 it is worth 18.47 — 81.5% of its value gone.
-- ---------------------------------------------------------------------------
SELECT
    year,
    ROUND(100 * FIRST_VALUE(cpi_index) OVER (ORDER BY year) / cpi_index, 2)
        AS value_of_100_naira_from_2015
FROM nigeria_macro
ORDER BY year;
