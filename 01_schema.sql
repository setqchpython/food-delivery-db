-- Селезнев Александр | РПО 25/2
-- Запуск один раз в новой базе PostgreSQL
BEGIN;
CREATE SCHEMA delivery;
SET search_path TO delivery;
CREATE TABLE customer (
 id integer PRIMARY KEY, full_name text NOT NULL, phone text NOT NULL UNIQUE
);
CREATE TABLE courier (
 id integer PRIMARY KEY, full_name text NOT NULL, phone text NOT NULL UNIQUE
);
CREATE TABLE dish (
 id integer PRIMARY KEY, title text NOT NULL UNIQUE,
 price numeric(10,2) NOT NULL CONSTRAINT positive_price CHECK(price>0)
);
CREATE TABLE orders (
 id integer PRIMARY KEY, customer_id integer NOT NULL REFERENCES customer,
 courier_id integer REFERENCES courier, address text NOT NULL,
 created_at timestamptz NOT NULL, delivered_at timestamptz,
 status text NOT NULL,
 CONSTRAINT allowed_status CHECK(status IN ('new','on_way','done','cancelled')),
 CONSTRAINT assigned CHECK(status NOT IN ('on_way','done') OR courier_id IS NOT NULL),
 CONSTRAINT completion CHECK((status='done')=(delivered_at IS NOT NULL)),
 CONSTRAINT chronology CHECK(delivered_at IS NULL OR delivered_at>=created_at)
);
CREATE TABLE item (
 order_id integer REFERENCES orders ON DELETE CASCADE,
 dish_id integer REFERENCES dish, qty integer NOT NULL CONSTRAINT units CHECK(qty>0),
 unit_price numeric(10,2) NOT NULL CONSTRAINT sale_price CHECK(unit_price>0),
 PRIMARY KEY(order_id,dish_id)
);
CREATE INDEX history ON orders(customer_id,created_at DESC);
CREATE INDEX route ON orders(courier_id,created_at) WHERE status='on_way';
CREATE INDEX by_dish ON item(dish_id);
CREATE VIEW totals AS SELECT order_id,sum(qty*unit_price) AS amount FROM item GROUP BY order_id;
COMMIT;
