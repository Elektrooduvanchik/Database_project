-- Функция вычисляет разницу между датами, если заявки не существует или она ещё не завершена, то возвращается NULL
CREATE OR REPLACE FUNCTION get_request_duration_days(p_id_req INTEGER)
    RETURNS NUMERIC(10, 2)
    LANGUAGE plpgsql
AS
$$
DECLARE
    v_created_at   TIMESTAMP;
    v_completed_at TIMESTAMP;
BEGIN
    SELECT created_at, completed_at
    INTO v_created_at, v_completed_at
    FROM Request
    WHERE id_req = p_id_req;

    IF NOT FOUND OR v_completed_at IS NULL THEN
        RETURN NULL;
    END IF;

    RETURN ROUND(
            (EXTRACT(EPOCH FROM (v_completed_at - v_created_at)) / 86400.0)::NUMERIC,
            2
           );
END;
$$;
/*
SELECT r.id_req,
       rs.status_name,
       r.created_at,
       r.completed_at,
       get_request_duration_days(r.id_req) AS duration_days
FROM Request r
         INNER JOIN RequestStatus rs ON r.id_status = rs.id_status
ORDER BY r.id_req
LIMIT 10;

 id_req |   status_name   |     created_at      |    completed_at     | duration_days
--------+-----------------+---------------------+---------------------+---------------
      1 | Отклонена       | 2025-06-02 17:08:00 | 2025-06-15 21:08:00 |         13.17
      2 | Отклонена       | 2025-06-05 11:59:00 | 2025-06-10 13:59:00 |          5.08
      3 | Новая           | 2025-06-07 10:04:00 |                     |
      4 | Отменена        | 2025-06-10 17:07:00 | 2025-06-11 00:07:00 |          0.29
      5 | На рассмотрении | 2025-06-15 09:45:00 |                     |
      6 | Выполнена       | 2025-06-16 10:13:00 | 2025-06-17 18:13:00 |          1.33
      7 | Выполнена       | 2025-06-20 10:02:00 | 2025-06-27 15:02:00 |          7.21
      8 | Выполнена       | 2025-06-24 16:13:00 | 2025-07-08 23:13:00 |         14.29
      9 | На рассмотрении | 2025-06-26 12:52:00 |                     |
     10 | На рассмотрении | 2025-06-30 10:16:00 |                     |
*/

-- Функция возвращает статистику за предыдущий переданному месяц
CREATE OR REPLACE FUNCTION get_previous_month_report(
    p_month DATE DEFAULT CURRENT_DATE
)
    RETURNS TABLE
            (
                report_period      VARCHAR(7),
                city_name          VARCHAR(100),
                sc_name            VARCHAR(200),
                total_requests     BIGINT,
                completed_requests BIGINT,
                rejected_requests  BIGINT,
                total_items        BIGINT,
                total_cost         NUMERIC(15, 2)
            )
    LANGUAGE plpgsql
AS
$$
DECLARE
    v_month_start DATE;
    v_month_end   DATE;
BEGIN
    IF p_month IS NULL THEN
        RAISE EXCEPTION 'Опорная дата для формирования отчёта не может быть NULL';
    END IF;

    v_month_end := DATE_TRUNC('month', p_month)::DATE;
    v_month_start := (v_month_end - INTERVAL '1 month')::DATE;

    RETURN QUERY
        SELECT TO_CHAR(v_month_start, 'YYYY-MM')::VARCHAR(7),
               sc.city,
               sc.name,
               COUNT(DISTINCT r.id_req),
               COUNT(DISTINCT r.id_req) FILTER (WHERE rs.status_name = 'Выполнена'),
               COUNT(DISTINCT r.id_req) FILTER (WHERE rs.status_name = 'Отклонена'),
               COALESCE(SUM(ri.quantity), 0)::BIGINT,
               COALESCE(SUM(sri.cost), 0.00)::NUMERIC(15, 2)
        FROM ServiceCenter sc
                 INNER JOIN Request r ON sc.id_sc = r.id_sc
                 INNER JOIN RequestStatus rs ON r.id_status = rs.id_status
                 LEFT JOIN RequestItem ri ON r.id_req = ri.id_req
                 LEFT JOIN ServiceReport sr ON r.id_req = sr.id_req
                 LEFT JOIN ServiceReportItem sri
                           ON sr.id_report = sri.id_report AND ri.id_item = sri.id_item
        WHERE r.created_at >= v_month_start::TIMESTAMP
          AND r.created_at < v_month_end::TIMESTAMP
        GROUP BY sc.id_sc, sc.city, sc.name
        ORDER BY COUNT(DISTINCT r.id_req) DESC,
                 COALESCE(SUM(sri.cost), 0.00) DESC,
                 sc.city;
