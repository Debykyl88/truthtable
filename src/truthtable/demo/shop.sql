-- A made-up online shop, small and the same on every machine (no random numbers).
CREATE SCHEMA raw; CREATE SCHEMA mart;

CREATE TABLE raw.customers AS
SELECT i AS customer_id, ['US','US','US','US','GB','GB','GB','DE','DE','CA'][i % 10 + 1] AS country
FROM range(1, 1501) t(i);

CREATE TABLE raw.order_items AS
SELECT o AS order_id, p.name AS product, 1 + (o * n) % p.most AS quantity, p.price
FROM range(1, 4001) t(o), range(0, 3) u(n)
JOIN (VALUES (0, 'sticker', 2.50, 9), (1, 'mug', 12.00, 4), (2, 'poster', 18.00, 3), (3, 'hoodie', 55.00, 2), (4, 'backpack', 89.00, 1)) p(id, name, price, most)
  ON p.id = (o + n) % 5
WHERE n <= o % 3;

CREATE TABLE raw.orders AS
SELECT o AS order_id, (o * o * 31 + o * 17) % 1500 + 1 AS customer_id, day AS ordered_on, CAST(year(day) AS INT) AS year,
       CASE WHEN o % 8 = 3 THEN 'cancelled' ELSE 'completed' END AS status, amount
FROM (SELECT o, CAST(DATE '2024-01-01' + CAST((o * 37) % 731 AS INT) AS DATE) AS day FROM range(1, 4001) t(o))
JOIN (SELECT order_id AS o, SUM(quantity * price) AS amount FROM raw.order_items GROUP BY 1) USING (o)
ORDER BY o;

CREATE TABLE raw.support_tickets AS
SELECT i AS ticket_id, (i * i) % 397 + 1 AS customer_id, ['late delivery', 'returns', 'billing'][i % 3 + 1] AS topic
FROM range(1, 601) t(i);

CREATE TABLE mart.monthly_sales AS
SELECT year, month(ordered_on) AS month, COUNT(*) AS orders, SUM(amount) AS revenue
FROM raw.orders WHERE status = 'completed' AND year = 2024 GROUP BY ALL ORDER BY ALL;

COMMENT ON TABLE raw.orders IS 'One row per order, 2024 and 2025. Revenue counts completed orders only.';
COMMENT ON TABLE raw.order_items IS 'One row per product in an order.';
COMMENT ON TABLE raw.support_tickets IS 'One row per ticket. A customer can open several.';
COMMENT ON TABLE mart.monthly_sales IS 'Completed orders by month. Last refreshed January 2025.';
