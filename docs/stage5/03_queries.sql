SET search_path=delivery;
SET TIME ZONE 'Europe/Moscow';
-- Q1. Поиск работающих ресторанов по началу названия в полдень
SELECT name,address FROM restaurant WHERE lower(name) LIKE lower('Кух%') AND enabled
 AND time '12:00'>=opens AND time '12:00'<closes ORDER BY name;
-- Q2. Доступное горячее в ресторане 2
SELECT name,price FROM dish WHERE restaurant_id=2 AND category='Горячее' AND available ORDER BY price;
-- Q3. Состав первого заказа
SELECT name,qty,unit_price,qty*unit_price AS amount FROM item JOIN dish USING(dish_id) WHERE order_id=1 ORDER BY dish_id;
-- Q4. История клиента
SELECT order_id,status,subtotal,fee,discount,total_amount FROM orders JOIN totals USING(order_id) WHERE client_id=2 ORDER BY created_at DESC;
-- Q5. Продажи блюд за ноябрь без платы за доставку, скидку несёт ресторан
SELECT restaurant_id,count(*) AS sales,sum(subtotal-discount) AS revenue,round(avg(total_amount),2) AS avg_check
FROM orders JOIN totals USING(order_id) WHERE status='done' AND delivered_at>='2026-11-01' AND delivered_at<'2026-12-01'
GROUP BY restaurant_id ORDER BY revenue DESC;
-- Q6. Свободные курьеры
SELECT user_id,full_name FROM users WHERE role='courier' AND NOT EXISTS
(SELECT FROM orders WHERE courier_id=user_id AND status NOT IN ('done','cancelled')) ORDER BY user_id;
-- Q7. Маршрут от кухни до получателя
SELECT courier_id,r.address AS pickup,o.address AS destination FROM orders o JOIN restaurant r USING(restaurant_id) WHERE o.status='on_way' ORDER BY courier_id;
-- Q8. Средняя длительность заказа и сумма сборов по курьерам
SELECT courier_id,count(*) AS jobs,round(avg(extract(epoch FROM delivered_at-created_at)/60),1) AS minutes,sum(fee) AS fees
FROM orders WHERE status='done' GROUP BY courier_id ORDER BY courier_id;
-- Q9. Пять самых дорогих заказов выше среднего
WITH sales AS (SELECT order_id,total_amount FROM orders JOIN totals USING(order_id) WHERE status='done')
SELECT * FROM sales WHERE total_amount>(SELECT avg(total_amount) FROM sales) ORDER BY total_amount DESC,order_id LIMIT 5;
-- Q10. Заказы с пустой корзиной или отрицательной суммой
SELECT order_id FROM orders LEFT JOIN totals USING(order_id) WHERE total_amount IS NULL OR total_amount<0;
