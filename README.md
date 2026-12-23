# NYC Restaurant Health & Food Safety Analysis (SQL + Excel)

An end-to-end data analytics project examining **288,888** NYC DOHMH restaurant inspection records (`2015–2025`) using **PostgreSQL (pgAdmin)** for data cleaning and exploratory analysis, paired with an interactive **Microsoft Excel** dashboard.

## Dashboard Preview

![NYC Restaurant Food Safety Dashboard](Screenshot/dashboard.jpg)

---

## Tech Stack
* **Database & SQL:** PostgreSQL (pgAdmin) — `COPY` import (`DateStyle = 'MDY'`), `CASE WHEN` standardization, `FILTER` aggregations, `DATE_PART`, `GROUP BY` / `HAVING`, and `ctid` deduplication
* **Dashboard & Visualization:** Microsoft Excel — PivotTables, KPI Cards, Stacked Column, Horizontal Bar, `100% Stacked Bar`, and Line Chart

---

## Data Cleaning Summary (PostgreSQL)

Source dataset: **NYC Open Data — DOHMH New York City Restaurant Inspection Results** (`288,888` rows, `27` raw columns; raw CSV omitted from the repo due to file size). Dropped the unused blank `location_point1` column after import.

| Issue Found | Count | Action Taken |
| :--- | :---: | :--- |
| Missing `cuisine_description` | `3,699` | Replaced `NULL` with `'Unknown'` |
| Missing `grade` | `148,044` | Replaced `NULL` with `'Not Graded'` |
| Invalid `boro` (`'0'` or `NULL`) | `15` | Replaced with `'Unknown'` |
| Placeholder `inspection_date` (`1900-01-01`) | `3,699` | Converted to `NULL` (excluded from time-trend queries) |
| Missing `violation_code` | `5,851` | Kept as `NULL` (uninspected + clean inspections); filtered out of violation rankings |
| Inconsistent cuisine labels | `85` → **`75`** | Created `cuisine_clean` using `LIKE` + `CASE WHEN` (preserved raw `cuisine_description`) |
| Missing `score` | Kept `NULL` | Never filled with `0` (in NYC data, `0` = perfect score; valid range observed: **`0–175`**) |
| Exact duplicate records | **`6`** | Verified `score`/`inspection_type` first, then removed extras via `MIN(ctid)` |

---

## Key Performance Indicators (Overall)

| KPI | Value | Notes |
| :--- | :---: | :--- |
| **Total Violations** | **283,037** | Rows with cited violations |
| **Avg. Inspection Score** | **24.83** | Lower = better (`0–13` A, `14–27` B, `28+` C) |
| **Grade A %** | **76.32%** | Share of `A / B / C` graded records |
| **Grade C %** | **9.66%** | Share of `A / B / C` graded records |
| **Critical Violations %** | **54.11%** | Share marked `Critical` |

---

## Business Questions Answered in SQL (`SQL/SQL_Analysis.sql`)

1. **Top Violations & Hotspots:** Most common `violation_code` and `boro` combinations (`WHERE violation_code IS NOT NULL AND boro <> 'Unknown'`).
2. **Worst-Performing Cuisines:** Highest `AVG(score)` across `cuisine_clean` (`HAVING COUNT(*) >= 100` to avoid small-sample bias).
3. **Grades & Violations Across Boroughs and Time:** `DATE_PART('year', inspection_date)`, `AVG(score)`, `total_violations`, and `grade_a` / `grade_b` / `grade_c` counts using PostgreSQL `FILTER`.

---

## Key Insights

* **`10F` Leads All Violations:** **`10F`** accounts for **`40,037`** occurrences (nearly one-third of the Top 5 total of **`121,567`**), followed by **`08A` (`27,300`)**, **`06D` (`18,596`)**, **`02G` (`17,961`)**, and **`10B` (`17,673`)**. **Manhattan** drives the highest Top-5 volume (**`46,034`**, **`37.9%`**).
* **Raw Counts vs. Real Performance:** Despite high violation volume, **Manhattan** ranks **#2 in Grade A (`78.68%`)** behind **Staten Island (`80.30%` A, `5.70%` C, `22.0` avg. score)**. **Queens** performs worst across boroughs (**`26.3` avg. score**, **`72.76%` A**, **`11.66%` C**), followed by **Brooklyn (`25.4` avg. score)**.
* **Highest-Risk Cuisines:** **Bangladeshi (`41.8`)**, **African (`35.7`)**, **Pakistani (`34.9`)**, **Filipino (`34.5`)**, and **Southwestern (`33.5`)** all average well into **Grade C (`28+`)** territory.
* **2025 Rebound:** Grade A dipped sharply in **2020 (`66.30%` A, `14.67%` C)**, slid from **2022–2024 (`79.67%` → `73.66%` A)**, and rebounded **+5.1 percentage points** in **2025 (`78.74%` A, `8.80%` C)**.

---

## Recommendations for NYC

1. **Inspections:** Prioritize follow-ups and inspection frequency in **Queens (`26.3` avg. score, `11.66%` C)** and **Brooklyn (`25.4`)**, alongside targeted spot-checks in **Manhattan** high-volume corridors (`37.9%` of Top-5 violations).
2. **Policies:** Tighten re-inspection timelines for **Grade C** establishments and repeat **Critical** / pest violations (**`54.11%`** critical overall; **`08A`** = `27,300` cases), while sustaining the practices behind **2025's Grade A rebound (`78.74%`)**.
3. **Education:** Deliver free, multilingual pre-inspection checklists and workshops focused on preventing **`10F` (`40,037`)** and **`08A` (`27,300`)**, prioritizing outreach to the 5 highest-scoring cuisine communities (**Bangladeshi, African, Pakistani, Filipino, Southwestern**).

---

## Repository Structure

```text
nyc_restaurant_food_safety_analysis/
├── Excel Dashboard/
│   └── New York City Restaurant Inspection.xlsx
├── SQL/
│   └── SQL_Analysis.sql
├── Screenshot/
│   ├── dashboard.jpg
│   └── New_York_City_Restaurant_Inspection.pdf
└── README.md
```

---

## How to Run

1. **SQL:** Download the DOHMH New York City Restaurant Inspection Results CSV from **NYC Open Data**, create the `restaurant_inspections` table, import with `SET datestyle = 'MDY';`, and run `SQL/SQL_Analysis.sql` in PostgreSQL / pgAdmin.
2. **Excel:** Open `Excel Dashboard/New York City Restaurant Inspection.xlsx` in Microsoft Excel to explore the PivotTables, KPI cards, and dashboard visuals (or view the PDF report in `Screenshot/`).
