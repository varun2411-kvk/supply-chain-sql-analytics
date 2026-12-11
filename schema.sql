PRAGMA foreign_keys = ON;

DROP VIEW IF EXISTS supplier_performance;
DROP TABLE IF EXISTS purchase_orders;
DROP TABLE IF EXISTS suppliers;

CREATE TABLE suppliers (
    supplier_id INTEGER PRIMARY KEY,
    supplier_name TEXT NOT NULL UNIQUE,
    region TEXT NOT NULL,
    category TEXT NOT NULL,
    active INTEGER NOT NULL DEFAULT 1 CHECK (active IN (0, 1))
);

CREATE TABLE purchase_orders (
    po_id INTEGER PRIMARY KEY,
    supplier_id INTEGER NOT NULL,
    order_date TEXT NOT NULL,
    promised_date TEXT NOT NULL,
    actual_delivery_date TEXT,
    order_value REAL NOT NULL CHECK (order_value >= 0),
    ordered_qty INTEGER NOT NULL CHECK (ordered_qty > 0),
    received_qty INTEGER NOT NULL DEFAULT 0 CHECK (received_qty >= 0),
    status TEXT NOT NULL CHECK (
        status IN ('Open', 'Delivered', 'Partially Delivered', 'Cancelled')
    ),
    FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id),
    CHECK (received_qty <= ordered_qty)
);

CREATE INDEX idx_po_supplier ON purchase_orders(supplier_id);
CREATE INDEX idx_po_status_promised ON purchase_orders(status, promised_date);
CREATE INDEX idx_po_order_date ON purchase_orders(order_date);

CREATE VIEW supplier_performance AS
SELECT s.supplier_id, s.supplier_name, s.region,
       COUNT(p.po_id) AS total_orders,
       SUM(CASE WHEN p.status = 'Delivered'
                 AND p.actual_delivery_date <= p.promised_date
                THEN 1 ELSE 0 END) AS on_time_orders,
       ROUND(
           100.0 * SUM(CASE WHEN p.status = 'Delivered'
                             AND p.actual_delivery_date <= p.promised_date
                            THEN 1 ELSE 0 END)
           / NULLIF(SUM(CASE WHEN p.status = 'Delivered' THEN 1 ELSE 0 END), 0),
           1
       ) AS on_time_delivery_pct,
       ROUND(100.0 * SUM(p.received_qty) / NULLIF(SUM(p.ordered_qty), 0), 1)
           AS fulfillment_pct,
       ROUND(SUM(CASE WHEN p.status IN ('Open', 'Partially Delivered')
                      THEN p.order_value ELSE 0 END), 2) AS open_order_value
FROM suppliers s
LEFT JOIN purchase_orders p ON p.supplier_id = s.supplier_id
GROUP BY s.supplier_id, s.supplier_name, s.region;
