-- Триггер 1. Корректная операция
UPDATE Request
SET id_emp = (SELECT id_emp FROM Employee WHERE id_sc = Request.id_sc LIMIT 1)
WHERE id_req = (
    SELECT r.id_req
    FROM Request r
             JOIN RequestStatus rs ON r.id_status = rs.id_status
    WHERE rs.status_name IN ('Новая', 'На рассмотрении', 'В работе')
    LIMIT 1
);
/*
UPDATE 1
*/

-- Триггер 1. Попытка назначить сотрудника из другого сервисного центра (блокируется fn_validate_request_before)
UPDATE Request
SET id_emp = (SELECT id_emp FROM Employee WHERE id_sc <> Request.id_sc LIMIT 1)
WHERE id_req = 1;
/*
ОШИБКА:  Сотрудник №2 работает в СЦ №2, но заявка оформлена в СЦ №1
КОНТЕКСТ:  функция PL/pgSQL fn_validate_request_before(), строка 13, оператор RAISE
*/

-- Триггер 2. Корректная операция
INSERT INTO RequestItem (id_req, id_product, quantity, reason)
VALUES (
           (SELECT r.id_req
            FROM Request r
                     JOIN RequestStatus rs ON r.id_status = rs.id_status
            WHERE rs.status_name = 'В работе'
            LIMIT 1),
           1,
           1,
           'Проверка триггера'
       );
/*
INSERT 0 1
*/

-- Триггер 2. Попытка удалить товар из существующей открытой заявки (блокируется fn_validate_request_item_after)
DELETE
FROM RequestItem
WHERE id_item = (
    SELECT ri.id_item
    FROM RequestItem ri
             JOIN Request r ON ri.id_req = r.id_req
             JOIN RequestStatus rs ON r.id_status = rs.id_status
    WHERE rs.status_name = 'В работе'
    LIMIT 1
);
/*
ОШИБКА:  Запрещено удалять товары из заявки №16
КОНТЕКСТ:  функция PL/pgSQL fn_validate_request_item_after(), строка 24, оператор RAISE
*/

-- Триггер 2. Попытка добавить товар в уже обработанную заявку со статусом «Выполнена» (блокируется fn_validate_request_item_after)
INSERT INTO RequestItem (id_req, id_product, quantity, reason)
VALUES (
           (SELECT r.id_req
            FROM Request r
                     JOIN RequestStatus rs ON r.id_status = rs.id_status
            WHERE rs.status_name = 'Выполнена'
            LIMIT 1),
           1,
           1,
           'Попытка добавить товар в обработанную заявку'
       );
/*
ОШИБКА:  Нельзя добавлять или изменять товары в обработанной заявке №6 (статус "Выполнена")
КОНТЕКСТ:  функция PL/pgSQL fn_validate_request_item_after(), строка 13, оператор RAISE
*/

-- Триггер 3. Корректная операция
UPDATE Request
SET id_status = (SELECT id_status FROM RequestStatus WHERE status_name = 'В работе'),
    id_emp    = (SELECT id_emp FROM Employee WHERE id_sc = Request.id_sc LIMIT 1)
WHERE id_req = (
    SELECT r.id_req
    FROM Request r
             JOIN RequestStatus rs ON r.id_status = rs.id_status
    WHERE rs.status_name IN ('Новая', 'На рассмотрении')
    LIMIT 1
);
/*
UPDATE 1
*/

-- Проверка журнала аудита
SELECT *
FROM RequestAuditLog
ORDER BY id_audit DESC
LIMIT 5;
/*
 id_audit | id_req | operation | old_status_id | new_status_id | old_emp_id | new_emp_id | changed_by |         changed_at
----------+--------+-----------+---------------+---------------+------------+------------+------------+----------------------------
        3 |      9 | UPDATE    |             2 |             3 |         25 |         25 | postgres   | 2026-12-18 12:45:56.01166
        2 |      5 | UPDATE    |             2 |             2 |         41 |         13 | postgres   | 2026-12-18 12:39:47.237328
        1 |      3 | UPDATE    |             1 |             1 |            |          7 | postgres   | 2026-12-18 09:39:37.607946
*/

-- Попытка удалить записи из журнала аудита (блокируется fn_protect_audit_log)
DELETE
FROM RequestAuditLog;
/*
ОШИБКА:  Запрещено изменять или удалять записи журнала аудита
КОНТЕКСТ:  функция PL/pgSQL fn_protect_audit_log(), строка 3, оператор RAISE
*/

-- Попытка удалить существующую заявку вместо её отмены (блокируется fn_forbid_request_delete)
DELETE
FROM Request
WHERE id_req = (
    SELECT r.id_req
    FROM Request r
             JOIN RequestStatus rs ON r.id_status = rs.id_status
    WHERE rs.status_name = 'В работе'
    LIMIT 1
);
/*
ОШИБКА:  Запрещено удалять заявки! Необходимо поставить статус "Отменена"
КОНТЕКСТ:  функция PL/pgSQL fn_forbid_request_delete(), строка 3, оператор RAISE
*/
