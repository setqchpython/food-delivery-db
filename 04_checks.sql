-- Выполнять по одной команде с автоподтверждением. Каждая должна вызвать ошибку.
INSERT INTO delivery.customer VALUES(1,'Тест','C-X');
INSERT INTO delivery.item VALUES(999,1,1,100);
UPDATE delivery.customer SET phone='C-1' WHERE id=2;
UPDATE delivery.courier SET phone='K-1' WHERE id=2;
UPDATE delivery.dish SET title='Борщ' WHERE id=2;
UPDATE delivery.dish SET price=0 WHERE id=1;
UPDATE delivery.orders SET status='bad' WHERE id=1;
UPDATE delivery.orders SET courier_id=NULL WHERE id=2;
UPDATE delivery.orders SET delivered_at=NULL WHERE id=3;
UPDATE delivery.orders SET delivered_at=created_at-interval '1 minute' WHERE id=3;
UPDATE delivery.item SET qty=0 WHERE order_id=1;
UPDATE delivery.item SET unit_price=-1 WHERE order_id=1;
