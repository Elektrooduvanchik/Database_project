-- Удаление таблиц в обратном порядке (чтобы избежать ошибок по внешним ключам)
DROP TABLE IF EXISTS ServiceReportItem;
DROP TABLE IF EXISTS ServiceReport;
DROP TABLE IF EXISTS RequestItem;
DROP TABLE IF EXISTS Request;
DROP TABLE IF EXISTS Employee;
DROP TABLE IF EXISTS ServiceCenter;
DROP TABLE IF EXISTS Product;
DROP TABLE IF EXISTS Client;
DROP TABLE IF EXISTS DecisionType;
DROP TABLE IF EXISTS DefectType;
DROP TABLE IF EXISTS RequestStatus;
DROP TABLE IF EXISTS RequestType;

-- 1. СПРАВОЧНИКИ

-- Тип заявки: Возврат, Гарантийный случай
CREATE TABLE RequestType
(
    id_type   SERIAL,
    type_name VARCHAR(50) NOT NULL,
    CONSTRAINT pk_request_type PRIMARY KEY (id_type),
    CONSTRAINT uq_request_type_name UNIQUE (type_name)
);

-- Статусы заявки: Новая, На рассмотрении, В работе, Выполнена, Отклонена, Отменена
CREATE TABLE RequestStatus
(
    id_status   SERIAL,
    status_name VARCHAR(50) NOT NULL,
    CONSTRAINT pk_request_status PRIMARY KEY (id_status),
    CONSTRAINT uq_request_status_name UNIQUE (status_name)
);

-- Типы дефектов: Заводской брак, Механическое повреждение, Дефект не обнаружен
CREATE TABLE DefectType
(
    id_defect   SERIAL,
    defect_name VARCHAR(100) NOT NULL,
    CONSTRAINT pk_defect_type PRIMARY KEY (id_defect),
    CONSTRAINT uq_defect_type_name UNIQUE (defect_name)
);

-- Типы решений: Ремонт, Замена, Возврат средств и другие
CREATE TABLE DecisionType
(
    id_decision   SERIAL,
    decision_name VARCHAR(100) NOT NULL,
    CONSTRAINT pk_decision_type PRIMARY KEY (id_decision),
    CONSTRAINT uq_decision_type_name UNIQUE (decision_name)
);

-- 2. ОСНОВНЫЕ СУЩНОСТИ

-- Клиенты
CREATE TABLE Client
(
    id_client SERIAL,
    fio       VARCHAR(100) NOT NULL,
    phone     VARCHAR(50)  NOT NULL,
    email     VARCHAR(254) UNIQUE,
    address   VARCHAR(300),
    CONSTRAINT pk_client PRIMARY KEY (id_client),
    CONSTRAINT uq_client_phone UNIQUE (phone),
    CONSTRAINT chk_email CHECK (email ~* '^[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}$')
);

-- Сервисные центры
CREATE TABLE ServiceCenter
(
    id_sc   SERIAL,
    name    VARCHAR(200) NOT NULL,
    city    VARCHAR(100) NOT NULL,
    address VARCHAR(300) NOT NULL,
    phone   VARCHAR(50)  NOT NULL,
    CONSTRAINT pk_service_center PRIMARY KEY (id_sc)
);

-- Сотрудники
CREATE TABLE Employee
(
    id_emp     SERIAL,
    id_sc      INTEGER      NOT NULL,
    fio        VARCHAR(100) NOT NULL,
    department VARCHAR(100) NOT NULL,
    position   VARCHAR(100) NOT NULL,
    phone      VARCHAR(50),
    CONSTRAINT pk_emp PRIMARY KEY (id_emp),
    CONSTRAINT fk_emp_sc FOREIGN KEY (id_sc)
        REFERENCES ServiceCenter (id_sc)
        ON UPDATE RESTRICT ON DELETE RESTRICT
);

-- Товары
CREATE TABLE Product
(
    id_product    SERIAL,
    serial_number VARCHAR(100) NOT NULL,
    name          VARCHAR(255) NOT NULL,
    category      VARCHAR(100) NOT NULL,
    CONSTRAINT pk_product PRIMARY KEY (id_product),
    CONSTRAINT uq_product_serial_number UNIQUE (serial_number)
);

