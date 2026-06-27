# Data Dictionary — sales_data.csv

## Overview
- **File:** `sales_data.csv`
- **Rows:** 2,000 (transactions)
- **Columns:** 18
- **Period:** January 1 – December 31, 2024
- **Grain:** One row = one sales transaction

---

## Column Reference

| Column | Data Type | Nullable | Values / Range | Description |
|--------|-----------|----------|----------------|-------------|
| SaleID | Integer | No | 1 – 2000 | Unique transaction identifier. Primary key for Fact_Sales. |
| Date | Date | No | 2024-01-01 to 2024-12-31 | Transaction date in ISO 8601 format (YYYY-MM-DD). |
| Month | Text | No | January … December | Full month name. Derived from Date. |
| Year | Integer | No | 2024 | Calendar year. Derived from Date. |
| Quarter | Text | No | Q1, Q2, Q3, Q4 | Fiscal quarter. Q1=Jan-Mar, Q2=Apr-Jun, Q3=Jul-Sep, Q4=Oct-Dec. |
| Region | Text | No | Americas, EMEA, APAC, LATAM | Sales region grouping. |
| Country | Text | No | 13 countries | Country of the customer. See country list below. |
| Customer | Text | No | 20 customers | Customer company name. |
| SalesRep | Text | No | 10 reps | Name of the sales representative who closed the deal. |
| Product | Text | No | 5 products | Product sold. See product list below. |
| Category | Text | No | 5 categories | Product category grouping. |
| Quantity | Integer | No | 1 – 50 | Number of units sold in this transaction. |
| UnitPrice | Decimal(10,2) | No | $200 – $8,000 | List price per unit before discount. |
| Discount | Decimal(4,2) | No | 0, 0.05, 0.10, 0.15 | Fractional discount applied (0 = no discount, 0.15 = 15% off). |
| Sales | Decimal(12,2) | No | Calculated | Revenue after discount: Quantity × UnitPrice × (1 − Discount). |
| COGS | Decimal(12,2) | No | Calculated | Cost of Goods Sold: 55–72% of Sales (variable by transaction). |
| Profit | Decimal(12,2) | No | Calculated | Gross profit: Sales − COGS. |
| ProfitMargin% | Decimal(6,2) | No | Calculated | Gross margin: Profit ÷ Sales × 100. |

---

## Dimension Values

### Regions & Countries

| Region | Countries |
|--------|-----------|
| Americas | USA, Canada, Mexico |
| EMEA | UK, Germany, France, UAE |
| APAC | India, Japan, Australia, Singapore |
| LATAM | Brazil, Argentina, Colombia |

### Products & Categories

| Product | Category |
|---------|----------|
| Enterprise Suite | Software |
| Cloud Platform | Cloud |
| Analytics Pro | Analytics |
| Connector API | Integration |
| Support Plans | Services |

### Customers (20 total)
Apex Corp, Meridian Holdings, Solaris Inc, Nexus Group, Vortex Ltd, Delta Systems, Orion Retail, Pinnacle Co, Helix Partners, Aurora Ventures, Starfield LLC, BluePeak Inc, CoreNet Ltd, Titan Works, Nova Dynamics, Prism Analytics, Vertex Data, Quantum Sys, Echo Global, Relay Networks

### Sales Representatives (10 total)
Alice Johnson, Bob Smith, Carol White, David Lee, Emma Brown, Frank Zhang, Grace Kim, Henry Patel, Isla Scott, James Nair

---

## Calculated Fields — Formulas

```
Sales        = Quantity × UnitPrice × (1 − Discount)
COGS         = Sales × random_factor   (where factor ∈ [0.55, 0.72])
Profit       = Sales − COGS
ProfitMargin = (Profit ÷ Sales) × 100
```

---

## Notes for Power BI

- Load `Date` column as **Date** type (not Text)
- Load `Discount`, `UnitPrice`, `Sales`, `COGS`, `Profit`, `ProfitMargin%` as **Decimal Number**
- Load `SaleID`, `Quantity`, `Year` as **Whole Number**
- `Month` and `Quarter` are text — add a numeric sort column (`Month Number`) for correct ordering
- `ProfitMargin%` already in percentage points — divide by 100 in DAX if formatting as fraction:
  `Profit Margin = DIVIDE([Total Profit], [Total Sales], 0)`
