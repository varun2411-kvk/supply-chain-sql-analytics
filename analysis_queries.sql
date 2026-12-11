-- 1. Supplier performance summary
SELECT supplier_name, region, total_orders, on_time_delivery_pct,
       fulfillment_pct, open_order_value
FROM supplier_performance
ORDER BY on_time_delivery_pct DESC;

-- 2. Open procurement exposure by supplier
SELECT s.supplier_name, COUNT(*) AS open_po_count,
       ROUND(SUM(p.order_value), 2) AS open_value
FROM purchase_orders p JOIN suppliers s ON s.supplier_id = p.supplier_id
WHERE p.status IN ('Open', 'Partially Delivered')
GROUP BY s.supplier_id, s.supplier_name
ORDER BY open_value DESC;

-- 3. Delivered orders that arrived late
SELECT p.po_id, s.supplier_name, p.promised_date, p.actual_delivery_date,
       CAST(julianday(p.actual_delivery_date) - julianday(p.promised_date) AS INTEGER) AS days_late,
       p.order_value
FROM purchase_orders p JOIN suppliers s ON s.supplier_id = p.supplier_id
WHERE p.status = 'Delivered' AND p.actual_delivery_date > p.promised_date
ORDER BY days_late DESC;

-- 4. Open or partially delivered orders past a sample reporting date
SELECT p.po_id, s.supplier_name, p.status, p.promised_date,
       p.ordered_qty - p.received_qty AS remaining_qty, p.order_value
FROM purchase_orders p JOIN suppliers s ON s.supplier_id = p.supplier_id
WHERE p.status IN ('Open', 'Partially Delivered')
  AND p.promised_date < '2026-03-25'
ORDER BY p.promised_date;

-- 5. Rank suppliers by delivery and fulfillment performance
WITH scored AS (
    SELECT supplier_name, on_time_delivery_pct, fulfillment_pct,
           RANK() OVER (
               ORDER BY COALESCE(on_time_delivery_pct, 0) DESC,
                        COALESCE(fulfillment_pct, 0) DESC
           ) AS supplier_rank
    FROM supplier_performance
)
SELECT * FROM scored ORDER BY supplier_rank, supplier_name;

-- 6. Monthly purchase-order value
SELECT substr(order_date, 1, 7) AS order_month, COUNT(*) AS po_count,
       ROUND(SUM(order_value), 2) AS total_order_value
FROM purchase_orders
GROUP BY substr(order_date, 1, 7)
ORDER BY order_month;

-- 7. Data-quality check (the table constraint should prevent any results)
SELECT po_id, ordered_qty, received_qty
FROM purchase_orders WHERE received_qty > ordered_qty;

-- 8. Monthly order-value change by supplier using LAG
WITH monthly AS (
    SELECT supplier_id, substr(order_date, 1, 7) AS order_month,
           SUM(order_value) AS monthly_value
    FROM purchase_orders
    GROUP BY supplier_id, substr(order_date, 1, 7)
),
trended AS (
    SELECT supplier_id, order_month, monthly_value,
           LAG(monthly_value) OVER (
               PARTITION BY supplier_id ORDER BY order_month
           ) AS previous_month_value
    FROM monthly
)
SELECT s.supplier_name, t.order_month, ROUND(t.monthly_value, 2) AS monthly_value,
       ROUND(t.previous_month_value, 2) AS previous_month_value,
       ROUND(t.monthly_value - t.previous_month_value, 2) AS change_vs_previous_month
FROM trended t JOIN suppliers s ON s.supplier_id = t.supplier_id
ORDER BY s.supplier_name, t.order_month;
