-- 02_constraints.sql
-- Adds CHECK/UNIQUE/FK constraints (cleaned: duplicates removed)

-- customers
ALTER TABLE public.customers
  ADD CONSTRAINT customer_sex_chk
  CHECK (sex IN ('Male','Female','Other'));

ALTER TABLE public.customers
  ADD CONSTRAINT customers_birth_date_chk
  CHECK (birth_date IS NULL OR birth_date <= CURRENT_DATE);

ALTER TABLE public.customers
  ADD CONSTRAINT customers_mail_uq UNIQUE (mail);

ALTER TABLE public.customers
  ADD CONSTRAINT customers_phone_uq UNIQUE (phone_number);

-- sellers
ALTER TABLE public.sellers
  ADD CONSTRAINT sellers_birth_date_chk
  CHECK (birth_date IS NULL OR birth_date <= CURRENT_DATE);

ALTER TABLE public.sellers
  ADD CONSTRAINT sellers_mail_uq UNIQUE (seller_mail);

ALTER TABLE public.sellers
  ADD CONSTRAINT sellers_phone_uq UNIQUE (seller_phone);

ALTER TABLE public.sellers
  ADD CONSTRAINT sellers_product_uploaded_chk
  CHECK (product_uploaded IS NULL OR product_uploaded >= 0);

ALTER TABLE public.sellers
  ADD CONSTRAINT sellers_product_sold_chk
  CHECK (product_sold IS NULL OR product_sold >= 0);

-- product_categories
ALTER TABLE public.product_categories
  ADD CONSTRAINT product_categories_parent_not_self_chk
  CHECK (parent_id IS NULL OR category_id <> parent_id);

ALTER TABLE public.product_categories
  ADD CONSTRAINT product_categories_status_chk
  CHECK (status IN ('Active','Closed'));

ALTER TABLE public.product_categories
  ADD CONSTRAINT product_categories_parent_fk
  FOREIGN KEY (parent_id) REFERENCES public.product_categories(category_id)
  ON DELETE SET NULL;

-- products
ALTER TABLE public.products
  ADD CONSTRAINT products_price_chk
  CHECK (price >= 0);

ALTER TABLE public.products
  ADD CONSTRAINT products_stock_amount_chk
  CHECK (in_stock >= 0);

ALTER TABLE public.products
  ADD CONSTRAINT products_product_category_fk
  FOREIGN KEY (product_category_id) REFERENCES public.product_categories(category_id);

ALTER TABLE public.products
  ADD CONSTRAINT products_upload_seller_fk
  FOREIGN KEY (upload_seller_id) REFERENCES public.sellers(seller_id);

-- orders
ALTER TABLE public.orders
  ADD CONSTRAINT order_status_check
  CHECK (status IN ('Pending','Active','Finished','Canceled','Refunded'));

ALTER TABLE public.orders
  ADD CONSTRAINT orders_customer_fk
  FOREIGN KEY (order_customer_id) REFERENCES public.customers(customer_id)
  ON DELETE RESTRICT;

-- order_items
ALTER TABLE public.order_items
  ADD CONSTRAINT order_items_order_product_uq UNIQUE (order_id, product_id);

ALTER TABLE public.order_items
  ADD CONSTRAINT order_items_price_chk
  CHECK (price >= 0);

ALTER TABLE public.order_items
  ADD CONSTRAINT order_items_qty_chk
  CHECK (product_quantity > 0);

ALTER TABLE public.order_items
  ADD CONSTRAINT order_items_order_fk
  FOREIGN KEY (order_id) REFERENCES public.orders(order_id)
  ON DELETE CASCADE;

ALTER TABLE public.order_items
  ADD CONSTRAINT order_items_product_fk
  FOREIGN KEY (product_id) REFERENCES public.products(product_id)
  ON DELETE RESTRICT;

-- payments
ALTER TABLE public.payments
  ADD CONSTRAINT payments_method_chk
  CHECK (payment_method IN ('Card','Cash','Transfer','PayPal'));

ALTER TABLE public.payments
  ADD CONSTRAINT payments_status_chk
  CHECK (payment_status IN ('Pending','Paid','Failed','Refunded'));

ALTER TABLE public.payments
  ADD CONSTRAINT payments_order_fk
  FOREIGN KEY (payment_order_id) REFERENCES public.orders(order_id);
