-- 01_schema.sql
-- Creates tables only (no FKs/UNIQUE/CHECK beyond PRIMARY KEY and basic NOT NULL/DEFAULTs)

CREATE TABLE IF NOT EXISTS public.customers (
  customer_id   INT4 PRIMARY KEY,
  "name"        VARCHAR(50),
  last_name     VARCHAR(50),
  sex           VARCHAR(30),
  birth_date    DATE,
  mail          VARCHAR(100),
  phone_number  VARCHAR(20)
);

CREATE TABLE IF NOT EXISTS public.sellers (
  seller_id        INT4 PRIMARY KEY,
  seller_name      VARCHAR(50),
  seller_last_name VARCHAR(50),
  seller_mail      VARCHAR(100),
  seller_phone     VARCHAR(20),
  birth_date       DATE,
  product_uploaded INT4,
  product_sold     INT4
);

CREATE TABLE IF NOT EXISTS public.product_categories (
  category_id           INT4 PRIMARY KEY,
  parent_id             INT4,
  category_title        VARCHAR(50),
  category_description  TEXT,
  status                VARCHAR(20) DEFAULT 'Active',
  created_at            TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS public.products (
  product_id          INT4 PRIMARY KEY,
  product_name        VARCHAR(50),
  product_category_id INT4,
  price               NUMERIC(10,2),
  upload_time         DATE DEFAULT CURRENT_TIMESTAMP,
  upload_seller_id    INT4,
  in_stock            INT4 NOT NULL DEFAULT 0
);

CREATE TABLE IF NOT EXISTS public.orders (
  order_id          INT4 PRIMARY KEY,
  order_customer_id INT4,
  order_date        DATE DEFAULT CURRENT_TIMESTAMP,
  status            VARCHAR(30) DEFAULT 'Pending'
);

CREATE TABLE IF NOT EXISTS public.order_items (
  item_id          INT4 PRIMARY KEY,
  order_id         INT4,
  product_id       INT4,
  product_quantity INT4,
  price            NUMERIC(10,2)
);

CREATE TABLE IF NOT EXISTS public.payments (
  payment_id       INT4 PRIMARY KEY,
  payment_order_id INT4,
  payment_amount   NUMERIC(10,2),
  payment_method   VARCHAR(50),
  payment_date     DATE DEFAULT CURRENT_TIMESTAMP,
  payment_status   VARCHAR(30) DEFAULT 'Pending'
);
