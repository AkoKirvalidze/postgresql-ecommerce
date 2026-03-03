-- 05_analytics_queries.sql
-- Reporting / analytics queries (Finished orders represent successful sales)

-- Monthly revenue
SELECT
  DATE_TRUNC('month', o.order_date) AS month,
  SUM(oi.product_quantity * oi.price) AS revenue
FROM public.orders o
JOIN public.order_items oi ON oi.order_id = o.order_id
WHERE o.status = 'Finished'
GROUP BY 1
ORDER BY 1;

-- Top sellers by revenue
SELECT
  s.seller_id,
  s.seller_name,
  s.seller_last_name,
  SUM(oi.product_quantity * oi.price) AS revenue
FROM public.orders o
JOIN public.order_items oi ON oi.order_id = o.order_id
JOIN public.products p ON p.product_id = oi.product_id
JOIN public.sellers s ON s.seller_id = p.upload_seller_id
WHERE o.status = 'Finished'
GROUP BY s.seller_id, s.seller_name, s.seller_last_name
ORDER BY revenue DESC
LIMIT 10;

-- Revenue per category
SELECT
  c.category_title,
  SUM(oi.product_quantity * oi.price) AS revenue
FROM public.orders o
JOIN public.order_items oi ON oi.order_id = o.order_id
JOIN public.products p ON p.product_id = oi.product_id
JOIN public.product_categories c ON c.category_id = p.product_category_id
WHERE o.status = 'Finished'
GROUP BY c.category_title
ORDER BY revenue DESC;

-- Best-selling products (units)
SELECT
  p.product_id,
  p.product_name,
  SUM(oi.product_quantity) AS units_sold
FROM public.orders o
JOIN public.order_items oi ON oi.order_id = o.order_id
JOIN public.products p ON p.product_id = oi.product_id
WHERE o.status = 'Finished'
GROUP BY p.product_id, p.product_name
ORDER BY units_sold DESC
LIMIT 10;

-- Heavy query for EXPLAIN ANALYZE (join + aggregate)
EXPLAIN (ANALYZE, BUFFERS)
SELECT
  DATE_TRUNC('month', o.order_date) AS month,
  p.upload_seller_id AS seller_id,
  SUM(oi.product_quantity * oi.price) AS revenue,
  SUM(oi.product_quantity) AS units,
  COUNT(DISTINCT o.order_id) AS orders_count
FROM public.orders o
JOIN public.order_items oi ON oi.order_id = o.order_id
JOIN public.products p ON p.product_id = oi.product_id
WHERE o.status = 'Finished'
GROUP BY 1,2
ORDER BY revenue DESC;