-- Заявки
CREATE TABLE Request
(
    id_req       SERIAL,
    id_client    INTEGER NOT NULL,
    id_sc        INTEGER NOT NULL,
    id_emp       INTEGER, -- Может быть NULL, пока заявка не назначена.
    id_type      INTEGER NOT NULL,
    id_status    INTEGER NOT NULL,
    created_at   TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    completed_at TIMESTAMP,
    CONSTRAINT pk_req PRIMARY KEY (id_req),
    CONSTRAINT fk_req_client FOREIGN KEY (id_client)
        REFERENCES Client (id_client) ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT fk_req_sc FOREIGN KEY (id_sc)
        REFERENCES ServiceCenter (id_sc) ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT fk_req_emp FOREIGN KEY (id_emp)
        REFERENCES Employee (id_emp) ON UPDATE RESTRICT ON DELETE SET NULL,
    CONSTRAINT fk_req_type FOREIGN KEY (id_type)
        REFERENCES RequestType (id_type) ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT fk_req_status FOREIGN KEY (id_status)
        REFERENCES RequestStatus (id_status) ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT chk_dates CHECK (completed_at IS NULL OR completed_at >= created_at)
);

-- Элементы заявки (Товары в заявке)
CREATE TABLE RequestItem
(
    id_item    SERIAL,
    id_req     INTEGER NOT NULL,
    id_product INTEGER NOT NULL,
    quantity   INTEGER DEFAULT 1,
    reason     TEXT    NOT NULL,
    CONSTRAINT pk_item PRIMARY KEY (id_item),
    CONSTRAINT fk_item_req FOREIGN KEY (id_req)
        REFERENCES Request (id_req) ON UPDATE RESTRICT ON DELETE CASCADE,
    CONSTRAINT fk_item_product FOREIGN KEY (id_product)
        REFERENCES Product (id_product) ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT chk_quantity CHECK (quantity > 0)
);

-- Акты обслуживания
CREATE TABLE ServiceReport
(
    id_report   SERIAL,
    id_req      INTEGER NOT NULL,
    id_emp      INTEGER NOT NULL,
    report_date DATE DEFAULT CURRENT_DATE,
    CONSTRAINT pk_report PRIMARY KEY (id_report),
    CONSTRAINT fk_report_req FOREIGN KEY (id_req)
        REFERENCES Request (id_req) ON UPDATE RESTRICT ON DELETE CASCADE,
    CONSTRAINT fk_report_emp FOREIGN KEY (id_emp)
        REFERENCES Employee (id_emp) ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT uq_report_req UNIQUE (id_req) -- Один акт на одну заявку.
);

-- Результаты обслуживания (Строки акта по каждому товару)
CREATE TABLE ServiceReportItem
(
    id_res           SERIAL,
    id_report        INTEGER NOT NULL,
    id_item          INTEGER NOT NULL,
    id_defect        INTEGER NOT NULL,
    id_decision      INTEGER NOT NULL,
    decision_comment TEXT,
    cost             NUMERIC(15, 2) DEFAULT 0.00,
    CONSTRAINT pk_res PRIMARY KEY (id_res),
    CONSTRAINT fk_res_report FOREIGN KEY (id_report)
        REFERENCES ServiceReport (id_report) ON UPDATE RESTRICT ON DELETE CASCADE,
    CONSTRAINT fk_res_item FOREIGN KEY (id_item)
        REFERENCES RequestItem (id_item) ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT fk_res_defect FOREIGN KEY (id_defect)
        REFERENCES DefectType (id_defect) ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT fk_res_decision FOREIGN KEY (id_decision)
        REFERENCES DecisionType (id_decision) ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT uq_res_item UNIQUE (id_item), -- Один товар из заявки получает один результат.
    CONSTRAINT chk_cost CHECK (cost >= 0)
);

-- 3. НАПОЛНЕНИЕ СПРАВОЧНИКОВ

INSERT INTO RequestType (type_name)
VALUES ('Возврат'),
       ('Гарантийный случай');
INSERT INTO RequestStatus (status_name)
VALUES ('Новая'),
       ('На рассмотрении'),
       ('В работе'),
       ('Выполнена'),
       ('Отклонена'),
       ('Отменена');
INSERT INTO DefectType (defect_name)
VALUES ('Заводской брак'),
       ('Механическое повреждение'),
       ('Дефект не обнаружен'),
       ('Программный сбой');
INSERT INTO DecisionType (decision_name)
VALUES ('Гарантийный ремонт'),
       ('Замена товара'),
       ('Возврат денежных средств'),
       ('Отказ в обслуживании');
