-- Результаты могут отличаться из-за случайного создания данных

-- Последние 10 неназначенных заявок за 2026 год
SELECT id_req,
       id_client,
       id_sc,
       id_type,
       id_status,
       created_at
FROM Request
WHERE created_at >= TIMESTAMP '2026-01-01 00:00:00'
  AND created_at < TIMESTAMP '2027-01-01 00:00:00'
  AND id_emp IS NULL
ORDER BY created_at DESC
LIMIT 10;
/*
 id_req | id_client | id_sc | id_type | id_status |     created_at
--------+-----------+-------+---------+-----------+---------------------
    160 |        34 |    24 |       5 |         6 | 2026-09-21 18:31:00
    145 |        37 |     6 |       5 |         1 | 2026-08-08 16:22:00
    106 |        34 |    22 |       1 |         6 | 2026-04-13 16:21:00
     90 |        30 |     1 |       5 |         6 | 2026-02-24 11:19:00
     88 |        16 |    22 |       3 |         6 | 2026-02-18 12:58:00
     83 |        35 |     7 |       3 |         1 | 2026-02-04 10:37:00
     82 |        28 |     4 |       2 |         2 | 2026-02-01 15:20:00
     77 |        47 |    15 |       2 |         1 | 2026-01-15 16:57:00
*/

-- Текущие заявки со статусом «В работе»
SELECT r.id_req,
       r.created_at::DATE AS request_date,
       c.fio              AS client_fio,
       sc.name            AS service_center,
       e.fio              AS assigned_employee,
       rt.type_name       AS request_type,
       p.name             AS product_name,
       ri.quantity
FROM Request r
         JOIN Client c ON r.id_client = c.id_client
         JOIN ServiceCenter sc ON r.id_sc = sc.id_sc
         JOIN Employee e ON r.id_emp = e.id_emp
         JOIN RequestType rt ON r.id_type = rt.id_type
         JOIN RequestStatus rs ON r.id_status = rs.id_status
         JOIN RequestItem ri ON r.id_req = ri.id_req
         JOIN Product p ON ri.id_product = p.id_product
