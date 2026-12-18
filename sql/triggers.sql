DROP TABLE IF EXISTS RequestAuditLog;

CREATE TABLE RequestAuditLog
(
    id_audit      INTEGER GENERATED ALWAYS AS IDENTITY,
    id_req        INTEGER      NOT NULL,
    operation     VARCHAR(10)  NOT NULL,
    old_status_id INTEGER,
    new_status_id INTEGER,
    old_emp_id    INTEGER,
    new_emp_id    INTEGER,
    changed_by    VARCHAR(100) NOT NULL DEFAULT CURRENT_USER,
    changed_at    TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_request_audit PRIMARY KEY (id_audit),
    CONSTRAINT chk_audit_op CHECK (operation IN ('INSERT', 'UPDATE', 'DELETE'))
);

-- Триггер проверяет, что назначенный сотрудник принадлежит тому же СЦ, что и заявка, запрещает завершать заявку без сотрудника, ставит дату завершения
CREATE OR REPLACE FUNCTION fn_validate_request_before()
    RETURNS TRIGGER
    LANGUAGE plpgsql
AS
$$
DECLARE
    v_emp_sc      INTEGER;
    v_status_name VARCHAR(50);
BEGIN
    IF NEW.id_emp IS NOT NULL THEN
        SELECT id_sc
        INTO v_emp_sc
        FROM Employee
        WHERE id_emp = NEW.id_emp;

        IF v_emp_sc <> NEW.id_sc THEN
            RAISE EXCEPTION 'Сотрудник №% работает в СЦ №%, но заявка оформлена в СЦ №%',
                NEW.id_emp, v_emp_sc, NEW.id_sc;
        END IF;
    END IF;

    SELECT status_name
    INTO v_status_name
    FROM RequestStatus
    WHERE id_status = NEW.id_status;

    IF v_status_name IN ('Выполнена', 'Отклонена') AND NEW.id_emp IS NULL THEN
        RAISE EXCEPTION 'Нельзя установить статус "%": на заявку должен быть назначен сотрудник',
            v_status_name;
    END IF;

    IF v_status_name IN ('Выполнена', 'Отклонена', 'Отменена') THEN
        IF NEW.completed_at IS NULL THEN
            NEW.completed_at := CURRENT_TIMESTAMP;
        END IF;
    ELSE
        NEW.completed_at := NULL;
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_request_before_check ON Request;
CREATE TRIGGER trg_request_before_check
    BEFORE INSERT OR UPDATE
    ON Request
    FOR EACH ROW
EXECUTE FUNCTION fn_validate_request_before();

-- Триггер запрещает удалять заявки
CREATE OR REPLACE FUNCTION fn_forbid_request_delete()
    RETURNS TRIGGER
    LANGUAGE plpgsql
AS
$$
BEGIN
    RAISE EXCEPTION 'Запрещено удалять заявки! Необходимо поставить статус "Отменена"';
END;
$$;

DROP TRIGGER IF EXISTS trg_forbid_request_delete ON Request;
CREATE TRIGGER trg_forbid_request_delete
    BEFORE DELETE
    ON Request
    FOR EACH ROW
EXECUTE FUNCTION fn_forbid_request_delete();

-- Триггер запрещает добавлять, изменять и удалять товары в завершённых заявках, переносить товары в другую заявку
CREATE OR REPLACE FUNCTION fn_validate_request_item_after()
    RETURNS TRIGGER
    LANGUAGE plpgsql
AS
$$
DECLARE
    v_status_name VARCHAR(50);
BEGIN
    IF TG_OP IN ('INSERT', 'UPDATE') THEN
        SELECT rs.status_name
        INTO v_status_name
        FROM Request r
                 INNER JOIN RequestStatus rs ON r.id_status = rs.id_status
        WHERE r.id_req = NEW.id_req;

        IF FOUND AND v_status_name IN ('Выполнена', 'Отклонена', 'Отменена') THEN
            RAISE EXCEPTION 'Нельзя добавлять или изменять товары в обработанной заявке №% (статус "%")',
                NEW.id_req, v_status_name;
        END IF;
    END IF;

    IF TG_OP = 'UPDATE' AND OLD.id_req <> NEW.id_req THEN
        RAISE EXCEPTION 'Запрещено переносить товар из заявки №% в заявку №%',
            OLD.id_req, NEW.id_req;
    END IF;

    IF TG_OP = 'DELETE' THEN
        RAISE EXCEPTION 'Запрещено удалять товары из заявки №%', OLD.id_req;
    END IF;

    RETURN NULL;
END;
$$;

DROP TRIGGER IF EXISTS trg_request_item_after_check ON RequestItem;
CREATE TRIGGER trg_request_item_after_check
    AFTER INSERT OR UPDATE OR DELETE
    ON RequestItem
    FOR EACH ROW
EXECUTE FUNCTION fn_validate_request_item_after();

-- Триггер записывает действия в журнал
CREATE OR REPLACE FUNCTION fn_audit_request_changes()
    RETURNS TRIGGER
    LANGUAGE plpgsql
AS
$$
BEGIN
    IF TG_OP = 'INSERT' THEN
        INSERT INTO RequestAuditLog (id_req, operation, old_status_id, new_status_id, old_emp_id, new_emp_id)
        VALUES (NEW.id_req, 'INSERT', NULL, NEW.id_status, NULL, NEW.id_emp);
    ELSIF TG_OP = 'UPDATE' THEN
        IF OLD.id_status IS DISTINCT FROM NEW.id_status
            OR OLD.id_emp IS DISTINCT FROM NEW.id_emp
            OR OLD.id_sc IS DISTINCT FROM NEW.id_sc
            OR OLD.completed_at IS DISTINCT FROM NEW.completed_at THEN
            INSERT INTO RequestAuditLog (id_req, operation, old_status_id, new_status_id, old_emp_id, new_emp_id)
            VALUES (NEW.id_req, 'UPDATE', OLD.id_status, NEW.id_status, OLD.id_emp, NEW.id_emp);
        END IF;
    ELSIF TG_OP = 'DELETE' THEN
        INSERT INTO RequestAuditLog (id_req, operation, old_status_id, new_status_id, old_emp_id, new_emp_id)
        VALUES (OLD.id_req, 'DELETE', OLD.id_status, NULL, OLD.id_emp, NULL);
    END IF;

    RETURN NULL;
END;
$$;

DROP TRIGGER IF EXISTS trg_request_audit ON Request;
CREATE TRIGGER trg_request_audit
    AFTER INSERT OR UPDATE OR DELETE
    ON Request
    FOR EACH ROW
EXECUTE FUNCTION fn_audit_request_changes();

-- Триггер запрещает обновлять или удалять записи журнала
CREATE OR REPLACE FUNCTION fn_protect_audit_log()
    RETURNS TRIGGER
    LANGUAGE plpgsql
AS
$$
BEGIN
    RAISE EXCEPTION 'Запрещено изменять или удалять записи журнала аудита';
END;
$$;

DROP TRIGGER IF EXISTS trg_protect_request_audit ON RequestAuditLog;
CREATE TRIGGER trg_protect_request_audit
    BEFORE UPDATE OR DELETE
    ON RequestAuditLog
    FOR EACH ROW
EXECUTE FUNCTION fn_protect_audit_log();