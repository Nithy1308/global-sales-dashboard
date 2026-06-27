# 📊 Global Sales Performance Dashboard — Power BI

> An end-to-end Business Intelligence project covering SQL, Power Query, Star Schema Data Modeling, DAX measures, and interactive Power BI visuals.

---

## 🗂️ Project Structure

```
global-sales-dashboard/
│
├── dataset/
│   ├── sales_data.csv          ← 2,000-row synthetic dataset (18 columns)
│   └── generate_dataset.py     ← Python script that generated the data
│
├── sql/
│   └── queries.sql             ← Star schema DDL + all analytical SQL queries
│
├── dax/
│   └── measures.dax            ← All DAX measures used in the Power BI report
│
├── docs/
│   ├── data_dictionary.md      ← Column definitions & data types
│   ├── star_schema.md          ← Schema design explanation
│   └── interview_prep.md       ← Answers to common Power BI interview questions
│
├── screenshots/
│   └── dashboard_preview.png   ← Dashboard screenshot (add yours here)
│
└── README.md
```

---

## 📋 Project Overview

| Item | Detail |
|------|--------|
| **Tool** | Microsoft Power BI Desktop |
| **Dataset** | Synthetic sales data — 2,000 transactions, Jan–Dec 2024 |
| **Rows** | 2,000 |
| **Columns** | 18 |
| **Pages** | Overview · Region Drill · Product Drill · Rep Performance |

---

## 📁 Dataset — `sales_data.csv`

### Columns

| # | Column | Type | Description |
|---|--------|------|-------------|
| 1 | SaleID | INT | Unique transaction ID |
| 2 | Date | DATE | Transaction date (YYYY-MM-DD) |
| 3 | Month | TEXT | Month name (January … December) |
| 4 | Year | INT | Year (2024) |
| 5 | Quarter | TEXT | Q1 / Q2 / Q3 / Q4 |
| 6 | Region | TEXT | Americas · EMEA · APAC · LATAM |
| 7 | Country | TEXT | 13 countries across 4 regions |
| 8 | Customer | TEXT | 20 unique customers |
| 9 | SalesRep | TEXT | 10 sales representatives |
| 10 | Product | TEXT | 5 products |
| 11 | Category | TEXT | Software · Cloud · Analytics · Integration · Services |
| 12 | Quantity | INT | Units sold (1–50) |
| 13 | UnitPrice | DECIMAL | Price per unit ($200–$8,000) |
| 14 | Discount | DECIMAL | 0 / 0.05 / 0.10 / 0.15 |
| 15 | Sales | DECIMAL | Quantity × UnitPrice × (1 − Discount) |
| 16 | COGS | DECIMAL | Cost of Goods Sold (55–72% of Sales) |
| 17 | Profit | DECIMAL | Sales − COGS |
| 18 | ProfitMargin% | DECIMAL | Profit ÷ Sales × 100 |

### Quick Stats (full dataset)

| Metric | Value |
|--------|-------|
| Total Sales | ~$201M |
| Total Profit | ~$73M |
| Avg Profit Margin | ~36.5% |
| Transactions | 2,000 |
| Date Range | Jan 1 – Dec 31, 2024 |
| Regions | 4 |
| Countries | 13 |
| Customers | 20 |
| Products | 5 |
| Sales Reps | 10 |

---

## 🔷 Data Modeling — Star Schema

```
                    ┌──────────────┐
                    │  Dim_Date    │
                    │  DateKey PK  │
                    └──────┬───────┘
                           │
┌──────────────┐    ┌──────┴───────────┐    ┌──────────────────┐
│  Dim_Product │    │   Fact_Sales     │    │  Dim_Customer    │
│  ProductKey  ├────┤  SaleID PK       ├────┤  CustomerKey PK  │
│  ProductName │    │  DateKey FK      │    │  CustomerName    │
│  Category    │    │  ProductKey FK   │    │  Region          │
└──────────────┘    │  CustomerKey FK  │    │  Country         │
                    │  SalesRepKey FK  │    └──────────────────┘
┌──────────────┐    │  Quantity        │
│  Dim_SalesRep├────┤  UnitPrice       │
│  SalesRepKey │    │  Discount        │
│  SalesRepName│    │  Sales           │
└──────────────┘    │  COGS            │
                    │  Profit          │
                    │  ProfitMargin    │
                    └──────────────────┘
```