WHERE rs.status_name = 'В работе'
ORDER BY r.created_at DESC, r.id_req;
/*
 id_req | request_date |             client_fio             |           service_center           |        assigned_employee        |    request_type    |                  product_name                   | quantity
--------+--------------+------------------------------------+------------------------------------+---------------------------------+--------------------+-------------------------------------------------+----------
    159 | 2026-09-20   | Эчпочмакова Мария Денисовна        | СЦ «Южный» (Ростов-на-Дону)        | Бетов Максим Владимирович       | Платный ремонт     | Пылесос Bosch Unlimited 9 Silver                |        1
    159 | 2026-09-20   | Эчпочмакова Мария Денисовна        | СЦ «Южный» (Ростов-на-Дону)        | Бетов Максим Владимирович       | Платный ремонт     | Ноутбук ASUS ProArt P16 Black                   |        1
    155 | 2026-09-07   | Стеклова Екатерина Павловна        | СЦ «Южный» (Краснодар)             | Трефова Анна Васильевна         | Диагностика        | Ноутбук Lenovo Legion Pro 7i Gen 10 Black       |        1
    155 | 2026-09-07   | Стеклова Екатерина Павловна        | СЦ «Южный» (Краснодар)             | Трефова Анна Васильевна         | Диагностика        | Аэрогриль Philips Airfryer Dual Basket Black    |        1
    143 | 2026-08-03   | Вычислительнова Екатерина Павловна | СЦ «Южный» (Санкт-Петербург)       | Четырёв Дмитрий Геннадьевич     | Обмен товара       | Колонка JBL Go 4 Silver                         |        1
    143 | 2026-08-03   | Вычислительнова Екатерина Павловна | СЦ «Южный» (Санкт-Петербург)       | Четырёв Дмитрий Геннадьевич     | Обмен товара       | Смартфон Xiaomi 17 Ultra Black                  |        1
    142 | 2026-07-31   | Сикюэлин Александр Игоревич        | СЦ «Южный» (Самара)                | Бетова Анна Васильевна          | Гарантийный случай | Смартфон Samsung Galaxy Z Flip 8 Black          |        1
    133 | 2026-07-02   | Кулебякина Мария Денисовна         | СЦ «Северный» (Самара)             | Бетова Юлия Александровна       | Обмен товара       | Саундбар Sony HT-S400 Silver                    |        1
    127 | 2026-06-14   | Сикюэлина Анна Владимировна        | СЦ «Северный» (Казань)             | Ванадиева Юлия Александровна    | Гарантийный случай | Наушники JBL Tune 770NC Silver                  |        1
    121 | 2026-05-29   | Циклов Александр Игоревич          | СЦ «Северный» (Нижний Новгород)    | Троянова Анна Васильевна        | Возврат            | Монитор LG UltraGear 45GX900A Black             |        1
    120 | 2026-05-24   | Вычислительнова Анна Владимировна  | СЦ «Северный» (Москва)             | Юникода Анна Васильевна         | Диагностика        | Ноутбук Lenovo Legion Pro 7i Gen 10 Black       |        1
    120 | 2026-05-24   | Вычислительнова Анна Владимировна  | СЦ «Северный» (Москва)             | Юникода Анна Васильевна         | Диагностика        | Смартфон Samsung Galaxy Z Flip 8 Silver         |        1
    120 | 2026-05-24   | Вычислительнова Анна Владимировна  | СЦ «Северный» (Москва)             | Юникода Анна Васильевна         | Диагностика        | Смартфон Xiaomi 18 Pro Silver                   |        1
    107 | 2026-04-16   | Геометров Александр Игоревич       | СЦ «Центральный» (Санкт-Петербург) | Бетов Александр Евгеньевич      | Гарантийный случай | Колонка JBL Xtreme 4 Silver                     |        1
    107 | 2026-04-16   | Геометров Александр Игоревич       | СЦ «Центральный» (Санкт-Петербург) | Бетов Александр Евгеньевич      | Гарантийный случай | Монитор LG UltraGear 34GX900A Silver            |        1
    102 | 2026-03-31   | Кулебякин Александр Игоревич       | СЦ «Центральный» (Москва)          | Трефов Александр Евгеньевич     | Гарантийный случай | Ноутбук Lenovo Legion Pro 7i Gen 10 Black       |        1
    102 | 2026-03-31   | Кулебякин Александр Игоревич       | СЦ «Центральный» (Москва)          | Трефов Александр Евгеньевич     | Гарантийный случай | Чайник Bosch Styline Black                      |        1
    102 | 2026-03-31   | Кулебякин Александр Игоревич       | СЦ «Центральный» (Москва)          | Трефов Александр Евгеньевич     | Гарантийный случай | Ноутбук Lenovo Legion Pro 7i Gen 10 Silver      |        1
    100 | 2026-03-26   | Домовёнкин Александр Игоревич      | СЦ «Центральный» (Казань)          | Снеговикова Анна Васильевна     | Диагностика        | Саундбар Sony HT-S400 Silver                    |        1
     98 | 2026-03-19   | Циклова Мария Денисовна            | СЦ «Центральный» (Санкт-Петербург) | Бетов Александр Евгеньевич      | Обмен товара       | Ноутбук Lenovo ThinkPad X1 Carbon Gen 14 Silver |        1
     98 | 2026-03-19   | Циклова Мария Денисовна            | СЦ «Центральный» (Санкт-Петербург) | Бетов Александр Евгеньевич      | Обмен товара       | Колонка JBL Xtreme 4 Black                      |        1
     98 | 2026-03-19   | Циклова Мария Денисовна            | СЦ «Центральный» (Санкт-Петербург) | Бетов Александр Евгеньевич      | Обмен товара       | Телевизор LG OLED C6 55 Black                   |        2
     75 | 2026-01-09   | Циклова Екатерина Павловна         | СЦ «Южный» (Краснодар)             | Трефова Анна Васильевна         | Диагностика        | Колонка Sony SRS-XG300 Black                    |        1
     75 | 2026-01-09   | Циклова Екатерина Павловна         | СЦ «Южный» (Краснодар)             | Трефова Анна Васильевна         | Диагностика        | Саундбар Sony HT-S400 Silver                    |        1
     65 | 2025-12-12   | Сикюэлина Мария Денисовна          | СЦ «Южный» (Казань)                | Трефов Максим Владимирович      | Диагностика        | Ноутбук Lenovo IdeaPad Slim 5i Gen 11 Silver    |        1
     65 | 2025-12-12   | Сикюэлина Мария Денисовна          | СЦ «Южный» (Казань)                | Трефов Максим Владимирович      | Диагностика        | Телевизор LG OLED B6E 55 Silver                 |        1
     53 | 2025-11-05   | Геометров Александр Игоревич       | СЦ «Северный» (Самара)             | Бетова Юлия Александровна       | Обмен товара       | Смартфон Samsung Galaxy S26 FE Black            |        1
     53 | 2025-11-05   | Геометров Александр Игоревич       | СЦ «Северный» (Самара)             | Бетова Юлия Александровна       | Обмен товара       | Колонка JBL Xtreme 4 Black                      |        1
     51 | 2025-10-31   | Эчпочмакова Мария Денисовна        | СЦ «Северный» (Новосибирск)        | Нулёв Александр Евгеньевич      | Возврат            | Наушники Sony WF-1000XM6 Silver                 |        1
     51 | 2025-10-31   | Эчпочмакова Мария Денисовна        | СЦ «Северный» (Новосибирск)        | Нулёв Александр Евгеньевич      | Возврат            | Смартфон Xiaomi Poco X8 Pro Silver              |        1
     42 | 2025-10-02   | Сикюэлина Екатерина Павловна       | СЦ «Северный» (Новосибирск)        | Агар-агаров Дмитрий Геннадьевич | Гарантийный случай | Ноутбук ASUS ProArt P16 Silver                  |        1
     42 | 2025-10-02   | Сикюэлина Екатерина Павловна       | СЦ «Северный» (Новосибирск)        | Агар-агаров Дмитрий Геннадьевич | Гарантийный случай | Пылесос Bosch Unlimited 10 Black                |        1
     42 | 2025-10-02   | Сикюэлина Екатерина Павловна       | СЦ «Северный» (Новосибирск)        | Агар-агаров Дмитрий Геннадьевич | Гарантийный случай | Ноутбук ASUS ProArt P16 Black                   |        1
     37 | 2025-09-19   | Лампочкина Мария Денисовна         | СЦ «Северный» (Екатеринбург)       | Снеговиков Дмитрий Геннадьевич  | Гарантийный случай | Пылесос Bosch Unlimited 9 Silver                |        1
     23 | 2025-08-07   | Домовёнкина Мария Денисовна        | СЦ «Центральный» (Нижний Новгород) | Троянова Юлия Александровна     | Обмен товара       | Пылесос Bosch Unlimited 9 Silver                |        1
     23 | 2025-08-07   | Домовёнкина Мария Денисовна        | СЦ «Центральный» (Нижний Новгород) | Троянова Юлия Александровна     | Обмен товара       | Смартфон Xiaomi Redmi Note 17 Pro Black         |        1
     16 | 2025-07-18   | Стеклова Мария Денисовна           | СЦ «Центральный» (Ростов-на-Дону)  | Агар-агарова Анна Васильевна    | Возврат            | Ноутбук Lenovo IdeaPad Slim 5i Gen 11 Black     |        1
*/

-- Подтверждённые неисправности
SELECT sr.report_date,
       sr.id_report,
       e.fio  AS master_fio,
       c.fio  AS client_fio,
       p.serial_number,
       p.name AS product_name,
       dt.defect_name,
       dct.decision_name,
       sri.cost
FROM ServiceReport sr
         JOIN ServiceReportItem sri ON sr.id_report = sri.id_report
         JOIN RequestItem ri ON sri.id_item = ri.id_item
         JOIN Product p ON ri.id_product = p.id_product
         JOIN Request r ON sr.id_req = r.id_req
         JOIN Client c ON r.id_client = c.id_client
         JOIN Employee e ON sr.id_emp = e.id_emp
         JOIN DefectType dt ON sri.id_defect = dt.id_defect
         JOIN DecisionType dct ON sri.id_decision = dct.id_decision
