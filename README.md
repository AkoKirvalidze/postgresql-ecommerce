# PostgreSQL E-Commerce Engine

Production-style transactional e-commerce database built with PostgreSQL + PL/pgSQL.

## What’s inside

- Normalized relational schema (customers, sellers, categories, products, orders, order_items, payments)
- Data integrity: FK / UNIQUE / CHECK constraints
- Business logic in triggers:
  - Stock validation (BEFORE finishing an order)
  - Stock deduction/restoration (AFTER status change)
  - Seller counters: product_uploaded / product_sold
  - Finished order immutability (blocks order_items changes)
- Performance tuning: indexes for joins and common filters
- Analytics queries + a heavy EXPLAIN ANALYZE query

## How to run

Run files in this order:

1. `01_schema.sql`
2. `02_constraints.sql`
3. `03_triggers.sql`
4. `04_indexes.sql`
5. `05_analytics_queries.sql`

## Notes

- Successful sales are modeled as orders with `status = 'Finished'`.
- Triggers rely on `orders.status` transitions (e.g., Pending/Active -> Finished).
