# Star Schema Design — Global Sales Dashboard

## Why Star Schema?

Power BI and DAX are optimized for star schemas. A proper star schema gives you:
- Faster query performance (VertiPaq engine handles single-direction joins best)
- Simpler DAX (filter context flows naturally from dimension to fact)
- Cleaner model view in Power BI Desktop
- All time intelligence functions work out of the box

---

## Schema Diagram

```
                         ┌─────────────────────────┐
                         │        Dim_Date          │
                         │  PK: DateKey (INT)       │
                         │  Date (DATE)             │
                         │  Day (INT)               │
                         │  Month (INT)             │
                         │  MonthName (TEXT)        │
                         │  Quarter (TEXT)          │
                         │  Year (INT)              │
                         │  WeekNumber (INT)        │
                         │  IsWeekend (BIT)         │
                         └────────────┬────────────┘
                                      │ 1
                                      │
┌────────────────────┐        ┌───────▼──────────────────┐        ┌────────────────────┐
│    Dim_Product     │        │        Fact_Sales         │        │    Dim_Customer     │
│  PK: ProductKey    │  1     │  PK: SaleID              │  1     │  PK: CustomerKey    │
│  ProductName       ├────────┤  FK: DateKey             ├────────┤  CustomerName       │
│  Category          │   *    │  FK: ProductKey          │   *    │  Region             │
└────────────────────┘        │  FK: CustomerKey         │        │  Country            │
                              │  FK: SalesRepKey         │        └────────────────────┘
                              │  Quantity (INT)          │
┌────────────────────┐        │  UnitPrice (DECIMAL)     │
│    Dim_SalesRep    │  1     │  Discount (DECIMAL)      │
│  PK: SalesRepKey   ├────────┤  Sales (DECIMAL)         │
│  SalesRepName      │   *    │  COGS (DECIMAL)          │
└────────────────────┘        │  Profit (DECIMAL)        │
                              │  ProfitMargin (DECIMAL)  │
                              └──────────────────────────┘
```

---

## Table Descriptions

### Fact_Sales (Fact Table)
- **Grain:** One row per sales transaction
- **Rows:** 2,000
- **Numeric columns (measures):** Sales, COGS, Profit, ProfitMargin, Quantity, UnitPrice, Discount
- **Foreign keys:** DateKey, ProductKey, CustomerKey, SalesRepKey

### Dim_Date (Date Dimension)
- **Grain:** One row per calendar day
- **Rows:** 366 (full year 2024, leap year)
- **Why separate?** Enables SAMEPERIODLASTYEAR, DATESYTD, DATESMTD and all other DAX time intelligence
- **Must be marked** as a Date Table in Power BI (Table Tools > Mark as Date Table)

### Dim_Product (Product Dimension)
- **Grain:** One row per product
- **Rows:** 5
- **Attributes:** ProductName, Category

### Dim_Customer (Customer Dimension)
- **Grain:** One row per customer
- **Rows:** 20
- **Attributes:** CustomerName, Region, Country
- Region and Country live here (not in a separate geography table) — keeping it as a star, not snowflake

### Dim_SalesRep (Sales Rep Dimension)
- **Grain:** One row per sales representative
- **Rows:** 10
- **Attributes:** SalesRepName

---

## Relationship Settings in Power BI

| From | To | Cardinality | Direction | Active |
|------|----|-------------|-----------|--------|
| Dim_Date[DateKey] | Fact_Sales[DateKey] | One-to-Many | Single (Date → Fact) | Yes |
| Dim_Product[ProductKey] | Fact_Sales[ProductKey] | One-to-Many | Single | Yes |
| Dim_Customer[CustomerKey] | Fact_Sales[CustomerKey] | One-to-Many | Single | Yes |
| Dim_SalesRep[SalesRepKey] | Fact_Sales[SalesRepKey] | One-to-Many | Single | Yes |

**Important:** All relationships use **Single direction** (dimension → fact only). Bi-directional cross-filtering is disabled to avoid ambiguous filter context and performance degradation.

---

## Power Query — How Dimension Tables Were Created

```
1. Load sales_data.csv as base query (Fact_Sales_Raw)
2. Reference (not duplicate) Fact_Sales_Raw for each dimension:

   Dim_Product  = Fact_Sales_Raw
                  |> keep [Product, Category]
                  |> distinct rows
                  |> add Index column (ProductKey)

   Dim_Customer = Fact_Sales_Raw
                  |> keep [Customer, Region, Country]
                  |> distinct rows
                  |> add Index column (CustomerKey)

   Dim_SalesRep = Fact_Sales_Raw
                  |> keep [SalesRep]
                  |> distinct rows
                  |> add Index column (SalesRepKey)

   Dim_Date     = created via DAX: CALENDARAUTO() + calculated columns

3. Merge back to add surrogate keys into Fact_Sales_Raw:
   Fact_Sales   = Fact_Sales_Raw
                  |> merge with Dim_Product on Product name → get ProductKey
                  |> merge with Dim_Customer on Customer name → get CustomerKey
                  |> merge with Dim_SalesRep on SalesRep name → get SalesRepKey
                  |> remove original text columns (keep only keys)
```

---

## Common Mistakes to Avoid

| Mistake | Correct Approach |
|---------|-----------------|
| Putting Region in Fact table | Move to Dim_Customer |
| Many-to-many relationships | Introduce a bridge table or resolve in Power Query |
| Bi-directional all relationships | Use single direction; add CROSSFILTER in DAX only where needed |
| No separate Date table | Always create Dim_Date with full calendar |
| Duplicate data in dimensions | Use distinct rows when creating dimensions |
| Text-based joins | Use surrogate integer keys for performance |
