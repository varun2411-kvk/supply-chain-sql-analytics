from pathlib import Path
import sqlite3

ROOT = Path(__file__).resolve().parent
DB_PATH = ROOT / "supply_chain.db"

def main():
    if DB_PATH.exists():
        DB_PATH.unlink()
    with sqlite3.connect(DB_PATH) as conn:
        conn.execute("PRAGMA foreign_keys = ON")
        conn.executescript((ROOT / "schema.sql").read_text(encoding="utf-8"))
        conn.executescript((ROOT / "seed_data.sql").read_text(encoding="utf-8"))

        print("\n=== Supplier Performance ===")
        for row in conn.execute("""
            SELECT supplier_name, total_orders, on_time_delivery_pct,
                   fulfillment_pct, open_order_value
            FROM supplier_performance
            ORDER BY on_time_delivery_pct DESC
        """):
            print(row)

        print("\n=== Open Procurement Exposure ===")
        for row in conn.execute("""
            SELECT s.supplier_name, COUNT(*) AS open_po_count,
                   ROUND(SUM(p.order_value), 2) AS open_value
            FROM purchase_orders p
            JOIN suppliers s ON s.supplier_id = p.supplier_id
            WHERE p.status IN ('Open', 'Partially Delivered')
            GROUP BY s.supplier_id, s.supplier_name
            ORDER BY open_value DESC
        """):
            print(row)

    print(f"\nDatabase created at: {DB_PATH}")
    print("Explore all eight queries in analysis_queries.sql.")

if __name__ == "__main__":
    main()
