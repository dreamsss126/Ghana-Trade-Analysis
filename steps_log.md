# Steps Log — Ghana Import Trade Analysis

Chronological record of every step taken in this project, including issues encountered and how they were resolved. This is the "show your work" document — it's what makes the project reproducible and auditable.

---

## Phase 1 — Data Acquisition & Cleaning

- **Step 1**: Downloaded 5 CSV extracts from UN Comtrade (Ghana, Import flow, All Commodities), one file per year, 2021–2025.
- **Step 2**: Identified a formatting issue — every data row had one trailing comma more than the header row, which silently shifts all columns by one when read directly. Fixed by stripping the trailing comma from each CSV before import.
- **Step 3**: Trimmed each CSV down to the relevant columns only: `typeCode`, `freqCode`, `refPeriodId`, `refYear`, `reporterISO`, `reporterDesc`, `flowDesc`, `partnerDesc`, `cmdDesc`, `cifvalue`, `fobvalue`, `primaryValue`, `legacyEstimationFlag`, `isReported`, `isAggregate`. Dropped constant/empty columns.

## Phase 2 — Load into SQL Server (SSMS)

- **Step 4**: Imported each cleaned CSV into its own staging table, named `tradedata2021` … `tradedata2025`.
- **Step 5**: Verified column data types using `sys.columns`/`sys.types` (an initial attempt with `INFORMATION_SCHEMA.COLUMNS` returned empty results — traced to a table-name mismatch, not a real data issue; resolved by querying the actual table list via `sys.tables` first). Finding: `primaryValue`, `cifvalue`, `fobvalue` auto-imported as `float`; `refYear` as `smallint` — no manual casting required.
- **Step 6**: Discovered `isReported` and `isAggregate` imported as `nvarchar` text values (`'TRUE'`/`'FALSE'`) rather than `BIT`. Documented and handled downstream via string comparison instead of numeric casting.
- **Step 7**: Verified row counts per table matched source CSVs exactly: 153 / 151 / 152 / 131 / 76.
- **Step 8**: Consolidated all 5 tables into one using `UNION ALL` → `dbo.trade_data_combined` (663 rows total, confirmed against sum of individual counts).

## Phase 3 — Enrichment

- **Step 9**: Extracted the full distinct list of 165 reporting countries from `trade_data_combined`.
- **Step 10**: Built `dbo.Region_Lookup`, mapping all 165 countries to one of 5 regions (Africa, Asia, Europe, Americas, Oceania).
- **Step 11**: Verified the join with a `LEFT JOIN ... WHERE region IS NULL` check — confirmed zero unmatched rows before proceeding.

## Phase 4 — Analysis (T-SQL)

- **Step 12**: Top-N partners per year using `RANK() OVER (PARTITION BY refYear ORDER BY primaryValue DESC)`.
- **Step 13**: Year-over-year growth using `LAG()`, guarded against `NULL`/divide-by-zero for first-year and zero-value cases; restricted to partners that ranked top-10 in at least one year to avoid noise from small/volatile partners.
- **Step 14**: Concentration analysis using a running `SUM() OVER (... ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)` to compute cumulative % of total import value by partner rank. Findings: top 5 = 59–73% of trade, top 10 = 70–86%, peaking in 2022.
- **Step 15**: Regional rollup via `LEFT JOIN` to `Region_Lookup`, aggregated by year and region. Found Asia's share falling from 48% (2022) to 15% (2025 partial) while Europe rose from 33% to 68%.
- **Step 16**: Rank-shift analysis via self-join (`curr.refYear = prev.refYear + 1`). Surfaced Uganda (+60), Brazil (+39), Portugal (+32) as major one-year jumps, and UAE's rise-then-drop pattern.
- **Step 17**: Data quality check on `isReported` — found **100% of all 663 rows are `isReported = 'FALSE'`** across every year, meaning the entire dataset is mirror/estimated data rather than Ghana's own customs reporting. Documented as a limitation rather than treating figures as ground truth.

## Phase 5 — SQL Polish

- **Step 18**: Converted the concentration query into a reusable view: `dbo.vw_PartnerConcentration`.
- **Step 19**: Built a parameterized stored procedure: `dbo.sp_GetTopPartners (@Year, @TopN)` for repeatable top-N lookups.

## Phase 6 — Reporting