**Why Star Schema?**
- Single fact table = fast aggregations
- Each dimension = independent filter context
- DAX time intelligence works natively with Dim_Date
- Minimal joins = better query performance

---

## 📐 Power Query Steps

1. **Load CSV** → `Get Data > Text/CSV`
2. **Set data types** → Date, Decimal, Text, Integer
3. **Add columns:**
   - `Month Number` = `Date.Month([Date])`
   - `Week Number` = `Date.WeekOfYear([Date])`
   - `Is Weekend` = `Date.DayOfWeek([Date]) >= 5`
4. **Filter nulls** → Remove any blank SaleID rows
5. **Split into dimension tables** using `Reference` (not Duplicate):
   - `Dim_Product` → distinct ProductName, Category
   - `Dim_Customer` → distinct Customer, Region, Country
   - `Dim_SalesRep` → distinct SalesRep
   - `Dim_Date` → generated date table via DAX (`CALENDARAUTO()`)
6. **Create surrogate keys** → Index column on each dimension

---

## 📊 KPIs & Visuals

### Page 1 — Overview

| Visual | Type |
|--------|------|
| Total Sales | KPI Card |
| Total Profit | KPI Card |
| Profit Margin % | KPI Card |
| Sales Growth % | KPI Card |
| Monthly Sales Trend | Line/Bar Combo |
| Sales by Region | Donut Chart |
| Sales by Product | Clustered Bar |
| Region Slicer | Slicer |
| Year / Quarter Slicer | Slicer |

### Page 2 — Region Drill-through

- Map visual (country-level bubbles)
- Region vs. LY comparison bar
- Top customers per region

### Page 3 — Product Analysis

- Product revenue waterfall
- Category breakdown treemap
- Discount impact scatter plot

### Page 4 — Rep Performance

- Sales rep leaderboard table
- Quota attainment gauge
- Rep trend sparklines

---

## 🧮 Key DAX Measures

```dax
Total Sales = SUM(Fact_Sales[Sales])

Profit Margin % = DIVIDE([Total Profit], [Total Sales], 0)

LY Sales =
CALCULATE([Total Sales], SAMEPERIODLASTYEAR(Dim_Date[Date]))

Sales Growth % =
DIVIDE([Total Sales] - [LY Sales], [LY Sales], 0)

YTD Sales =
CALCULATE([Total Sales], DATESYTD(Dim_Date[Date]))

Customer Rank =
RANKX(ALL(Dim_Customer[CustomerName]), [Total Sales], , DESC, DENSE)

Top 10 Customers Flag =
IF([Customer Rank] <= 10, "Top 10", "Others")
```

See `/dax/measures.dax` for all 25+ measures.

---

## ⚡ Performance Optimizations Applied

| Technique | Reason |
|-----------|--------|
| Import Mode (not DirectQuery) | 10–100× faster visuals |
| Star schema (no snowflake) | Fewer joins, faster DAX |
| Dedicated Dim_Date table | Enables all time-intelligence functions |
| Disabled auto date/time | Reduces model size significantly |
| Minimized bi-directional relationships | Avoids ambiguous filter context |
| Used DIVIDE() not `/` | Avoids divide-by-zero errors |
| Aggregation with SUMMARIZECOLUMNS | Faster than SUMX on large tables |
| Removed unused columns in Power Query | Smaller in-memory footprint |

---

## 🚀 How to Run This Project

### Option A — Use the CSV directly in Power BI

1. Clone this repo: `git clone https://github.com/YOUR_USERNAME/global-sales-dashboard.git`
2. Open Power BI Desktop
3. `Get Data > Text/CSV` → select `dataset/sales_data.csv`
4. Follow Power Query steps above to split into dimension tables
5. Copy measures from `dax/measures.dax` into Power BI

### Option B — Regenerate the dataset

```bash
cd dataset
python3 generate_dataset.py
# Outputs: sales_data.csv (2,000 rows)
```

### Option C — Load into SQL Server

```sql
-- Run sql/queries.sql in SSMS or Azure Data Studio
-- Then connect Power BI to SQL Server via DirectQuery or Import
```

---

## 🛠️ Skills Demonstrated

`SQL` · `Power Query (M)` · `Data Modeling` · `Star Schema` · `DAX` · `Time Intelligence` · `KPI Design` · `Drill-through` · `Bookmarks` · `Conditional Formatting` · `Performance Tuning` · `Data Storytelling`

---
