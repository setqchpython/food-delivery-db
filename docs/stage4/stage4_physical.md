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


## 4.2 Выбор типов и индексов



| Индекс B-tree|Назначение|Затраты |
|---|---|---|
| restaurant_name|lower(name) text_pattern_ops для префикса в Q1|Вычисление при переименовании |
| menu|restaurant_id, category, price для доступных блюд Q2|Правки при смене цены и наличия |
| history|client_id, created_at DESC для Q4|Строка на каждый заказ |
| revenue|restaurant_id, delivered_at для продаж конкретного ресторана за период|Запись при завершении |
| one_route|Уникальный courier_id среди активных заказов для Б7 и Q6|Проверка при назначении |
| by_dish|Поиск ссылок item.dish_id при удалении блюда|До 1,5 млн записей за год |

Числа integer покрывают ожидаемый объём. Суммы numeric(10,2) хранят копейки точно. Телефоны и адреса требуют text. График задаётся местным time, события сохраняют момент времени через timestamptz. Двоичные признаки имеют тип boolean.


Отдельный индекс по status отложен из-за малого числа значений. Q5 по всем ресторанам может читать таблицу целиком. При росте истории стоит проверить план по дате вручения.


## 4.3 Стратегии хранения



| Объект|Стратегия|Обоснование |
|---|---|---|
| Пользователи и меню|Обычные таблицы|Поиск по ключу, небольшие справочники |
| Заказы|Одна таблица, штатный autovacuum|До 500 тысяч строк за год, частые обновления статуса |
| Состав|Составной первичный ключ|Позиции обычно читаются вместе по заказу |
| История|Резервная копия pg_dump и тест восстановления|Архив не заменяет проверку восстановления |

Начальные параметры хранения оставлены по умолчанию. При росте числа обновлений стоит сравнить fillfactor 90 и 100 по объёму таблицы и доле HOT-обновлений. Большие описания обслуживает TOAST.


Секционирование по месяцам имеет смысл проверить на многолетней истории. До перехода потребуется пересмотреть ключи, поскольку уникальность внутри секций не гарантирует единственное активное назначение курьера по всей платформе.