- **Step 20**: Findings written up into a full report (`docs/report.docx`) covering methodology, 5 key findings, recommendations, and limitations.
- **Step 21**: Query results for 4 core analyses (yearly totals, top-15 concentration, regional rollup, rank shifts) exported to CSV from SSMS for use in Tableau.

## Phase 7 — Tableau Dashboard Build

- **Step 22**: Connected Tableau to the first export (`regional_rollup.csv`). Initial connection showed generic field names (`F1`, `F2`, `F3`, `F4`) instead of real headers — root cause was Tableau not auto-detecting the header row on that particular text connection.
- **Step 23**: Incorrectly attempted to fix the header issue by renaming file extensions from `.csv` to `.json` in File Explorer. This does **not** convert file contents — it only relabels the file, which Tableau's JSON parser then tried to interpret as JSON structure, causing further field-mapping errors and character-encoding corruption (e.g., "Türkiye" was mangled to "TÃ¼rkiye" due to a Latin-1/UTF-8 mismatch introduced somewhere in the resave process).
- **Step 24**: Corrected approach: reconnected directly to the original, correctly UTF-8-encoded `.csv` files, and used the **"Field Names in First Row"** toggle (accessible via the small icon in the top-left corner of the data preview grid) to properly detect headers. This resolved both the field-naming and encoding issues cleanly.
- **Step 25**: Built the **Import Share by Region** stacked area chart (`refYear` on Columns, `pct_of_year_total` on Rows, `region` on Color, mark type Area).
- **Step 26**: Built the **Import Concentration by Top Partners** line chart. Hit a recurring issue where `partner_rank` defaulted to a Measure and was being aggregated (summed to 120, i.e., 1+2+...+15) instead of plotted as discrete rank steps — fixed by explicitly right-clicking `partner_rank` in the Data pane and selecting **Convert to Dimension** before building the chart, rather than only toggling Continuous/Discrete on the pill (which was not sufficient on its own). Also had to correct the mark type from the default (Bar, which stacked all 5 years and inflated the y-axis to a 0–500 range) to **Line**.
- **Step 27**: Built the **Top Partners Rank Shifts** highlight table (`reporterDesc` on Rows, `refYear` on Columns [discrete], `rank_change` on both Color and Text, mark type Square, diverging color palette centered at 0, sorted by sum of rank_change descending).
- **Step 28**: Built the **Top Trading Partners** ranked bar chart (`reporterDesc` on Rows, `SUM(primaryValue)` on Columns, filtered to top 10 by `partner_rank`, single-year filter on `refYear`).
- **Step 29**: Assembled all 4 sheets into one dashboard. Initially applied a single shared `refYear` filter to all sheets via "Apply to Worksheets → All Using This Data Source" — this broke the Concentration Curve and Rank Shifts views, both of which need **all 5 years visible simultaneously** to make their point, and also caused the Top Partners bar chart to sum `primaryValue` across all years when the filter was left in "All" state.
- **Step 30**: Resolved by giving **Top Partners** its own independent, single-value year filter ("Apply to Worksheets → Only This Worksheet"), while leaving a separate filter applied only to the sheets that share a data source appropriately. Final state: two distinct year controls on the dashboard, each clearly labeled for the chart(s) it governs.
- **Step 31**: Final polish — added dashboard title, relabeled ambiguous filter titles, added a data-source/limitations caption, fixed floating filter card overlap.

---

## Known Issues / Things to Watch If Revisiting This Project

- Table naming convention used: `tradedata` + year, no underscore (e.g., `tradedata2021`), while the consolidated table uses underscores (`trade_data_combined`) — inconsistent, but documented here to avoid confusion later.
- Uganda's and Brazil's large one-year rank jumps (2023) were flagged for manual verification against raw transaction values before being treated as durable trend signals — recommended as a follow-up if extending this analysis.
- **Renaming a file's extension does not convert its format.** This was the root cause of the JSON/encoding detour during the Tableau build — worth remembering for any future CSV/JSON handoff.
- When building multi-sheet dashboards with shared filters, always check whether each sheet's chart *type* requires "all categories visible" (e.g., trend lines, comparison tables) versus "one category at a time" (e.g., a ranked bar chart) before applying a filter globally. Applying one filter setting uniformly across sheets with different needs was the source of several hours of debugging in this project.
