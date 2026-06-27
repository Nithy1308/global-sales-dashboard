import csv
import random
from datetime import date, timedelta

random.seed(42)

regions = ["Americas", "EMEA", "APAC", "LATAM"]
countries = {
    "Americas": ["USA", "Canada", "Mexico"],
    "EMEA": ["UK", "Germany", "France", "UAE"],
    "APAC": ["India", "Japan", "Australia", "Singapore"],
    "LATAM": ["Brazil", "Argentina", "Colombia"]
}
products = ["Enterprise Suite", "Cloud Platform", "Analytics Pro", "Connector API", "Support Plans"]
categories = {
    "Enterprise Suite": "Software",
    "Cloud Platform": "Cloud",
    "Analytics Pro": "Analytics",
    "Connector API": "Integration",
    "Support Plans": "Services"
}
customers = [
    "Apex Corp", "Meridian Holdings", "Solaris Inc", "Nexus Group", "Vortex Ltd",
    "Delta Systems", "Orion Retail", "Pinnacle Co", "Helix Partners", "Aurora Ventures",
    "Starfield LLC", "BluePeak Inc", "CoreNet Ltd", "Titan Works", "Nova Dynamics",
    "Prism Analytics", "Vertex Data", "Quantum Sys", "Echo Global", "Relay Networks"
]
sales_reps = [
    "Alice Johnson", "Bob Smith", "Carol White", "David Lee", "Emma Brown",
    "Frank Zhang", "Grace Kim", "Henry Patel", "Isla Scott", "James Nair"
]

start = date(2024, 1, 1)
rows = []

for i in range(1, 2001):
    d = start + timedelta(days=random.randint(0, 364))
    region = random.choice(regions)
    country = random.choice(countries[region])
    product = random.choice(products)
    qty = random.randint(1, 50)
    unit_price = round(random.uniform(200, 8000), 2)
    discount = round(random.choice([0, 0, 0, 0.05, 0.10, 0.15]), 2)
    sales = round(qty * unit_price * (1 - discount), 2)
    cogs = round(sales * random.uniform(0.55, 0.72), 2)
    profit = round(sales - cogs, 2)
    margin = round(profit / sales * 100, 2)

    rows.append([
        i,
        d.strftime("%Y-%m-%d"),
        d.strftime("%B"),
        d.year,
        f"Q{(d.month - 1) // 3 + 1}",
        region,
        country,
        random.choice(customers),
        random.choice(sales_reps),
        product,
        categories[product],
        qty,
        unit_price,
        discount,
        sales,
        cogs,
        profit,
        margin
    ])

header = [
    "SaleID", "Date", "Month", "Year", "Quarter",
    "Region", "Country", "Customer", "SalesRep",
    "Product", "Category", "Quantity", "UnitPrice",
    "Discount", "Sales", "COGS", "Profit", "ProfitMargin%"
]

with open("/home/claude/global-sales-dashboard/dataset/sales_data.csv", "w", newline="") as f:
    writer = csv.writer(f)
    writer.writerow(header)
    writer.writerows(rows)

print(f"Dataset generated: {len(rows)} rows, {len(header)} columns")

# Summary stats
total_sales = sum(r[14] for r in rows)
total_profit = sum(r[16] for r in rows)
print(f"Total Sales: ${total_sales:,.2f}")
print(f"Total Profit: ${total_profit:,.2f}")
print(f"Avg Margin: {total_profit/total_sales*100:.1f}%")
