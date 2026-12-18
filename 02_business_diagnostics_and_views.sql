
WITH carrier_metrics AS (
    SELECT 
        c.carrier,
        COUNT(f.order_id) AS total_orders,
        ROUND(100.0 * SUM(CASE WHEN f.is_late = 0 THEN 1 ELSE 0 END) / COUNT(*), 2) AS otd_pct,
        ROUND(AVG(CASE WHEN f.is_late = 1 THEN f.delivery_delay_days END), 2) AS avg_delay_days_when_late,
        ROUND(AVG(f.customer_rating), 2) AS avg_rating,
        ROUND(SUM(f.net_order_margin_usd), 2) AS total_net_margin_usd
    FROM fact_orders f
    JOIN dim_carriers c ON f.carrier_service_id = c.carrier_service_id
    GROUP BY c.carrier
)
SELECT 
    DENSE_RANK() OVER (ORDER BY otd_pct DESC) AS sla_rank,
    *
FROM carrier_metrics;


SELECT 
    w.warehouse_id,
    w.warehouse_city,
    COUNT(f.order_id) AS total_orders,
    ROUND(AVG(f.warehouse_processing_hours), 2) AS avg_proc_hours,
    ROUND(100.0 * SUM(f.is_warehouse_sla_breach) / COUNT(*), 2) AS sla_breach_pct,
    ROUND(100.0 * SUM(f.is_late) / COUNT(*), 2) AS late_delivery_pct,
    DENSE_RANK() OVER (ORDER BY AVG(f.warehouse_processing_hours) DESC) AS slowest_rank
FROM fact_orders f
JOIN dim_warehouses w ON f.warehouse_id = w.warehouse_id
GROUP BY w.warehouse_id, w.warehouse_city
ORDER BY avg_proc_hours DESC;


SELECT 
    c.shipping_method,
    f.package_size,
    COUNT(f.order_id) AS total_orders,
    SUM(f.is_shipping_loss) AS loss_making_orders,
    ROUND(100.0 * SUM(f.is_shipping_loss) / COUNT(*), 2) AS loss_rate_pct,
    ROUND(AVG(f.order_value_usd), 2) AS avg_order_val,
    ROUND(AVG(f.shipping_cost_usd), 2) AS avg_ship_cost,
    ROUND(SUM(f.net_order_margin_usd), 2) AS net_margin_usd
FROM fact_orders f
JOIN dim_carriers c ON f.carrier_service_id = c.carrier_service_id
GROUP BY c.shipping_method, f.package_size
ORDER BY net_margin_usd ASC
LIMIT 10;


SELECT 
    CASE WHEN is_late = 1 THEN 'Late Delivery' ELSE 'On-Time Delivery' END AS delivery_sla_status,
    COUNT(order_id) AS total_orders,
    ROUND(AVG(customer_rating), 2) AS avg_customer_rating,
    SUM(is_returned) AS returned_orders,
    ROUND(100.0 * SUM(is_returned) / COUNT(*), 2) AS return_rate_pct
FROM fact_orders
GROUP BY is_late;


-- View 1: Executive Monthly KPI Summary
DROP VIEW IF EXISTS vw_monthly_executive_kpis;
CREATE VIEW vw_monthly_executive_kpis AS
SELECT 
    d.year,
    d.quarter,
    d.month_num,
    d.month_name,
    COUNT(f.order_id) AS total_orders,
    ROUND(SUM(f.order_value_usd), 2) AS gross_revenue_usd,
    ROUND(SUM(f.shipping_cost_usd), 2) AS total_shipping_cost_usd,
    ROUND(SUM(f.net_order_margin_usd), 2) AS net_margin_usd,
    ROUND(100.0 * SUM(CASE WHEN f.is_late = 0 THEN 1 ELSE 0 END) / COUNT(*), 2) AS otd_pct,
    ROUND(100.0 * SUM(f.is_returned) / COUNT(*), 2) AS return_rate_pct,
    ROUND(AVG(f.customer_rating), 2) AS avg_rating
FROM fact_orders f
JOIN dim_date d ON f.date_key = d.date_key
GROUP BY d.year, d.quarter, d.month_num, d.month_name
ORDER BY d.month_num;

-- View 2: Carrier & Weather Root-Cause Matrix
DROP VIEW IF EXISTS vw_carrier_weather_matrix;
CREATE VIEW vw_carrier_weather_matrix AS
SELECT 
    c.carrier,
    c.shipping_method,
    f.weather_condition,
    COUNT(f.order_id) AS order_count,
    ROUND(100.0 * SUM(f.is_late) / COUNT(*), 2) AS late_delivery_pct,
    ROUND(AVG(f.delivery_delay_days), 2) AS avg_delay_days,
    ROUND(AVG(f.cost_per_km_usd), 4) AS avg_cost_per_km
FROM fact_orders f
JOIN dim_carriers c ON f.carrier_service_id = c.carrier_service_id
GROUP BY c.carrier, c.shipping_method, f.weather_condition;
