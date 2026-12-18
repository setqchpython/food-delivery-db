SET search_path TO delivery;
SET TIME ZONE 'Europe/Moscow';
-- 1. Очередь кухни
SELECT id,created_at,address FROM orders WHERE status='new' ORDER BY created_at;
-- 2. Состав заказа
SELECT d.title,i.qty,i.unit_price,i.qty*i.unit_price AS subtotal
FROM item i JOIN dish d ON d.id=i.dish_id WHERE i.order_id=3 ORDER BY d.id;
-- 3. История клиента
SELECT o.id,c.full_name,o.status,t.amount FROM customer c JOIN orders o ON o.customer_id=c.id
JOIN totals t ON t.order_id=o.id WHERE c.id=4 ORDER BY o.created_at DESC;
-- 4. Адреса для курьера
SELECT id,address,created_at FROM orders WHERE courier_id=3 AND status='on_way' ORDER BY created_at;
-- 5. Выручка по дням
SELECT delivered_at::date AS day,count(*) AS deliveries,sum(amount) AS revenue,round(avg(amount),2) AS avg_check
FROM orders JOIN totals ON order_id=id WHERE status='done' GROUP BY 1 ORDER BY 1;
-- 6. Пять популярных блюд
SELECT d.title,sum(i.qty) AS portions FROM dish d JOIN item i ON i.dish_id=d.id
JOIN orders o ON o.id=i.order_id WHERE o.status='done' GROUP BY d.id ORDER BY portions DESC,d.id LIMIT 5;
-- 7. Время от оформления до вручения
SELECT c.full_name,count(o.id) AS completed,round(avg(extract(epoch FROM o.delivered_at-o.created_at)/60),1) AS minutes
FROM courier c LEFT JOIN orders o ON o.courier_id=c.id AND o.status='done' GROUP BY c.id ORDER BY c.id;
-- 8. Заказы дороже среднего
WITH sales AS (SELECT id,amount FROM orders JOIN totals ON id=order_id WHERE status='done')
SELECT * FROM sales WHERE amount>(SELECT avg(amount) FROM sales) ORDER BY amount DESC,id;
-- 9. Клиенты без доставленных заказов
SELECT c.id,c.full_name FROM customer c WHERE NOT EXISTS
(SELECT 1 FROM orders o WHERE o.customer_id=c.id AND status='done') ORDER BY c.id;
-- 10. Контроль пустых заказов
SELECT id FROM orders WHERE NOT EXISTS(SELECT 1 FROM item WHERE order_id=id);