WHERE dt.defect_name <> 'Дефект не обнаружен'
ORDER BY sr.report_date DESC, sri.cost DESC
LIMIT 20;
/*
 report_date | id_report |           master_fio            |            client_fio             |   serial_number   |               product_name               |       defect_name        |      decision_name       |   cost
-------------+-----------+---------------------------------+-----------------------------------+-------------------+------------------------------------------+--------------------------+--------------------------+----------
 2026-09-22  |       114 | Нулёва Юлия Александровна       | Измерительнова Екатерина Павловна | SN-SAM-2026-00005 | Смартфон Samsung Galaxy A57 Black        | Заводской брак           | Замена товара            |     0.00
 2026-09-22  |       115 | Агар-агарова Юлия Александровна | Сикюэлин Егор Евгеньевич          | SN-SAM-2026-00001 | Смартфон Samsung Galaxy S26 Black        | Заводской брак           | Замена товара            |     0.00
 2026-09-15  |       113 | Троянов Дмитрий Геннадьевич     | Кулебякин Александр Игоревич      | SN-SON-2025-00064 | Наушники Sony WF-1000XM6 Silver          | Заводской брак           | Возврат денежных средств |     0.00
 2026-09-14  |       112 | Трефов Максим Владимирович      | Домовёнкин Александр Игоревич     | SN-LG-2025-00086  | Монитор LG UltraGear 27GX704A Silver     | Следы попадания жидкости | Платный ремонт           | 14115.01
 2026-09-05  |       110 | Четырёв Дмитрий Геннадьевич     | Циклова Мария Денисовна           | SN-SON-2026-00067 | Колонка Sony SRS-XG300 Black             | Программный сбой         | Гарантийный ремонт       |  6835.46
 2026-09-05  |       110 | Четырёв Дмитрий Геннадьевич     | Циклова Мария Денисовна           | SN-XIA-2026-00017 | Смартфон Xiaomi Poco X8 Pro Black        | Программный сбой         | Гарантийный ремонт       |     0.00
 2026-09-03  |       111 | Ванадиев Максим Владимирович    | Лампочкина Анна Владимировна      | SN-LG-2026-00083  | Монитор LG UltraGear 45GX900A Black      | Заводской брак           | Замена товара            |     0.00
 2026-08-28  |       108 | Агар-агарова Юлия Александровна | Измерительнов Александр Игоревич  | SN-ASU-2025-00026 | Ноутбук ASUS Vivobook S16 Silver         | Естественный износ       | Отказ в обслуживании     |     0.00
 2026-08-27  |       109 | Бетов Максим Владимирович       | Сикюэлина Екатерина Павловна      | SN-SAM-2026-00001 | Смартфон Samsung Galaxy S26 Black        | Заводской брак           | Гарантийный ремонт       |     0.00
 2026-08-27  |       109 | Бетов Максим Владимирович       | Сикюэлина Екатерина Павловна      | SN-SAM-2026-00005 | Смартфон Samsung Galaxy A57 Black        | Заводской брак           | Замена товара            |     0.00
 2026-08-23  |       106 | Троянов Дмитрий Геннадьевич     | Стеклов Александр Игоревич        | SN-PHI-2025-00056 | Парогенератор Philips PerfectCare Silver | Программный сбой         | Замена товара            |     0.00
 2026-08-23  |       106 | Троянов Дмитрий Геннадьевич     | Стеклов Александр Игоревич        | SN-LEN-2026-00039 | Ноутбук Lenovo ThinkBook 14 Gen 9 Black  | Заводской брак           | Замена товара            |     0.00
 2026-08-18  |       105 | Трефова Анна Васильевна         | Геометрова Анна Владимировна      | SN-PHI-2026-00057 | Триммер Philips OneBlade Pro Black       | Механическое повреждение | Отказ в обслуживании     |     0.00
 2026-08-18  |       105 | Трефова Анна Васильевна         | Геометрова Анна Владимировна      | SN-SAM-2025-00008 | Смартфон Samsung Galaxy Z Flip 8 Silver  | Естественный износ       | Отказ в обслуживании     |     0.00
 2026-08-18  |       105 | Трефова Анна Васильевна         | Геометрова Анна Владимировна      | SN-XIA-2026-00017 | Смартфон Xiaomi Poco X8 Pro Black        | Следы попадания жидкости | Отказ в обслуживании     |     0.00
 2026-08-08  |       102 | Агар-агарова Юлия Александровна | Единичкина Мария Денисовна        | SN-ASU-2025-00028 | Ноутбук ASUS ROG Strix G18 Silver        | Заводской брак           | Гарантийный ремонт       |  1671.15
 2026-08-08  |       102 | Агар-агарова Юлия Александровна | Единичкина Мария Денисовна        | SN-SAM-2026-00003 | Смартфон Samsung Galaxy S26 Ultra Black  | Заводской брак           | Замена товара            |     0.00
 2026-08-07  |       104 | Снеговикова Юлия Александровна  | Эчпочмаков Егор Евгеньевич        | SN-SAM-2025-00004 | Смартфон Samsung Galaxy S26 Ultra Silver | Программный сбой         | Платный ремонт           | 12874.12
 2026-08-07  |       104 | Снеговикова Юлия Александровна  | Эчпочмаков Егор Евгеньевич        | SN-LG-2026-00081  | Монитор LG UltraGear 34GX900A Black      | Следы попадания жидкости | Платный ремонт           |  9814.39
 2026-08-07  |       104 | Снеговикова Юлия Александровна  | Эчпочмаков Егор Евгеньевич        | SN-LG-2025-00086  | Монитор LG UltraGear 27GX704A Silver     | Программный сбой         | Платный ремонт           |  1898.50
*/

-- Количество сломанных самоваров
SELECT COUNT(sri.id_res) AS broken_samovars_count
FROM Product p
         JOIN RequestItem ri ON p.id_product = ri.id_product
         JOIN ServiceReportItem sri ON ri.id_item = sri.id_item
         JOIN DefectType dt ON sri.id_defect = dt.id_defect
