-- 03_triggers.sql
-- Creates trigger functions first, then triggers.

CREATE OR REPLACE FUNCTION public.trg_block_changes_on_finished_orders()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
  v_status TEXT;
BEGIN
  IF TG_OP = 'INSERT' THEN
    SELECT status INTO v_status
    FROM public.orders
    WHERE order_id = NEW.order_id;
  ELSE
    SELECT status INTO v_status
    FROM public.orders
    WHERE order_id = OLD.order_id;
  END IF;

  IF v_status = 'Finished' THEN
    RAISE EXCEPTION 'Cannot modify items of a Finished order (order_id=%)',
      COALESCE(NEW.order_id, OLD.order_id);
  END IF;

  RETURN COALESCE(NEW, OLD);
END;
$$;

CREATE OR REPLACE FUNCTION public.trg_inc_product_uploaded()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
  UPDATE public.sellers
  SET product_uploaded = COALESCE(product_uploaded, 0) + 1
  WHERE seller_id = NEW.upload_seller_id;

  RETURN NEW;
END;
$$;

CREATE OR REPLACE FUNCTION public.trg_product_stock_amount_update()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
  IF (OLD.status IS DISTINCT FROM 'Finished' AND NEW.status = 'Finished') THEN
    UPDATE public.products p
    SET in_stock = GREATEST(COALESCE(p.in_stock, 0) - x.qty, 0)
    FROM (
      SELECT oi.product_id,
             SUM(oi.product_quantity) AS qty
      FROM public.order_items oi
      WHERE oi.order_id = NEW.order_id
      GROUP BY oi.product_id
    ) x
    WHERE p.product_id = x.product_id;
  END IF;

  IF (OLD.status = 'Finished' AND NEW.status IS DISTINCT FROM 'Finished') THEN
    UPDATE public.products p
    SET in_stock = COALESCE(p.in_stock, 0) + x.qty
    FROM (
      SELECT oi.product_id,
             SUM(oi.product_quantity) AS qty
      FROM public.order_items oi
      WHERE oi.order_id = NEW.order_id
      GROUP BY oi.product_id
    ) x
    WHERE p.product_id = x.product_id;
  END IF;

  RETURN NEW;
END;
$$;

CREATE OR REPLACE FUNCTION public.trg_update_sold_on_order_status()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
  IF (OLD.status IS DISTINCT FROM 'Finished' AND NEW.status = 'Finished') THEN
    UPDATE public.sellers s
    SET product_sold = COALESCE(s.product_sold, 0) + x.qty
    FROM (
      SELECT p.upload_seller_id AS seller_id,
             SUM(oi.product_quantity) AS qty
      FROM public.order_items oi
      JOIN public.products p ON p.product_id = oi.product_id
      WHERE oi.order_id = NEW.order_id
      GROUP BY p.upload_seller_id
    ) x
    WHERE s.seller_id = x.seller_id;
  END IF;

  IF (OLD.status = 'Finished' AND NEW.status IS DISTINCT FROM 'Finished') THEN
    UPDATE public.sellers s
    SET product_sold = COALESCE(s.product_sold, 0) - x.qty
    FROM (
      SELECT p.upload_seller_id AS seller_id,
             SUM(oi.product_quantity) AS qty
      FROM public.order_items oi
      JOIN public.products p ON p.product_id = oi.product_id
      WHERE oi.order_id = NEW.order_id
      GROUP BY p.upload_seller_id
    ) x
    WHERE s.seller_id = x.seller_id;
  END IF;

  RETURN NEW;
END;
$$;

CREATE OR REPLACE FUNCTION public.trg_validate_stock_before_finish()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
  v_missing_count INT;
  v_msg TEXT;
BEGIN
  IF (OLD.status IS DISTINCT FROM 'Finished' AND NEW.status = 'Finished') THEN

    SELECT COUNT(*)
    INTO v_missing_count
    FROM (
      SELECT oi.product_id,
             SUM(oi.product_quantity) AS needed_qty
      FROM public.order_items oi
      WHERE oi.order_id = NEW.order_id
      GROUP BY oi.product_id
    ) need
    JOIN public.products p ON p.product_id = need.product_id
    WHERE COALESCE(p.in_stock, 0) < need.needed_qty;

    IF v_missing_count > 0 THEN
      SELECT STRING_AGG(
               'product_id=' || need.product_id ||
               ' need=' || need.needed_qty ||
               ' stock=' || COALESCE(p.in_stock,0),
               '; '
             )
      INTO v_msg
      FROM (
        SELECT oi.product_id,
               SUM(oi.product_quantity) AS needed_qty
        FROM public.order_items oi
        WHERE oi.order_id = NEW.order_id
        GROUP BY oi.product_id
      ) need
      JOIN public.products p ON p.product_id = need.product_id
      WHERE COALESCE(p.in_stock, 0) < need.needed_qty;

      RAISE EXCEPTION 'Not enough stock to finish order %. %', NEW.order_id, v_msg;
    END IF;

  END IF;

  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS order_items_block_finished ON public.order_items;
CREATE TRIGGER order_items_block_finished
BEFORE INSERT OR UPDATE OR DELETE ON public.order_items
FOR EACH ROW
EXECUTE FUNCTION public.trg_block_changes_on_finished_orders();

DROP TRIGGER IF EXISTS products_inc_uploaded ON public.products;
CREATE TRIGGER products_inc_uploaded
AFTER INSERT ON public.products
FOR EACH ROW
EXECUTE FUNCTION public.trg_inc_product_uploaded();

DROP TRIGGER IF EXISTS orders_validate_stock_before_finish ON public.orders;
CREATE TRIGGER orders_validate_stock_before_finish
BEFORE UPDATE OF status ON public.orders
FOR EACH ROW
EXECUTE FUNCTION public.trg_validate_stock_before_finish();

DROP TRIGGER IF EXISTS orders_stock_on_status ON public.orders;
CREATE TRIGGER orders_stock_on_status
AFTER UPDATE OF status ON public.orders
FOR EACH ROW
EXECUTE FUNCTION public.trg_product_stock_amount_update();

DROP TRIGGER IF EXISTS orders_sold_on_status ON public.orders;
CREATE TRIGGER orders_sold_on_status
AFTER UPDATE OF status ON public.orders
FOR EACH ROW
EXECUTE FUNCTION public.trg_update_sold_on_order_status();