END;
$$;
/*
SELECT *
FROM get_previous_month_report('2026-01-01');

 report_period |    city_name    |           sc_name            | total_requests | completed_requests | rejected_requests | total_items | total_cost
---------------+-----------------+------------------------------+----------------+--------------------+-------------------+-------------+------------
 2025-12       | Самара          | СЦ «Южный» (Самара)          |              2 |                  1 |                 1 |           5 |    4475.30
 2025-12       | Новосибирск     | СЦ «Южный» (Новосибирск)     |              1 |                  1 |                 0 |           2 |   21212.58
 2025-12       | Екатеринбург    | СЦ «Южный» (Екатеринбург)    |              1 |                  0 |                 0 |           1 |       0.00
 2025-12       | Казань          | СЦ «Южный» (Казань)          |              1 |                  0 |                 0 |           2 |       0.00
 2025-12       | Краснодар       | СЦ «Южный» (Краснодар)       |              1 |                  1 |                 0 |           3 |       0.00
 2025-12       | Москва          | СЦ «Южный» (Москва)          |              1 |                  1 |                 0 |           1 |       0.00
 2025-12       | Нижний Новгород | СЦ «Южный» (Нижний Новгород) |              1 |                  0 |                 0 |           3 |       0.00
 2025-12       | Ростов-на-Дону  | СЦ «Южный» (Ростов-на-Дону)  |              1 |                  1 |                 0 |           1 |       0.00
 2025-12       | Санкт-Петербург | СЦ «Южный» (Санкт-Петербург) |              1 |                  0 |                 1 |           2 |       0.00
*/

-- Функция проверяет, можно ли завершить обработку заявки. Если заявка существует, её статус не окончательный, в ней есть хотя бы один товар, составлен акт обслуживания и по каждому товару вынесено решение, то её можно её можно завершать
CREATE OR REPLACE FUNCTION complete_request(p_id_req INTEGER)
    RETURNS TEXT
    LANGUAGE plpgsql
AS
$$
DECLARE
    v_current_status VARCHAR(50);
    v_id_report      INTEGER;
    v_report_emp_id  INTEGER;
    v_total_items    INTEGER;
    v_undecided_cnt  INTEGER;
    v_done_status_id INTEGER;
BEGIN
    IF p_id_req IS NULL THEN
        RAISE EXCEPTION 'ID заявки не может быть NULL';
    END IF;

    SELECT rs.status_name
    INTO v_current_status
    FROM Request r
             INNER JOIN RequestStatus rs ON r.id_status = rs.id_status
    WHERE r.id_req = p_id_req;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Заявка с ID % не найдена', p_id_req;
    END IF;

    IF v_current_status IN ('Выполнена', 'Отклонена', 'Отменена') THEN
        RAISE EXCEPTION 'Невозможно завершить обработку заявки №%: текущий статус "%" является финальным',
            p_id_req, v_current_status;
    END IF;

    SELECT COUNT(*)
    INTO v_total_items
    FROM RequestItem
    WHERE id_req = p_id_req;

    IF v_total_items = 0 THEN
        RAISE EXCEPTION 'Невозможно завершить обработку заявки №%: в заявке отсутствуют товары', p_id_req;
    END IF;

    SELECT id_report, id_emp
    INTO v_id_report, v_report_emp_id
    FROM ServiceReport
    WHERE id_req = p_id_req;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Невозможно завершить обработку заявки №%: не составлен акт обслуживания (ServiceReport)', p_id_req;
    END IF;

    SELECT COUNT(ri.id_item)
    INTO v_undecided_cnt
    FROM RequestItem ri
             LEFT JOIN ServiceReportItem sri
                       ON ri.id_item = sri.id_item
                           AND sri.id_report = v_id_report
    WHERE ri.id_req = p_id_req
      AND (sri.id_res IS NULL OR sri.id_decision IS NULL);

    IF v_undecided_cnt > 0 THEN
        RAISE EXCEPTION 'Невозможно завершить обработку заявки №%: по % из % позиций товара не вынесено решение',
            p_id_req, v_undecided_cnt, v_total_items;
    END IF;

    SELECT id_status
    INTO v_done_status_id
    FROM RequestStatus
    WHERE status_name = 'Выполнена';

    IF NOT FOUND THEN
        RAISE EXCEPTION 'В справочнике RequestStatus отсутствует статус "Выполнена"';
    END IF;

    UPDATE Request
    SET id_status    = v_done_status_id,
        completed_at = CURRENT_TIMESTAMP,
        id_emp       = COALESCE(id_emp, v_report_emp_id)
    WHERE id_req = p_id_req;

    RETURN 'Заявка №' || p_id_req || ' успешно переведена в статус "Выполнена" (обработано позиций: ' || v_total_items || ').';
END;
$$;
/*
SELECT complete_request(r.id_req)
FROM Request r
         INNER JOIN RequestStatus rs ON r.id_status = rs.id_status
         LEFT JOIN ServiceReport sr ON r.id_req = sr.id_req
WHERE rs.status_name = 'В работе'
  AND sr.id_report IS NULL
ORDER BY r.id_req
LIMIT 1;

ОШИБКА:  Невозможно завершить обработку заявки №16: не составлен акт обслуживания (ServiceReport)
КОНТЕКСТ:  функция PL/pgSQL complete_request(integer), строка 44, оператор RAISE
*/
