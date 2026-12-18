BEGIN;
SET search_path TO delivery;
INSERT INTO customer SELECT n,'Клиент '||n,'C-'||n FROM generate_series(1,15) n;
INSERT INTO courier SELECT n,'Курьер '||n,'K-'||n FROM generate_series(1,10) n;
INSERT INTO dish VALUES (1,'Борщ',240),(2,'Плов',360),(3,'Чай',90),(4,'Салат',180),
 (5,'Морс',110),(6,'Пицца',550),(7,'Сырники',270),(8,'Паста',410),
 (9,'Суп',210),(10,'Роллы',480),(11,'Омлет',170),(12,'Какао',150);
WITH data AS (
 SELECT n, timestamptz '2026-11-01 10:00+03'+n*interval '3 hours' AS t
 FROM generate_series(1,40) n
)
INSERT INTO orders SELECT n,1+n%15,CASE WHEN n%5>=2 THEN 1+n%9 END,
 'Улица Мира, д. '||n,t,CASE WHEN n%5>=3 THEN t+(20+n%25)*interval '1 minute' END,
 CASE n%5 WHEN 0 THEN 'cancelled' WHEN 1 THEN 'new' WHEN 2 THEN 'on_way' ELSE 'done' END FROM data;
INSERT INTO item SELECT o.id,d.id,1+(o.id+k)%2,d.price
 FROM orders o CROSS JOIN generate_series(0,1) k JOIN dish d ON true
 WHERE d.id=1+(o.id+k*4)%12;
COMMIT;
