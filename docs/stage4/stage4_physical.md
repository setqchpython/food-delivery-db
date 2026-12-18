# Физическое проектирование

Селезнев Александр | РПО 25/2

## 4.1 Физическая схема PostgreSQL



| Таблица|Столбцы PostgreSQL|Ключи и проверки |
|---|---|---|
| users|user_id integer, phone text, full_name text, email text?, role text, registered_at timestamptz|PK user_id, UNIQUE phone, CHECK роли |
| restaurant|restaurant_id integer, name text, address text, phone text, opens time, closes time, enabled boolean|PK restaurant_id, opens меньше closes |
| dish|dish_id integer, restaurant_id integer, name text, description text?, category text, price numeric(10,2), available boolean|PK dish_id, FK ресторана, UNIQUE ресторана и названия, цена от нуля |
| orders|order_id integer, client_id integer, restaurant_id integer, courier_id integer?, address text, created_at timestamptz, delivered_at timestamptz?, status text, fee и discount numeric(10,2)|PK order_id, FK клиента, ресторана и курьера. Проверки статуса, времени, сбора и скидки |
| item|order_id и dish_id integer, qty integer, unit_price numeric(10,2)|Составной PK из двух FK. qty от 1, цена от нуля |

Все поля без знака вопроса имеют NOT NULL. Четыре самостоятельных ключа используют IDENTITY. Для удаления заказа действует CASCADE на item, остальные действия по внешним ключам используют NO ACTION.


