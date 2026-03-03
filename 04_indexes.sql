-- 04_indexes.sql
-- Indexes for joins and common filters

CREATE INDEX IF NOT EXISTS idx_orders_customer
  ON public.orders(order_customer_id);

CREATE INDEX IF NOT EXISTS idx_orders_status
  ON public.orders(status);

CREATE INDEX IF NOT EXISTS idx_payments_order_id
  ON public.payments(payment_order_id);

CREATE INDEX IF NOT EXISTS idx_payments_status
  ON public.payments(payment_status);

CREATE INDEX IF NOT EXISTS idx_products_category
  ON public.products(product_category_id);

CREATE INDEX IF NOT EXISTS idx_products_seller
  ON public.products(upload_seller_id);

CREATE INDEX IF NOT EXISTS idx_order_items_order_id
  ON public.order_items(order_id);

CREATE INDEX IF NOT EXISTS idx_order_items_product_id
  ON public.order_items(product_id);