WHERE (p.name ILIKE '%самовар%' OR p.category ILIKE '%самовар%')
  AND dt.defect_name <> 'Дефект не обнаружен';
/*
 broken_samovars_count
-----------------------
                     0
*/

-- Поиск сервисных центров без хотя бы одной заявки и подсчёт сотрудников в них
SELECT sc.id_sc,
       sc.name,
       sc.city,
       sc.address,
       COUNT(DISTINCT e.id_emp) AS employees_count
FROM ServiceCenter sc
         LEFT JOIN Request r ON sc.id_sc = r.id_sc
         LEFT JOIN Employee e ON sc.id_sc = e.id_sc
WHERE r.id_req IS NULL
GROUP BY sc.id_sc, sc.name, sc.city, sc.address
ORDER BY sc.id_sc;
/*
 id_sc |          name          | city |      address       | employees_count
-------+------------------------+------+--------------------+-----------------
    28 | СЦ «Центральный» (Уфа) | Уфа  | пр. Октября, д. 37 |               1
    29 | СЦ «Северный» (Уфа)    | Уфа  | пр. Октября, д. 42 |               0
    30 | СЦ «Южный» (Уфа)       | Уфа  | пр. Октября, д. 47 |               0
*/

-- Самые возвращаемые товары
SELECT p.id_product,
       p.name,
       p.category,
       COUNT(DISTINCT r.id_req) AS return_requests_count,
       SUM(ri.quantity)         AS total_returned_qty
FROM Product p
         JOIN RequestItem ri ON p.id_product = ri.id_product
         JOIN Request r ON ri.id_req = r.id_req
         JOIN RequestType rt ON r.id_type = rt.id_type
WHERE rt.type_name = 'Возврат'
GROUP BY p.id_product, p.name, p.category
HAVING SUM(ri.quantity) >= 2
ORDER BY total_returned_qty DESC, return_requests_count DESC, p.name
LIMIT 10;
/*
 id_product |                     name                     |    category     | return_requests_count | total_returned_qty
------------+----------------------------------------------+-----------------+-----------------------+--------------------
         79 | Наушники JBL Tune 770NC Black                | Аудиотехника    |                     3 |                  3
         17 | Смартфон Xiaomi Poco X8 Pro Black            | Смартфоны       |                     3 |                  3
         57 | Триммер Philips OneBlade Pro Black           | Бытовая техника |                     3 |                  3
         85 | Монитор LG UltraGear 27GX704A Black          | Мониторы и ТВ   |                     1 |                  3
         59 | Аэрогриль Philips Airfryer Dual Basket Black | Бытовая техника |                     2 |                  2
         83 | Монитор LG UltraGear 45GX900A Black          | Мониторы и ТВ   |                     2 |                  2
         64 | Наушники Sony WF-1000XM6 Silver              | Аудиотехника    |                     2 |                  2
         61 | Наушники Sony WH-1000XM6 Black               | Аудиотехника    |                     2 |                  2
         25 | Ноутбук ASUS Vivobook S16 Black              | Ноутбуки        |                     2 |                  2
         33 | Ноутбук Lenovo IdeaPad Slim 5i Gen 11 Black  | Ноутбуки        |                     2 |                  2
*/

-- Самые продуктивные сотрудники по количеству обработанных заявок (выполненных или отклонённых)
SELECT e.id_emp,
       e.fio,
       e.position,
       sc.name                      AS service_center,
       COUNT(DISTINCT sr.id_report) AS processed_reports,
       COUNT(sri.id_res)            AS serviced_items_count
FROM Employee e
         JOIN ServiceCenter sc ON e.id_sc = sc.id_sc
         JOIN ServiceReport sr ON e.id_emp = sr.id_emp
         JOIN ServiceReportItem sri ON sr.id_report = sri.id_report
GROUP BY e.id_emp, e.fio, e.position, sc.name
HAVING COUNT(DISTINCT sr.id_report) >= 3
ORDER BY processed_reports DESC, serviced_items_count DESC
LIMIT 10;
/*
 id_emp |               fio                |         position         |          service_center           | processed_reports | serviced_items_count
--------+----------------------------------+--------------------------+-----------------------------------+-------------------+----------------------
     18 | Агар-агарова Юлия Александровна  | Сотрудник приёма товаров | СЦ «Южный» (Новосибирск)          |                 6 |                   16
     26 | Четырёв Максим Владимирович      | Инженер-диагност         | СЦ «Северный» (Санкт-Петербург)   |                 6 |                   16
     20 | Агар-агаров Александр Евгеньевич | Эксперт                  | СЦ «Северный» (Ростов-на-Дону)    |                 5 |                   10
     19 | Агар-агарова Анна Васильевна     | Старший управляющий      | СЦ «Центральный» (Ростов-на-Дону) |                 5 |                    9
     21 | Бетов Максим Владимирович        | Инженер-диагност         | СЦ «Южный» (Ростов-на-Дону)       |                 5 |                    8
     27 | Четырёв Дмитрий Геннадьевич      | Мастер-ремонтник         | СЦ «Южный» (Санкт-Петербург)      |                 4 |                   10
     36 | Юникод Максим Владимирович       | Инженер-диагност         | СЦ «Северный» (Краснодар)         |                 4 |                   10
     12 | Троянов Дмитрий Геннадьевич      | Мастер-ремонтник         | СЦ «Южный» (Москва)               |                 4 |                    7
     23 | Бетова Юлия Александровна        | Сотрудник приёма товаров | СЦ «Северный» (Самара)            |                 4 |                    7
     44 | Нулёва Анна Васильевна           | Старший управляющий      | СЦ «Центральный» (Новосибирск)    |                 3 |                    9
*/

-- Товары, которые чаще всего ломаются
SELECT p.id_product,
       p.name,
       p.category,
       COUNT(sri.id_res) AS confirmed_defects_count
FROM Product p
         JOIN RequestItem ri ON p.id_product = ri.id_product
         JOIN ServiceReportItem sri ON ri.id_item = sri.id_item
         JOIN DefectType dt ON sri.id_defect = dt.id_defect
