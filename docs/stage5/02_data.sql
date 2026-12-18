BEGIN;
SET search_path=delivery;
INSERT INTO users(phone,full_name,role)
SELECT 'TEST-'||n,'Участник '||n,CASE WHEN n<=15 THEN 'client' WHEN n<=25 THEN 'courier' WHEN n=26 THEN 'manager' ELSE 'admin' END FROM generate_series(1,27) n ORDER BY n;
INSERT INTO restaurant(name,address,phone,opens,closes,enabled)
SELECT 'Кухня '||n,'Мира, '||n,'R-'||n,'09:00','22:00',n<10 FROM generate_series(1,10)n ORDER BY n;
INSERT INTO dish(restaurant_id,name,category,price,available)
SELECT n,a.title,a.cat,a.price+n*10,k<>4 FROM generate_series(1,10)n
CROSS JOIN (VALUES(1,'Салат','Закуски',160),(2,'Плов','Горячее',310),
(3,'Чай','Напитки',0),(4,'Суп','Горячее',210)) a(k,title,cat,price) ORDER BY n,k;
INSERT INTO orders(client_id,restaurant_id,address,created_at,fee,discount)
SELECT 1+n%15,1+n%9,'Лесная, '||n,timestamptz '2026-11-01 10:00+03'+(n/6)*interval '1 day'+(n%6)*interval '1 hour',100,20*(n%3)
FROM generate_series(1,40)n ORDER BY n;
INSERT INTO item(order_id,dish_id,qty)
SELECT order_id,dish_id,CASE WHEN name='Салат' THEN 2 ELSE 1 END
FROM orders JOIN dish USING(restaurant_id) WHERE name IN ('Салат','Плов');
UPDATE orders SET status='cancelled' WHERE order_id>36;
UPDATE orders SET status='cooking' WHERE order_id<=32;
UPDATE orders SET status='ready' WHERE order_id<=28;
DO $$
BEGIN
 FOR k IN 1..24 LOOP
  UPDATE orders SET status='on_way',courier_id=16+(k-1)%9 WHERE order_id=k;
  IF k<=20 THEN UPDATE orders SET status='done',delivered_at=created_at+(20+k)*interval '1 minute' WHERE order_id=k; END IF;
 END LOOP;
END $$;
COMMIT;
