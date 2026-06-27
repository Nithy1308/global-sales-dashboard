# Power BI Interview Prep — Global Sales Dashboard

---

## Q1: Explain Star Schema

**Short answer:**
A star schema organizes data into one central **Fact table** surrounded by multiple **Dimension tables**, connected via foreign keys. The diagram looks like a star.

**In this project:**

```
Fact_Sales (center)
  ├── Dim_Date       → filters by day, month, quarter, year
  ├── Dim_Product    → filters by product name, category
  ├── Dim_Customer   → filters by customer, region, country
  └── Dim_SalesRep   → filters by sales representative
```

**Why not Snowflake Schema?**
Snowflake normalizes dimension tables further (e.g., a separate Country table linked from Customer). Star schema keeps all attributes in one dimension — fewer joins, simpler DAX, faster performance in Power BI.

---

## Q2: Explain your DAX measures

### Layer 1 — Base aggregations
```dax
Total Sales = SUM(Fact_Sales[Sales])
Total Profit = SUM(Fact_Sales[Profit])
```
Use `SUM()` for simple column aggregations. These are the building blocks for all other measures.

### Layer 2 — Ratios (always use DIVIDE)
```dax
Profit Margin % = DIVIDE([Total Profit], [Total Sales], 0)
```
`DIVIDE()` returns 0 (or any alternate result) instead of an error when denominator is 0. Never use `/` directly.

### Layer 3 — Time Intelligence
```dax
LY Sales = CALCULATE([Total Sales], SAMEPERIODLASTYEAR(Dim_Date[Date]))

Sales Growth % = DIVIDE([Total Sales] - [LY Sales], [LY Sales], 0)

YTD Sales = CALCULATE([Total Sales], DATESYTD(Dim_Date[Date]))
```
`CALCULATE()` modifies the filter context — it's the most important DAX function. Time intelligence functions like `SAMEPERIODLASTYEAR` only work when Dim_Date has a continuous, unbroken date sequence.

### Layer 4 — Ranking
```dax
Customer Rank =
RANKX(ALL(Dim_Customer[CustomerName]), [Total Sales], , DESC, DENSE)
```
`ALL()` removes filters on the customer column so every customer is ranked against the full list, not just the visible ones.

---

## Q3: How did you improve report performance?

| Problem | Solution |
|---------|----------|
| Slow visuals | Switched to **Import Mode** — data cached in memory |
| Model too large | **Disabled Auto Date/Time** (File > Options > Data Load) |
| Unnecessary columns loaded | Used **Power Query to remove** unused columns before load |
| Slow cross-filter | **Removed bi-directional** relationships; used CROSSFILTER in DAX only where needed |
| Divide-by-zero errors | Replaced all `/` with `DIVIDE()` |
| Too many visuals per page | Used **Bookmarks** to toggle views; fewer visuals render at once |
| Repeated calculations | Created **base measures** first, then built complex measures on top |

---

## Q4: What is CALCULATE and why is it important?

`CALCULATE(expression, filter1, filter2, ...)` evaluates an expression in a **modified filter context**.

Example:
```dax
Americas Sales =
CALCULATE([Total Sales], Dim_Customer[Region] = "Americas")
```
Without `CALCULATE`, DAX would only use the current report filter. With `CALCULATE`, you can override or add filters programmatically.

---

## Q5: Difference between SUMX and SUM

| | SUM | SUMX |
|--|-----|------|
| Input | Single column | Row-by-row expression |
| Use case | Pre-calculated column | Virtual column / formula |
| Example | `SUM(Fact_Sales[Sales])` | `SUMX(Fact_Sales, Fact_Sales[Quantity] * Fact_Sales[UnitPrice])` |
| Performance | Faster | Slower on large tables |

Use `SUMX` when the value doesn't exist as a column and must be computed per row.

---

## Q6: What is filter context vs row context?

- **Filter context** — the set of active filters from slicers, visuals, and CALCULATE. Applies when a measure is evaluated.
- **Row context** — exists inside calculated columns and iterators (SUMX, AVERAGEX). Refers to the "current row" being processed.

Common confusion: a measure inside a table visual gets filter context from the row's dimension value. A calculated column has row context automatically.

---

## Q7: How did you use Bookmarks?

Bookmarks capture the state of the report (filters, visibility, slicer selection). In this project:
- **Navigation bookmark** — toggle between Overview and Drill-through pages without a page tab
- **Reset filters bookmark** — a button resets all slicers to default
- **Show/hide panel** — a slicer panel slides in/out using a visibility bookmark

---

## Q8: Explain Drill-through

Drill-through lets users right-click a data point (e.g., a customer name) and navigate to a detail page filtered to that item.

Setup:
1. Create a new page (e.g., "Customer Detail")
2. Add a field to the **Drill-through well** (e.g., Customer Name)
3. Power BI automatically adds a Back button
4. Any visual on the main page with Customer data will show "Drill through to Customer Detail" on right-click

---

## Q9: What Power Query transformations did you apply?

1. Changed column data types (Date, Decimal, Integer, Text)
2. Added `Month Number` column for correct month sorting
3. Added `Is Weekend` flag from `Date.DayOfWeek()`
4. Referenced (not duplicated) the query to create dimension tables
5. Added Index columns to generate surrogate keys
6. Removed columns not needed in the model
7. Filtered out any null/error rows

---

## Q10: Why use a separate Dim_Date table instead of dates from the fact table?

1. Power BI time intelligence functions require a **contiguous, complete date table** (no gaps)
2. Fact tables often have missing dates (no sales on weekends/holidays)
3. A dedicated Dim_Date lets you add fiscal calendar, holidays, and week attributes
4. You can mark it as a **Date Table** in Power BI for automatic time intelligence support
5. One Dim_Date can serve multiple fact tables (future-proofing)

DAX to create it:
```dax
Dim_Date = CALENDARAUTO()
```
or
```dax
Dim_Date = CALENDAR(DATE(2024,1,1), DATE(2024,12,31))
```