WHERE dt.defect_name <> 'Дефект не обнаружен'
GROUP BY p.id_product, p.name, p.category
HAVING COUNT(sri.id_res) >= 2
ORDER BY confirmed_defects_count DESC, p.name
LIMIT 10;
/*
 id_product |                     name                     |   category   | confirmed_defects_count
------------+----------------------------------------------+--------------+-------------------------
          5 | Смартфон Samsung Galaxy A57 Black            | Смартфоны    |                       6
         34 | Ноутбук Lenovo IdeaPad Slim 5i Gen 11 Silver | Ноутбуки     |                       5
          1 | Смартфон Samsung Galaxy S26 Black            | Смартфоны    |                       5
         17 | Смартфон Xiaomi Poco X8 Pro Black            | Смартфоны    |                       5
         72 | Колонка JBL Charge 6 Silver                  | Аудиотехника |                       4
         77 | Колонка JBL Go 4 Black                       | Аудиотехника |                       4
         79 | Наушники JBL Tune 770NC Black                | Аудиотехника |                       4
         28 | Ноутбук ASUS ROG Strix G18 Silver            | Ноутбуки     |                       4
         25 | Ноутбук ASUS Vivobook S16 Black              | Ноутбуки     |                       4
         22 | Ноутбук ASUS Zenbook S 14 Silver             | Ноутбуки     |                       4
*/

-- Товары со стоимостью ремонта выше средней
SELECT p.name                                                                        AS product_name,
       dct.decision_name,
       sri.cost,
       ROUND((SELECT AVG(cost) FROM ServiceReportItem WHERE cost > 0), 2)            AS avg_paid_cost,
       ROUND(sri.cost - (SELECT AVG(cost) FROM ServiceReportItem WHERE cost > 0), 2) AS diff_above_avg
FROM ServiceReportItem sri
         JOIN RequestItem ri ON sri.id_item = ri.id_item
         JOIN Product p ON ri.id_product = p.id_product
         JOIN DecisionType dct ON sri.id_decision = dct.id_decision
WHERE sri.cost > (SELECT AVG(cost) FROM ServiceReportItem WHERE cost > 0)
ORDER BY sri.cost DESC;
/*
                 product_name                 |   decision_name    |   cost   | avg_paid_cost | diff_above_avg
----------------------------------------------+--------------------+----------+---------------+----------------
 Колонка JBL Xtreme 4 Silver                  | Платный ремонт     | 14191.50 |       6097.31 |        8094.19
 Монитор LG UltraGear 27GX704A Silver         | Платный ремонт     | 14115.01 |       6097.31 |        8017.70
 Телевизор LG OLED C6 55 Silver               | Платный ремонт     | 13448.97 |       6097.31 |        7351.66
 Ноутбук ASUS Zenbook S 14 Silver             | Платный ремонт     | 13217.29 |       6097.31 |        7119.98
 Смартфон Samsung Galaxy S26 Ultra Silver     | Платный ремонт     | 12874.12 |       6097.31 |        6776.81
 Ноутбук ASUS ROG Strix G18 Black             | Платный ремонт     | 12439.42 |       6097.31 |        6342.11
 Колонка JBL Go 4 Black                       | Платный ремонт     | 12114.92 |       6097.31 |        6017.61
 Ноутбук ASUS ProArt P16 Black                | Платный ремонт     | 11544.03 |       6097.31 |        5446.72
 Колонка JBL Charge 6 Silver                  | Платный ремонт     | 11489.14 |       6097.31 |        5391.83
 Ноутбук ASUS Vivobook S16 Silver             | Платный ремонт     | 10557.36 |       6097.31 |        4460.05
 Колонка JBL Xtreme 4 Black                   | Платный ремонт     | 10553.79 |       6097.31 |        4456.48
 Смартфон Samsung Galaxy S26 FE Black         | Платный ремонт     | 10417.57 |       6097.31 |        4320.26
 Аэрогриль Philips Airfryer Dual Basket Black | Платный ремонт     | 10283.99 |       6097.31 |        4186.68
 Монитор LG UltraGear 45GX900A Silver         | Платный ремонт     | 10125.33 |       6097.31 |        4028.02
 Монитор LG UltraGear 34GX900A Black          | Платный ремонт     |  9814.39 |       6097.31 |        3717.08
 Телевизор LG OLED C6 55 Black                | Платный ремонт     |  9728.69 |       6097.31 |        3631.38
 Смартфон Xiaomi Poco X8 Pro Silver           | Платный ремонт     |  9668.55 |       6097.31 |        3571.24
 Наушники JBL Tune 770NC Black                | Платный ремонт     |  9524.19 |       6097.31 |        3426.88
 Ноутбук Lenovo IdeaPad Slim 5i Gen 11 Silver | Платный ремонт     |  9233.12 |       6097.31 |        3135.81
 Пылесос Bosch Unlimited 10 Black             | Платный ремонт     |  8787.66 |       6097.31 |        2690.35
 Монитор LG UltraGear 45GX900A Silver         | Платный ремонт     |  8267.08 |       6097.31 |        2169.77
 Наушники Sony WH-1000XM4C Black              | Платный ремонт     |  8208.76 |       6097.31 |        2111.45
 Колонка JBL Go 4 Black                       | Платный ремонт     |  7245.54 |       6097.31 |        1148.23
 Смартфон Xiaomi Poco X8 Pro Black            | Гарантийный ремонт |  7229.48 |       6097.31 |        1132.17
 Смартфон Samsung Galaxy S26 Black            | Платный ремонт     |  6856.23 |       6097.31 |         758.92
 Колонка Sony SRS-XG300 Black                 | Гарантийный ремонт |  6835.46 |       6097.31 |         738.15
 Саундбар Sony HT-S400 Silver                 | Платный ремонт     |  6160.84 |       6097.31 |          63.53
*/

-- Клиенты с товарами, на которые распространяется гарантия, и без отклонённых заявок
SELECT c.id_client,
       c.fio,
       c.phone,
       c.email
FROM Client c
WHERE c.id_client IN (SELECT r.id_client
                      FROM Request r
                               JOIN RequestType rt ON r.id_type = rt.id_type
                      WHERE rt.type_name = 'Гарантийный случай')
  AND NOT EXISTS (SELECT 1
                  FROM Request r2
                           JOIN RequestStatus rs ON r2.id_status = rs.id_status
                  WHERE r2.id_client = c.id_client
                    AND rs.status_name = 'Отклонена')
