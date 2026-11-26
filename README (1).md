# Nigeria: Inflation, the Naira, and the Cost of Living (2015–2025)

An analysis of Nigeria's macroeconomic decade in **SQL** and **Power BI** — what happened to
inflation, what happened to the naira, and what that did to the value of an ordinary Nigerian's
money.

**The headline: ₦100 in 2015 buys what ₦18.47 buys today.** 81.5% of its value is gone.

---

## The dashboard

![Nigeria Inflation Dashboard](powerbi/dashboard.png)

> **Live dashboard:** add your Power BI "Publish to web" link here

Four KPI cards across the top, two line charts showing the shape of each series, and a combo chart
at the bottom that carries the argument. Data reads from a MySQL table, so the calculations happen
in SQL and Power BI presents the result.

---

## Key findings

| Finding | Number |
|---|---|
| Peak annual inflation | **33.24%** (2024) |
| Average inflation, 2015–2022 | **14.96%** |
| Average inflation, 2023–2025 | **26.97%** — nearly double |
| Naira per USD, 2015 → 2025 | **₦192.44 → ₦1,518.38** |
| Total depreciation, 2015–2025 | **689%** |
| Value of ₦100 (2015) in 2025 | **₦18.47** |
| Years above 20% inflation | **3 of 10** |
| Average GDP growth, same period | **1.49%** |

### The finding that surprised me

The conventional story is that naira depreciation *caused* the inflation. The data does not
support that as the primary driver:

- **Inflation was already rising from 2021** — 16.95% in 2021, 18.85% in 2022 — while the
  exchange rate was essentially flat (₦401 → ₦426).
- **The naira only broke in 2023**, moving ₦426 → ₦645 (+51%), then ₦1,479 in 2024 (+129%).

So the sequence was **inflation first, currency second.** Domestic drivers — food prices, energy,
insecurity in farming regions — were already pushing prices up two years before the FX shock
arrived. The 2023 devaluation compounded an existing problem rather than starting it.

That distinction matters for policy. If you believe devaluation caused inflation, you tighten
monetary policy and wait. If inflation preceded it, you have a supply-side problem that interest
rates alone will not fix.

### The growth paradox

Nigeria averaged only **1.49% GDP growth** across the decade — below population growth for most of
it. The economy contracted in 2016 (−1.62%) and 2020 (−6.37%). So Nigerians lived through a decade
of *rising prices and falling real income at the same time*. In per-capita terms the country got
poorer even in years when GDP grew.

---

## The SQL

The analysis runs in MySQL. **Inflation is not stored in the table — it is calculated from the CPI
index**, so every number is auditable from raw data.

```sql
-- Q1. Inflation rate each year, from the CPI index
SELECT
    year,
    cpi_index,
    LAG(cpi_index) OVER (ORDER BY year) AS previous_cpi,
    ROUND((cpi_index / LAG(cpi_index) OVER (ORDER BY year) - 1) * 100, 2) AS inflation_pct
FROM nigeria_macro
ORDER BY year;
```

Check it by hand: 2024 CPI is 699.39, 2023 is 524.91.
`699.39 / 524.91 - 1 = 0.3324` → **33.24%**.

**Why compute it instead of using the published rate?** Because a published rate can be revised or
defined on a different base. Recomputing from the index means anyone reading this can reproduce the
number from the raw data — and it let me verify the published figure independently.

The full set of eight queries is in [`sql/02_analysis.sql`](sql/02_analysis.sql), covering:

- year-over-year inflation via `LAG()` **and** via a self-join (two techniques, same answer)
- cumulative depreciation anchored with `FIRST_VALUE()`
- ranking the worst inflation years with `RANK()` over a CTE
- counting years above the 20% threshold with conditional aggregation
- the before/after-2022 comparison that produces the key finding
- the growth paradox: GDP growth minus inflation, with a plain-language interpretation
- what ₦100 from 2015 is worth in each later year

---

## Repository structure

```
nigeria-inflation-analysis/
├── README.md
├── sql/
│   ├── 01_load_data.sql        # creates the table, inserts all 11 years
│   └── 02_analysis.sql         # 8 queries — every number in the dashboard
├── powerbi/
│   ├── BUILD_GUIDE.md          # step-by-step: measures, visuals, layout
│   └── dashboard.png           # screenshot
├── data/
│   └── nigeria_macro_2015_2026.csv
├── charts/                     # static versions of the same analysis
└── python/                     # optional: the API pipeline that produced the CSV
    ├── fetch_data.py
    └── analysis.py
```

**Start with `sql/01_load_data.sql`**, then `sql/02_analysis.sql`, then `powerbi/BUILD_GUIDE.md`.

---

## Method

1. **Acquisition** — `python/fetch_data.py` queries the World Bank API v2 for five Nigerian
   indicators, with retry and backoff, and writes a tidy CSV. *(Optional step — the CSV is already
   in this repo, so you can start from SQL.)*
2. **Load** — `sql/01_load_data.sql` creates the table and inserts 11 years.
3. **Analysis** — `sql/02_analysis.sql` produces every figure in the dashboard.
4. **Presentation** — Power BI reads the table and renders the KPI cards and charts.
5. **Validation** — derived inflation is cross-checked against World Bank published annual rates;
   the series agree to within rounding.

---

## Data source

World Bank Open Data — Nigeria, indicators `FP.CPI.TOTL`, `PA.NUS.FCRF`,
`NY.GDP.MKTP.KD.ZG`, `SP.POP.TOTL`, `SL.UEM.TOTL.ZS`. Licence CC BY-4.0. Retrieved November 2026.

---

## Limitations

- **Annual averages hide the peaks.** Nigeria's monthly inflation reached higher than the annual
  average shown here. Monthly data would sharpen this analysis considerably.
- **Official exchange rate is not the street rate.** The parallel market traded well above the
  official rate throughout this period, so real depreciation for most Nigerians was larger than 689%.
- **CPI is national.** Inflation varies sharply by state and by rural/urban split; the national
  average understates the experience in the worst-affected areas.
- **No causal identification.** The inflation/FX sequencing is descriptive — it shows order, not
  mechanism. A causal claim would need a structural model.
- **Unemployment data is patchy for Nigeria**, so it is included but not relied upon.

---

## What I'd do next

- **Monthly data.** The annual series flattens the 2023–2024 shock into two points. Monthly CPI
  would show the actual trajectory around the June 2023 float.
- **Food inflation split out separately.** Food is the largest weight in Nigeria's CPI basket and
  the most politically sensitive. Splitting it would explain *who* was hit hardest.
- **State-level breakdown.** The NBS publishes CPI by state — a geographic dashboard is the natural
  next Power BI page.

---

*Built by Soaga Sherifdeen Olanrewaju — [github.com/soaga](https://github.com/soaga)*
