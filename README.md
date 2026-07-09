# Ghana Import Trade Analysis(2021-2025)
### Partner Concentration, Regional Shifts & Trend Insights - SQL + Tableau

![Project Status](https://img.shields.io/badge/Status-Complete-brightgreen)
![Tools](https://img.shields.io/badge/Tools-Excel%20%7C%20SSMS%20%7C%20Tableau-blue)
![Datasets](https://img.shields.io/badge/DataSource-UNComtrade%2B-orange)
![Period](https://img.shields.io/badge/Period-2021--2025-lightgrey)

---
## 📌 Project Overview

This project analyzes Ghana's import trade with the rest of the world between 2021 and 2025, using UN Comtrade partner-reported ("mirror") trade data. It was built end-to-end — from raw CSV cleanup through SQL Server analysis to an interactive Tableau dashboard — to answer a real business/policy question:

> **How has Ghana's import profile shifted over 5 years, which trading partners matter most, and where does that concentration create risk?**

Every step is documented below and in `(https://github.com/dreamsss126/Ghana-Trade-Analysis/blob/main/steps_log.md)`, including the mistakes and fixes along the way — the goal is a project that's fully reproducible and honest about its process, not just a polished end result.

---
## 🧰 Tools Used

| Tool | Purpose |
|---|---|
|Microsoft Excel|Data cleaning|
| Microsoft SQL Server / SSMS | Data cleaning, consolidation, analytical queries (T-SQL) |
| Tableau (Public) | Interactive dashboard and visualization layer |
| UN Comtrade | Source data (public trade statistics) |

---

## 🗂️ Repository Structure

```
ghana-trade-analysis/
├── README.md                    
├── docs/
│   ├── steps_log.md              <- full chronological log, including issues & fixes
│   └── report.docx                <- written findings report
├── sql/
│   ├── 01_import_verification.sql
│   ├── 02_consolidation.sql
│   ├── 03_region_lookup_build.sql
│   ├── 04_analysis_top_partners.sql
│   ├── 05_analysis_yoy_growth.sql
│   ├── 06_analysis_concentration.sql
│   ├── 07_analysis_regional_rollup.sql
│   ├── 08_analysis_rank_shifts.sql
│   ├── 09_analysis_data_quality.sql
├── exports/
│   ├── yearly_totals.csv
│   ├── top15_concentration.csv
│   ├── regional_rollup.csv
│   └── rank_shifts.csv
└── dashboard/
    └── ghana_trade_dashboard.twbx  <- Tableau Public workbook
```

---
## 📊 Data Source

Five annual extracts from **UN Comtrade**, covering Ghana's import flow (**All Commodities** at aggregate level) with every reporting trade partner, 2021–2025.

| Year | Reporting Countries | Total Import Value (USD) | Notes |
|---|---|---|---|
| 2021 | 153 | $15.29B | Full year |
| 2022 | 151 | $21.08B | Full year |
| 2023 | 152 | $18.14B | Full year |
| 2024 | 131 | $16.03B | Full year |
| 2025 | 76  | $12.22B | Partial year — fewer countries reporting |

**Data quality note:** 100% of records are partner-reported, i.e data given by Ghana's partners in trade ("mirror") data — see `docs/steps_log.md` for the discussion.

Datasets : https://comtradeplus.un.org/TradeFlow?Frequency=A&Flows=M&CommodityCodes=TOTAL&Partners=288&Reporters=all&period=recent&AggregateBy=none&BreakdownMode=plus

---

## 🔑 Key Findings

1. **Concentration risk** — the top 5 trading partners account for **59–73%** of total import value in any given year; the top 10 account for **70–86%**.
2. **Regional shift** — Asia's share of Ghana's imports fell from a peak of **48% (2022)** to just **15% (2025 partial)**, while Europe's share rose from **33% to 68%** over the same period — driven substantially by Switzerland.
3. **Stable core partners** — China and the USA are the only countries to appear in the top 5 every single year.
4. **Emerging partners** — Brazil (rank #47 → #8), Türkiye (steady climb #21 → #7), and Uganda (rank #75 → #15) show sharp, sustained rank improvements.
5. **Commodity-routing pattern** — UAE spiked to #1 in 2022 (22.4% of all imports alone) then dropped out of the top 15 by 2024 — a pattern more consistent with commodity/re-export trade than organic demand growth.

Full detail, methodology, and recommendations are in (https://github.com/dreamsss126/Ghana-Trade-Analysis/blob/main/Ghana%20trade%20analysis%20report.pdf).

---

## 🛠️ Methodology — SQL Server (Phases 1–5)

### Phase 1 — Data Prep
Raw UN Comtrade CSVs had a formatting quirk: every data row had one trailing comma more than the header row, which silently shifts all columns by one on import. Fixed by stripping the trailing comma before loading. Trimmed each file to the relevant columns only using microsoft excel.

### Phase 2 — Load into SQL Server
Each cleaned CSV was imported into its own staging table (`tradedata2021`…`tradedata2025`) via the SSMS Import Wizard. Data types were verified with `sys.columns`/`sys.types` (not `INFORMATION_SCHEMA`, which returned empty results in this environment due to a table-name mismatch — a good example of why verifying beats assuming). All 5 tables were combined via `UNION ALL` into `dbo.trade_data_combined` (663 rows, verified against source row counts).

### Phase 3 — Enrichment
Built `dbo.Region_Lookup`, mapping all 165 distinct partner countries to one of 5 regions (Africa, Asia, Europe, Americas, Oceania), verified with a `LEFT JOIN ... WHERE region IS NULL` check (zero unmatched rows).

### Phase 4 — Analysis
Six analytical queries were built using window functions and CTEs:
- Top-N partners per year (`RANK()`)
- Year-over-year growth (`LAG()`, with `NULL`/divide-by-zero guards)
- Concentration analysis (running `SUM() OVER`)
- Regional rollup (`JOIN` to `Region_Lookup`)
- Rank-shift analysis (self-join across years)
- Data quality check — revealed **100% of rows are `isReported = 'FALSE'`** (mirror data), documented as a core limitation rather than treated as ground truth.

---

## 📈 Methodology — Tableau Dashboard (Phase 6)

Four SQL result sets were exported from SSMS to CSV and connected in Tableau to build four linked views, assembled into one dashboard.

| Sheet | Chart type | Purpose |
|---|---|---|
| **Import Share by Region** | Stacked area chart | Shows the Asia → Europe reversal over 2021–2025 |
| **Top Trading Partners** | Ranked bar chart, year-filterable | Top 10 partners by import value for a selected year |
| **Import Concentration by Top Partners** | Multi-line chart | Cumulative % of trade captured by rank 1–15, one line per year |
| **Top Partners Rank Shifts** | Highlight table (diverging color) | Year-over-year rank change per partner, surfacing risers (Brazil, Uganda, Türkiye) and fallers (UAE) |

**Notable build issues resolved along the way** documented in full in `https://github.com/dreamsss126/Ghana-Trade-Analysis/blob/main/Ghana%20trade%20analysis%20report.pdf`
- The concentration chart's `Partner Rank` field defaulted to a Measure (aggregated/summed) instead of a Dimension, collapsing 15 ranks into a single averaged point. Fixed by explicitly converting it to a Dimension before building the chart.
- A shared year filter, when applied uniformly across all 4 sheets, silently broke both the Concentration Curve and Rank Shifts charts (which need **all 5 years visible at once** to make their point) and distorted the Top Partners bar chart (which needs **exactly one year** to avoid summing values across years). Resolved by giving Top Partners its own independent, single-value year filter, while keeping a separate range-based filter for the other three sheets.

This kind of filter-scoping issue is usually common in multi-chart dashboard building — not every view should share every filter, and the fix is to think about what each specific chart needs to say, not to apply controls uniformly.

---
[![Ghana Trade Dashboard](https://public.tableau.com/static/images/Gh/GhanasImportTradeAnalysisDashboard2021-2025partialyeardata/GhanasTradeOverview/1.png)](https://public.tableau.com/app/profile/emmanuel.korankye/viz/GhanasImportTradeAnalysisDashboard2021-2025partialyeardata/GhanasTradeOverview#1)

---

## 🛠️ How to Reproduce

1. Clone this repo.
2. In SSMS, create a database and run the scripts in `(https://github.com/dreamsss126/Ghana-Trade-Analysis/blob/main/ghanaimportanalysis(2021-2025).sql)` **in numbered order** (01 → 10).
3. Export the results of scripts 04–09 as CSVs into `(https://github.com/dreamsss126/Ghana-Trade-Analysis/tree/main/exports)` (or use the ones already provided).
4. Open `(https://github.com/dreamsss126/Ghana-Trade-Analysis/blob/main/Ghana-trade-analysis-dash.png)` in Tableau, or connect Tableau directly to the CSVs in `(https://github.com/dreamsss126/Ghana-Trade-Analysis/tree/main/exports)` and rebuild using the chart guide above.

---
## ⚠️ Limitations

- **Mirror data**: all records reflect partner countries' reported exports to Ghana, not Ghana's own customs-reported imports.
- **2025 is a partial year** (76 of ~150 countries reporting) — not directly comparable year-over-year.
- **Country-level only**: no product/commodity breakdown is available in this dataset.
- **CIF/FOB fields** were mostly incomplete and totally excluded from analysis.

---
## ✍️ Author

Built as a self-directed data analytics project applying SQL Server and Tableau to real-world UN Comtrade trade data — including full documentation of the build process, debugging, and design decisions.

---
[![X](https://img.shields.io/badge/X-000000?style=for-the-badge&logo=x&logoColor=white)](https://x.com/kwamedreams)
[![LinkedIn](https://img.shields.io/badge/LinkedIn-0A66C2?style=for-the-badge&logo=linkedin&logoColor=white)](https://linkedin.com/in/emmanuel-korankye)
[![Gmail](https://img.shields.io/badge/Gmail-D14836?style=for-the-badge&logo=gmail&logoColor=white)](mailto:ekorankye050@gmail.com)

---