ORDER BY c.fio;
/*
 id_client |                fio                |       phone        |               email
-----------+-----------------------------------+--------------------+-----------------------------------
        21 | Вычислительнов Александр Игоревич | +7 (001) 320-30-35 | vychislitelnov.a20@example.ru
        25 | Вычислительнов Егор Евгеньевич    | +7 (001) 324-34-39 | vychislitelnov.yegor24@example.ru
        24 | Вычислительнова Анна Владимировна | +7 (001) 323-33-38 | vychislitelnova.anna23@example.ru
        22 | Вычислительнова Мария Денисовна   | +7 (001) 321-31-36 |
        41 | Геометров Александр Игоревич      | +7 (001) 340-50-55 | geometrov.a40@example.ru
        43 | Геометрова Екатерина Павловна     | +7 (001) 342-52-57 |
        47 | Домовёнкина Мария Денисовна       | +7 (001) 346-56-61 | domovonkina.m46@example.ru
         2 | Единичкина Мария Денисовна        | +7 (001) 301-11-16 | edinichkina.m1@example.ru
        15 | Измерительнов Егор Евгеньевич     | +7 (001) 314-24-29 |
        13 | Измерительнова Екатерина Павловна | +7 (001) 312-22-27 | izmeritelnova.e12@example.ru
         6 | Кулебякин Александр Игоревич      | +7 (001) 305-15-20 | kulebyakin.a5@example.ru
        38 | Лампочкина Екатерина Павловна     | +7 (001) 337-47-52 | lampochkina.e37@example.ru
        37 | Лампочкина Мария Денисовна        | +7 (001) 336-46-51 | lampochkina.m36@example.ru
        16 | Сикюэлин Александр Игоревич       | +7 (001) 315-25-30 | sikyuelin.a15@example.ru
        18 | Сикюэлина Екатерина Павловна      | +7 (001) 317-27-32 | sikyuelina.e17@example.ru
        51 | Стеклов Александр Игоревич        | +7 (001) 350-60-65 | steklov.a50@example.ru
        53 | Стеклова Екатерина Павловна       | +7 (001) 352-62-67 | steklova.e52@example.ru
        31 | Циклов Александр Игоревич         | +7 (001) 330-40-45 | tsiklov.a30@example.ru
        35 | Циклов Егор Евгеньевич            | +7 (001) 334-44-49 | tsiklov.yegor34@example.ru
        32 | Циклова Мария Денисовна           | +7 (001) 331-41-46 | tsiklova.m31@example.ru
        28 | Эчпочмакова Екатерина Павловна    | +7 (001) 327-37-42 | echpochmakova.e27@example.ru
*/

-- Общее количество ремонтов (гарантийных и платных), города с ними, их общая и средняя стоимости
WITH repair_items AS (SELECT dct.decision_name,
                             sc.city,
                             sri.cost
                      FROM ServiceReportItem sri
                               JOIN DecisionType dct ON sri.id_decision = dct.id_decision
                               JOIN ServiceReport sr ON sri.id_report = sr.id_report
                               JOIN Request r ON sr.id_req = r.id_req
                               JOIN ServiceCenter sc ON r.id_sc = sc.id_sc
                      WHERE dct.decision_name IN ('Гарантийный ремонт', 'Платный ремонт'))
SELECT decision_name             AS repair_type,
       COUNT(*)                  AS repairs_count,
       COUNT(DISTINCT city)      AS cities_covered,
       COALESCE(SUM(cost), 0.00) AS total_cost,
       ROUND(AVG(cost), 2)       AS avg_cost
FROM repair_items
GROUP BY decision_name

UNION ALL

SELECT 'ИТОГО ВСЕХ РЕМОНТОВ',
       COUNT(*),
       COUNT(DISTINCT city),
       COALESCE(SUM(cost), 0.00),
       ROUND(AVG(cost), 2)
FROM repair_items
ORDER BY repairs_count ASC;
/*
     repair_type     | repairs_count | cities_covered | total_cost | avg_cost
---------------------+---------------+----------------+------------+----------
 Гарантийный ремонт  |            26 |              7 |   50445.22 |  1940.20
 Платный ремонт      |            37 |              9 |  305859.25 |  8266.47
 ИТОГО ВСЕХ РЕМОНТОВ |            63 |              9 |  356304.47 |  5655.63
*/

-- Товар с самым большим количеством гарантийных случаев в каждой категории с общим рангом и долей в % от штук товара, сданных по гарантийным случаям
WITH ranked_warranty AS (
    SELECT p.id_product,
           p.name,
           p.category,
           SUM(ri.quantity)                             AS warranty_units,
           RANK() OVER (ORDER BY SUM(ri.quantity) DESC) AS global_rank,
           ROW_NUMBER() OVER (
               PARTITION BY p.category
               ORDER BY SUM(ri.quantity) DESC, COUNT(ri.id_item) DESC, p.name ASC
               )                                            AS rn_in_category,
           ROUND(
                   100.0 * SUM(ri.quantity) / SUM(SUM(ri.quantity)) OVER (),
                   2
           )                                            AS share_pct
    FROM Product p
             JOIN RequestItem ri ON p.id_product = ri.id_product
             JOIN Request r ON ri.id_req = r.id_req
             JOIN RequestType rt ON r.id_type = rt.id_type
    WHERE rt.type_name = 'Гарантийный случай'
    GROUP BY p.id_product, p.name, p.category
)
SELECT id_product,
       name,
       category,
       warranty_units,
       global_rank,
       share_pct
FROM ranked_warranty
WHERE rn_in_category = 1
ORDER BY warranty_units DESC, category;
/*
 id_product |                  name                   |    category     | warranty_units | global_rank | share_pct
------------+-----------------------------------------+-----------------+----------------+-------------+-----------
         57 | Триммер Philips OneBlade Pro Black      | Бытовая техника |              3 |           1 |      4.62
          3 | Смартфон Samsung Galaxy S26 Ultra Black | Смартфоны       |              3 |           1 |      4.62
         76 | Колонка JBL Xtreme 4 Silver             | Аудиотехника    |              2 |           3 |      3.08
         85 | Монитор LG UltraGear 27GX704A Black     | Мониторы и ТВ   |              2 |           3 |      3.08
         30 | Ноутбук ASUS ProArt P16 Silver          | Ноутбуки        |              2 |           3 |      3.08
*/

