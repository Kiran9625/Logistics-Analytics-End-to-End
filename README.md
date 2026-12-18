
# End-to-End E-Commerce Logistics & SLA Analytics (Python | SQL | Power BI)

An end-to-end Business Analytics pipeline built on **50,000 global e-commerce delivery records (Jan–Dec 2026)** to diagnose SLA bottlenecks, warehouse dispatch performance, shipping cost leakage, and return drivers.

## Tech Stack & Architecture
- **Python (Google Colab / Pandas):** Audited 50,000 rows, resolved 41,375 structural nulls in `return_reason`, engineered financial/SLA KPIs, and normalized the flat file into a 5-table Star Schema (`fact_orders`, `dim_customers`, `dim_warehouses`, `dim_carriers`, `dim_date`).
- **SQL (SQLite):** Built CTEs, `DENSE_RANK()` window functions, and governed KPI views (`vw_monthly_executive_kpis`, `vw_carrier_weather_matrix`).
- **Power BI:** Constructed a single-direction Star Schema data model, 15+ custom DAX measures, and a 3-page interactive executive dashboard.

## Key Business Metrics & Findings
- **Financials:** Gross Revenue **$8.90M** | Total Shipping Cost **$6.03M** | Net Order Margin **$2.87M**
- **SLA Performance:** **43.68%** On-Time Delivery rate (**56.32%** Late Delivery rate) with an average delay of **2.27 days** on late orders.
- **Top vs. Bottom Carrier:** **SwiftShip** leads with **52.66% OTD** (2.08 avg delay, 3.50 rating), while **GlobalExpress** trails at **34.25% OTD** (2.46 avg delay, 3.23 rating).
- **Warehouse Operations:** Average processing time is **14.41 hours**, with an **18.23%** warehouse SLA breach rate (>24 hrs).
- **Margin Leakage:** **51.68%** of all orders have shipping costs exceeding order value, heavily concentrated in **Cross-Border (>3,000 km)** **Medium** parcels (~$0.6M net loss).
- **Returns:** **17.25%** return rate, driven primarily by Product Defects and Damaged Packages.

## Repository Contents
- `01_python_etl_and_star_schema.ipynb` — Data cleaning, feature engineering, and Star Schema export
- `02_business_diagnostics_and_views.sql` — Diagnostic queries and governed SQL views
- `Logistics_Analytics.pbix` — Interactive Power BI Desktop report
- `Dashboard.pdf` — 3-page static export of the executive dashboard