-- Товары, для которых был возврат и гарантийный случай
SELECT p.id_product, p.name, p.category
FROM Product p
         JOIN RequestItem ri ON p.id_product = ri.id_product
         JOIN Request r ON ri.id_req = r.id_req
         JOIN RequestType rt ON r.id_type = rt.id_type
WHERE rt.type_name = 'Возврат'

INTERSECT

SELECT p.id_product, p.name, p.category
FROM Product p
         JOIN RequestItem ri ON p.id_product = ri.id_product
         JOIN Request r ON ri.id_req = r.id_req
         JOIN RequestType rt ON r.id_type = rt.id_type
WHERE rt.type_name = 'Гарантийный случай'
ORDER BY category, name;
/*
 id_product |                     name                     |    category
------------+----------------------------------------------+-----------------
         72 | Колонка JBL Charge 6 Silver                  | Аудиотехника
         77 | Колонка JBL Go 4 Black                       | Аудиотехника
         64 | Наушники Sony WF-1000XM6 Silver              | Аудиотехника
         61 | Наушники Sony WH-1000XM6 Black               | Аудиотехника
         51 | Кофемашина Philips LatteGo 5500 Black        | Бытовая техника
         56 | Парогенератор Philips PerfectCare Silver     | Бытовая техника
         41 | Пылесос Bosch Unlimited 10 Black             | Бытовая техника
         57 | Триммер Philips OneBlade Pro Black           | Бытовая техника
         85 | Монитор LG UltraGear 27GX704A Black          | Мониторы и ТВ
         82 | Монитор LG UltraGear 34GX900A Silver         | Мониторы и ТВ
         83 | Монитор LG UltraGear 45GX900A Black          | Мониторы и ТВ
         88 | Телевизор LG OLED C6 55 Silver               | Мониторы и ТВ
         29 | Ноутбук ASUS ProArt P16 Black                | Ноутбуки
         24 | Ноутбук ASUS ROG Zephyrus G14 Silver         | Ноутбуки
         25 | Ноутбук ASUS Vivobook S16 Black              | Ноутбуки
         34 | Ноутбук Lenovo IdeaPad Slim 5i Gen 11 Silver | Ноутбуки
         35 | Ноутбук Lenovo Legion Pro 7i Gen 10 Black    | Ноутбуки
         36 | Ноутбук Lenovo Legion Pro 7i Gen 10 Silver   | Ноутбуки
         39 | Ноутбук Lenovo ThinkBook 14 Gen 9 Black      | Ноутбуки
         40 | Ноутбук Lenovo ThinkBook 14 Gen 9 Silver     | Ноутбуки
          5 | Смартфон Samsung Galaxy A57 Black            | Смартфоны
          3 | Смартфон Samsung Galaxy S26 Ultra Black      | Смартфоны
          8 | Смартфон Samsung Galaxy Z Flip 8 Silver      | Смартфоны
         14 | Смартфон Xiaomi 18 Pro Silver                | Смартфоны
         17 | Смартфон Xiaomi Poco X8 Pro Black            | Смартфоны
         15 | Смартфон Xiaomi Redmi Note 17 Pro Black      | Смартфоны
*/

-- Данные клиента и время обработки заявок
SELECT r.id_req,
       c.fio                                                             AS client_fio,
       c.phone || COALESCE(' (' || c.email || ')', ' (email не указан)') AS client_contacts,
       sc.city,
       rs.status_name,
       TO_CHAR(r.created_at, 'DD.MM.YYYY')                               AS created_date,
       COALESCE(TO_CHAR(r.completed_at, 'DD.MM.YYYY'), 'Не завершена')   AS completed_date,
       ROUND(
               (EXTRACT(EPOCH FROM (r.completed_at - r.created_at)) / 86400.0)::NUMERIC,
               1
       )                                                                 AS processing_days,
       CASE
           WHEN r.completed_at IS NULL THEN 'Ещё в работе'
           WHEN r.completed_at - r.created_at <= INTERVAL '3 days' THEN 'Быстро (до 3 дней)'
           WHEN r.completed_at - r.created_at <= INTERVAL '7 days' THEN 'В норме (4-7 дней)'
           ELSE 'Долго (более 7 дней)'
           END                                                           AS processing_speed
FROM Request r
         JOIN Client c ON r.id_client = c.id_client
         JOIN ServiceCenter sc ON r.id_sc = sc.id_sc
         JOIN RequestStatus rs ON r.id_status = rs.id_status
ORDER BY r.created_at DESC
LIMIT 15;
/*
 id_req |            client_fio             |                    client_contacts                     |      city       |   status_name   | created_date | completed_date | processing_days |   processing_speed
--------+-----------------------------------+--------------------------------------------------------+-----------------+-----------------+--------------+----------------+-----------------+----------------------
    160 | Циклова Анна Владимировна         | +7 (001) 333-43-48 (tsiklova.anna33@example.ru)        | Самара          | Отменена        | 21.09.2026   | 22.09.2026     |             0.7 | Быстро (до 3 дней)
    159 | Эчпочмакова Мария Денисовна       | +7 (001) 326-36-41 (echpochmakova.m26@example.ru)      | Ростов-на-Дону  | В работе        | 20.09.2026   | Не завершена   |                 | Ещё в работе
    158 | Сикюэлин Егор Евгеньевич          | +7 (001) 319-29-34 (sikyuelin.yegor19@example.ru)      | Новосибирск     | Выполнена       | 16.09.2026   | 22.09.2026     |             6.2 | В норме (4-7 дней)
    157 | Измерительнова Екатерина Павловна | +7 (001) 312-22-27 (izmeritelnova.e12@example.ru)      | Нижний Новгород | Выполнена       | 12.09.2026   | 22.09.2026     |            10.2 | Долго (более 7 дней)
    156 | Кулебякин Александр Игоревич      | +7 (001) 305-15-20 (kulebyakin.a5@example.ru)          | Москва          | Выполнена       | 10.09.2026   | 15.09.2026     |             5.2 | В норме (4-7 дней)
    155 | Стеклова Екатерина Павловна       | +7 (001) 352-62-67 (steklova.e52@example.ru)           | Краснодар       | В работе        | 07.09.2026   | Не завершена   |                 | Ещё в работе
    154 | Домовёнкин Александр Игоревич     | +7 (001) 345-55-60 (domovonkin.a45@example.ru)         | Казань          | Выполнена       | 04.09.2026   | 14.09.2026     |            10.3 | Долго (более 7 дней)
    153 | Лампочкина Анна Владимировна      | +7 (001) 338-48-53 (lampochkina.anna38@example.ru)     | Екатеринбург    | Выполнена       | 01.09.2026   | 03.09.2026     |             1.3 | Быстро (до 3 дней)
    152 | Циклова Мария Денисовна           | +7 (001) 331-41-46 (tsiklova.m31@example.ru)           | Санкт-Петербург | Выполнена       | 29.08.2026   | 05.09.2026     |             7.1 | Долго (более 7 дней)
    151 | Вычислительнов Егор Евгеньевич    | +7 (001) 324-34-39 (vychislitelnov.yegor24@example.ru) | Самара          | На рассмотрении | 27.08.2026   | Не завершена   |                 | Ещё в работе
    150 | Сикюэлина Екатерина Павловна      | +7 (001) 317-27-32 (sikyuelina.e17@example.ru)         | Ростов-на-Дону  | Выполнена       | 24.08.2026   | 27.08.2026     |             3.2 | В норме (4-7 дней)
    149 | Измерительнов Александр Игоревич  | +7 (001) 310-20-25 (izmeritelnov.a10@example.ru)       | Новосибирск     | Отклонена       | 20.08.2026   | 28.08.2026     |             8.2 | Долго (более 7 дней)
    148 | Единичкина Анна Владимировна      | +7 (001) 303-13-18 (edinichkina.anna3@example.ru)      | Нижний Новгород | Выполнена       | 17.08.2026   | 30.08.2026     |            13.2 | Долго (более 7 дней)
    147 | Стеклов Александр Игоревич        | +7 (001) 350-60-65 (steklov.a50@example.ru)            | Москва          | Выполнена       | 15.08.2026   | 23.08.2026     |             8.3 | Долго (более 7 дней)
    146 | Геометрова Анна Владимировна      | +7 (001) 343-53-58 (geometrova.anna43@example.ru)      | Краснодар       | Отклонена       | 10.08.2026   | 18.08.2026     |             8.0 | Долго (более 7 дней)
*/

-- Все заявки
CREATE OR REPLACE VIEW v_request_summary AS
SELECT r.id_req,
       r.created_at::DATE             AS created_date,
       r.completed_at::DATE           AS completed_date,
       c.fio                          AS client_fio,
       c.phone                        AS client_phone,
       sc.city                        AS service_city,
       sc.name                        AS service_center,
       COALESCE(e.fio, 'Не назначен') AS employee_fio,
       rt.type_name                   AS request_type,
       rs.status_name                 AS request_status,
       COUNT(DISTINCT ri.id_item)     AS items_positions,
       COALESCE(SUM(ri.quantity), 0)  AS total_units,
       COALESCE(SUM(sri.cost), 0.00)  AS total_service_cost
FROM Request r
         JOIN Client c ON r.id_client = c.id_client
         JOIN ServiceCenter sc ON r.id_sc = sc.id_sc
         LEFT JOIN Employee e ON r.id_emp = e.id_emp
         JOIN RequestType rt ON r.id_type = rt.id_type
         JOIN RequestStatus rs ON r.id_status = rs.id_status
         LEFT JOIN RequestItem ri ON r.id_req = ri.id_req
         LEFT JOIN ServiceReport sr ON r.id_req = sr.id_req
         LEFT JOIN ServiceReportItem sri ON sr.id_report = sri.id_report AND ri.id_item = sri.id_item
GROUP BY r.id_req, r.created_at, r.completed_at, c.fio, c.phone,
         sc.city, sc.name, e.fio, rt.type_name, rs.status_name;

-- Самые дорогие выполненные заявки на платный ремонт
SELECT id_req,
       created_date,
       client_fio,
       service_city,
       request_type,
       items_positions,
       total_service_cost
FROM v_request_summary
WHERE request_status = 'Выполнена'
  AND total_service_cost > 0
ORDER BY total_service_cost DESC
LIMIT 10;
/*
 id_req | created_date |             client_fio             |  service_city   |  request_type  | items_positions | total_service_cost
--------+--------------+------------------------------------+-----------------+----------------+-----------------+--------------------
     44 | 2025-10-10   | Циклова Мария Денисовна            | Самара          | Платный ремонт |               3 |           27413.57
     54 | 2025-11-08   | Домовёнкина Екатерина Павловна     | Санкт-Петербург | Платный ремонт |               3 |           24756.20
    144 | 2026-08-04   | Эчпочмаков Егор Евгеньевич         | Екатеринбург    | Платный ремонт |               3 |           24587.01
    119 | 2026-05-23   | Сикюэлина Мария Денисовна          | Краснодар       | Платный ремонт |               2 |           21672.54
     69 | 2025-12-24   | Геометров Егор Евгеньевич          | Новосибирск     | Платный ремонт |               2 |           21212.58
     84 | 2026-02-06   | Геометрова Мария Денисовна         | Москва          | Платный ремонт |               3 |           20277.39
     14 | 2025-07-12   | Лампочкина Екатерина Павловна      | Нижний Новгород | Платный ремонт |               3 |           19448.89
     59 | 2025-11-22   | Эчпочмакова Анна Владимировна      | Нижний Новгород | Платный ремонт |               2 |           18820.87
     89 | 2026-02-22   | Вычислительнова Екатерина Павловна | Санкт-Петербург | Платный ремонт |               2 |           18492.75
     39 | 2025-09-25   | Стеклов Александр Игоревич         | Краснодар       | Платный ремонт |               2 |           16286.17
*/
