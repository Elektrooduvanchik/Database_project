import random
from datetime import datetime, timedelta
from decimal import Decimal
import psycopg

DB_CONFIG = {
    "dbname": "return_and_warranty_service",
    "user": "postgres",
    "password": "",
    "host": "localhost",
    "port": 5432,
}


def database_insertions():
    with psycopg.connect(**DB_CONFIG) as conn:
        with conn.cursor() as cur:
            print("Очистка")
            cur.execute("""
                        TRUNCATE TABLE
                            ServiceReportItem,
                            ServiceReport,
                            RequestItem,
                            Request,
                            Employee,
                            ServiceCenter,
                            Product,
                            Client
                            RESTART IDENTITY CASCADE;
                        """)

            print("Справочники")

            req_type_names = [
                "Возврат",
                "Гарантийный случай",
                "Обмен товара",
                "Платный ремонт",
                "Диагностика",
            ]
            for name in req_type_names:
                cur.execute(
                    "INSERT INTO RequestType (type_name) VALUES (%s) ON CONFLICT (type_name) DO NOTHING;",
                    (name,),
                )
            cur.execute("SELECT type_name, id_type FROM RequestType;")
            req_types = dict(cur.fetchall())

            req_status_names = [
                "Новая",
                "На рассмотрении",
                "В работе",
                "Выполнена",
                "Отклонена",
                "Отменена",
            ]
            for name in req_status_names:
                cur.execute(
                    "INSERT INTO RequestStatus (status_name) VALUES (%s) ON CONFLICT (status_name) DO NOTHING;",
                    (name,),
                )
            cur.execute("SELECT status_name, id_status FROM RequestStatus;")
            req_statuses = dict(cur.fetchall())

            defect_names = [
                "Заводской брак",
                "Механическое повреждение",
                "Дефект не обнаружен",
                "Программный сбой",
                "Следы попадания жидкости",
                "Естественный износ",
            ]
            for name in defect_names:
                cur.execute(
                    "INSERT INTO DefectType (defect_name) VALUES (%s) ON CONFLICT (defect_name) DO NOTHING;",
                    (name,),
                )
            cur.execute("SELECT defect_name, id_defect FROM DefectType;")
            defect_types = dict(cur.fetchall())

            decision_names = [
                "Гарантийный ремонт",
                "Замена товара",
                "Возврат денежных средств",
                "Отказ в обслуживании",
                "Платный ремонт",
                "Частичная компенсация",
            ]
            for name in decision_names:
                cur.execute(
                    "INSERT INTO DecisionType (decision_name) VALUES (%s) ON CONFLICT (decision_name) DO NOTHING;",
                    (name,),
                )
            cur.execute("SELECT decision_name, id_decision FROM DecisionType;")
            decision_types = dict(cur.fetchall())

            print("Создание сервисных центров")
            cities = [
                ("Екатеринбург", "ул. Ленина", "343"),
                ("Казань", "ул. Пушкина", "843"),
                ("Краснодар", "ул. Красная", "861"),
                ("Москва", "ул. Тверская", "495"),
                ("Нижний Новгород", "ул. Большая Покровская", "831"),
                ("Новосибирск", "Красный пр.", "383"),
                ("Ростов-на-Дону", "ул. Большая Садовая", "863"),
                ("Самара", "ул. Куйбышева", "846"),
                ("Санкт-Петербург", "Невский пр.", "812"),
                ("Уфа", "пр. Октября", "347"),
            ]
            branches = ["Центральный", "Северный", "Южный"]

            sc_ids = []
            for c_idx, (city, street, code) in enumerate(cities):
                for b_idx, branch in enumerate(branches):
                    sc_name = f"СЦ «{branch}» ({city})"
                    address = f"{street}, д. {10 + c_idx * 3 + b_idx * 5}"
                    phone = f"+7 ({code}) {200 + c_idx * 7 + b_idx:03d}-{10 + b_idx:02d}-{30 + c_idx:02d}"
                    cur.execute(
                        """
                        INSERT INTO ServiceCenter (name, city, address, phone)
                        VALUES (%s, %s, %s, %s)
                        RETURNING id_sc;
                        """,
                        (sc_name, city, address, phone),
                    )
                    sc_ids.append(cur.fetchone()[0])

            print("Создание сотрудников")
            emp_last_names = [
                "Снеговиков", "Трефов", "Троянов", "Агар-агаров", "Бетов",
                "Четырёв", "Ванадиев", "Юникод", "Нулёв", "Запятов",
            ]
            emp_first_names = [
                "Максим Владимирович",
                "Дмитрий Геннадьевич",
                "Юлия Александровна",
                "Анна Васильевна",
                "Александр Евгеньевич",
            ]
            emp_roles = [
                ("Отдел гарантии", "Инженер-диагност"),
                ("Отдел гарантии", "Мастер-ремонтник"),
                ("Отдел возвратов", "Сотрудник приёма товаров"),
                ("Отдел возвратов", "Старший управляющий"),
                ("Отдел экспертизы", "Эксперт"),
            ]

            sc_to_active_emps = {sc_id: [] for sc_id in sc_ids}
            idx = 0
            for ln in emp_last_names:
                for fn in emp_first_names:
                    sc_id = sc_ids[idx % 28]
                    dept, pos = emp_roles[idx % len(emp_roles)]
                    first_word = fn.split()[0]
                    fio = f"{ln}а {fn}" if first_word.endswith(("а", "я")) else f"{ln} {fn}"

                    phone = (
                        None
                        if idx % 5 == 0
                        else f"+7 (000) {100 + idx:03d}-{20 + (idx % 70):02d}-{10 + (idx % 80):02d}"
                    )
                    cur.execute(
                        """
                        INSERT INTO Employee (id_sc, fio, department, position, phone)
                        VALUES (%s, %s, %s, %s, %s)
                        RETURNING id_emp;
                        """,
                        (sc_id, fio, dept, pos, phone),
                    )
                    emp_id = cur.fetchone()[0]

                    if idx < 45:
                        sc_to_active_emps[sc_id].append(emp_id)
                    idx += 1

            print("Создание клиентов")
            cli_last_names = [
                ("Единичкин", "edinichkin"), ("Кулебякин", "kulebyakin"), ("Измерительнов", "izmeritelnov"),
                ("Сикюэлин", "sikyuelin"), ("Вычислительнов", "vychislitelnov"), ("Эчпочмаков", "echpochmakov"),
                ("Циклов", "tsiklov"), ("Лампочкин", "lampochkin"), ("Геометров", "geometrov"),
                ("Домовёнкин", "domovonkin"), ("Стеклов", "steklov"), ("Карандашев", "karandashev"),
            ]
            cli_first_names = [
                ("Александр Игоревич", "a"),
                ("Мария Денисовна", "m"),
                ("Екатерина Павловна", "e"),
                ("Анна Владимировна", "anna"),
                ("Егор Евгеньевич", "yegor"),
            ]
            cli_streets = [
                "ул. Заводская", "ул. Дачная", "ул. Лермонтова", "ул. Пушкина", "ул. Зелёная"
            ]

            client_ids = []
            idx = 0
            for ln, ln_lat in cli_last_names:
                for fn, fn_lat in cli_first_names:
                    first_word = fn.split()[0]
                    is_female = first_word.endswith(("а", "я"))
                    fio = f"{ln}а {fn}" if is_female else f"{ln} {fn}"
                    ln_email = f"{ln_lat}a" if is_female else ln_lat
                    phone = f"+7 (001) {300 + idx:03d}-{10 + (idx % 80):02d}-{15 + (idx % 75):02d}"

                    email = None if idx % 7 == 0 else f"{ln_email}.{fn_lat}{idx}@example.ru"
                    city_name = cities[idx % len(cities)][0]
                    address = (
                        None
                        if idx % 6 == 0
                        else f"г. {city_name}, {cli_streets[idx % len(cli_streets)]}, д. {idx + 1}, кв. {10 + idx}"
                    )
                    cur.execute(
                        """
                        INSERT INTO Client (fio, phone, email, address)
                        VALUES (%s, %s, %s, %s)
                        RETURNING id_client;
                        """,
                        (fio, phone, email, address),
                    )
                    client_ids.append(cur.fetchone()[0])
                    idx += 1

            print("Создание товаров")
            prod_catalog = [
                ("Смартфоны", "Samsung",
                 ["Смартфон Galaxy S26", "Смартфон Galaxy S26 Ultra", "Смартфон Galaxy A57", "Смартфон Galaxy Z Flip 8",
                  "Смартфон Galaxy S26 FE"]),
                ("Смартфоны", "Xiaomi",
                 ["Смартфон 17 Ultra", "Смартфон 18 Pro", "Смартфон Redmi Note 17 Pro", "Смартфон Poco X8 Pro",
                  "Смартфон Poco F9 Ultra"]),
                ("Ноутбуки", "ASUS",
                 ["Ноутбук Zenbook S 14", "Ноутбук ROG Zephyrus G14", "Ноутбук Vivobook S16", "Ноутбук ROG Strix G18",
                  "Ноутбук ProArt P16"]),
                ("Ноутбуки", "Lenovo",
                 ["Ноутбук ThinkPad X1 Carbon Gen 14", "Ноутбук IdeaPad Slim 5i Gen 11", "Ноутбук Legion Pro 7i Gen 10",
                  "Ноутбук Yoga 9i Aura Edition", "Ноутбук ThinkBook 14 Gen 9"]),
                ("Бытовая техника", "Bosch",
                 ["Пылесос Unlimited 10", "Пылесос Unlimited 9", "Кофемашина VeroCafe", "Блендер ErgoMixx",
                  "Чайник Styline"]),
                ("Бытовая техника", "Philips",
                 ["Кофемашина LatteGo 5500", "Кофемашина Cafe Aromis 8000", "Парогенератор PerfectCare",
                  "Триммер OneBlade Pro", "Аэрогриль Airfryer Dual Basket"]),
                ("Аудиотехника", "Sony",
                 ["Наушники WH-1000XM6", "Наушники WF-1000XM6", "Наушники WH-1000XM4C", "Колонка SRS-XG300",
                  "Саундбар HT-S400"]),
                ("Аудиотехника", "JBL",
                 ["Колонка Charge 6", "Колонка Flip 7", "Колонка Xtreme 4", "Колонка Go 4", "Наушники Tune 770NC"]),
                ("Мониторы и ТВ", "LG",
                 ["Монитор UltraGear 34GX900A", "Монитор UltraGear 45GX900A", "Монитор UltraGear 27GX704A",
                  "Телевизор OLED C6 55", "Телевизор OLED B6E 55"]),
                ("Периферия", "Logitech",
                 ["Мышь MX Master 4", "Клавиатура MX Keys S", "Клавиатура G915 X Lightspeed", "Веб-камера MX Brio 4K",
                  "Мышь MX Anywhere 3S"]),
            ]
            variants = ["Black", "Silver"]

            product_ids = []
            p_idx = 1
            for cat, brand, models in prod_catalog:
                for mod in models:
                    type_word, model_rest = mod.split(" ", 1)
                    for var in variants:
                        sn = f"SN-{brand[:3].upper()}-{2025 + (p_idx % 2)}-{p_idx:05d}"
                        full_name = f"{type_word} {brand} {model_rest} {var}"
                        cur.execute(
                            """
                            INSERT INTO Product (serial_number, name, category)
                            VALUES (%s, %s, %s)
                            RETURNING id_product;
                            """,
                            (sn, full_name, cat),
                        )
                        product_ids.append(cur.fetchone()[0])
                        p_idx += 1

            print("Создание заявок, позиций, актов, результатов")

            active_clients = client_ids[:54]
            active_scs = sc_ids[:27]
            active_products = product_ids[:90]

            reasons_by_type = {
                "Возврат": [
                    "Товар не подошел по габаритам и внешнему виду",
                    "Не соответствует заявленным характеристикам",
                    "Ошибочно оформленный заказ",
                    "Не устраивает качество сборки и материалов",
                ],
                "Гарантийный случай": [
                    "Устройство перестало включаться без видимых причин",
                    "Появились посторонние шумы и перегрев при работе",
                    "Периодически пропадает изображение на экране",
                    "Быстро разряжается аккумулятор, не держит заряд",
                ],
                "Обмен товара": [
                    "Необходим обмен на модель с большим объемом памяти",
                    "Обнаружен битый пиксель при первом включении",
                    "Не подошел цвет корпуса, заводская упаковка не вскрывалась",
                ],
                "Платный ремонт": [
                    "Разбит экран после падения",
                    "Попадание жидкости на клавиатуру",
                    "Расшатался разъем питания, необходима замена",
                ],
                "Диагностика": [
                    "Устройство зависает под нагрузкой",
                    "Некорректная работа датчиков",
                    "Профилактическая диагностика перед окончанием гарантии",
                ],
            }

            status_pool = (
                    ["Выполнена"] * 90
                    + ["Отклонена"] * 25
                    + ["В работе"] * 20
                    + ["На рассмотрении"] * 10
                    + ["Новая"] * 8
                    + ["Отменена"] * 7
            )
            random.shuffle(status_pool)

            base_date = datetime(2025, 6, 1, 9, 0, 0)

            for r_idx in range(160):
                c_id = active_clients[(r_idx * 7) % len(active_clients)]
                sc_id = active_scs[(r_idx * 3 + r_idx // 27) % len(active_scs)]
                st_name = status_pool[r_idx]
                tp_name = req_type_names[r_idx % len(req_type_names)]

                created_at = base_date + timedelta(
                    days=r_idx * 3 + random.randint(0, 2),
                    hours=random.randint(0, 9),
                    minutes=random.randint(0, 59),
                )

                emps_in_sc = sc_to_active_emps[sc_id]
                if st_name == "Новая":
                    emp_id = None
                    completed_at = None
                elif st_name == "На рассмотрении":
                    emp_id = random.choice(emps_in_sc) if r_idx % 2 == 0 else None
                    completed_at = None
                elif st_name == "В работе":
                    emp_id = random.choice(emps_in_sc)
                    completed_at = None
                elif st_name == "Отменена":
                    emp_id = random.choice(emps_in_sc) if r_idx % 2 == 0 else None
                    completed_at = created_at + timedelta(hours=random.randint(2, 48))
                else:
                    emp_id = random.choice(emps_in_sc)
                    completed_at = created_at + timedelta(
                        days=random.randint(1, 14),
                        hours=random.randint(1, 8),
                    )

                cur.execute(
                    """
                    INSERT INTO Request (id_client, id_sc, id_emp, id_type, id_status, created_at, completed_at)
                    VALUES (%s, %s, %s, %s, %s, %s, %s)
                    RETURNING id_req;
                    """,
                    (
                        c_id,
                        sc_id,
                        emp_id,
                        req_types[tp_name],
                        req_statuses[st_name],
                        created_at,
                        completed_at,
                    ),
                )
                req_id = cur.fetchone()[0]

                num_items = 1 if r_idx % 3 == 0 else (2 if r_idx % 2 == 0 else 3)
                chosen_prods = random.sample(active_products, num_items)

                item_ids = []
                for p_id in chosen_prods:
                    qty = random.choice([1, 1, 2, 3]) if p_id >= active_products[-10] else 1
                    reason = random.choice(reasons_by_type[tp_name])
                    cur.execute(
                        """
                        INSERT INTO RequestItem (id_req, id_product, quantity, reason)
                        VALUES (%s, %s, %s, %s)
                        RETURNING id_item;
                        """,
                        (req_id, p_id, qty, reason),
                    )
                    item_ids.append(cur.fetchone()[0])

                if st_name in ("Выполнена", "Отклонена"):
                    cur.execute(
                        """
                        INSERT INTO ServiceReport (id_req, id_emp, report_date)
                        VALUES (%s, %s, %s)
                        RETURNING id_report;
                        """,
                        (req_id, emp_id, completed_at.date()),
                    )
                    report_id = cur.fetchone()[0]

                    for it_id in item_ids:
                        if st_name == "Отклонена":
                            def_name = random.choice([
                                "Механическое повреждение",
                                "Следы попадания жидкости",
                                "Естественный износ",
                                "Дефект не обнаружен",
                            ])
                            dec_name = "Отказ в обслуживании"
                            cost = Decimal("0.00")
                            comment = (
                                None
                                if it_id % 4 == 0
                                else f"Отказано: зафиксировано ({def_name.lower()}), не подпадает под условия."
                            )
                        elif tp_name == "Платный ремонт":
                            def_name = random.choice([
                                "Механическое повреждение",
                                "Следы попадания жидкости",
                                "Программный сбой",
                            ])
                            dec_name = "Платный ремонт"
                            cost = Decimal(f"{random.uniform(1500, 14500):.2f}")
                            comment = (
                                None
                                if it_id % 3 == 0
                                else "Выполнен коммерческий ремонт и замена узлов."
                            )
                        elif tp_name in ("Возврат", "Обмен товара"):
                            def_name = random.choice(["Дефект не обнаружен", "Заводской брак"])
                            dec_name = "Возврат денежных средств" if tp_name == "Возврат" else "Замена товара"
                            cost = Decimal("0.00")
                            comment = (
                                None
                                if it_id % 3 == 0
                                else "Товарный вид и серийный номер подтверждены при осмотре."
                            )
                        else:
                            def_name = random.choice([
                                "Заводской брак",
                                "Программный сбой",
                                "Дефект не обнаружен",
                            ])
                            if def_name == "Дефект не обнаружен":
                                dec_name = random.choice(["Отказ в обслуживании", "Частичная компенсация"])
                                cost = (
                                    Decimal("0.00")
                                    if dec_name == "Отказ в обслуживании"
                                    else Decimal(f"{random.uniform(500, 2500):.2f}")
                                )
                            else:
                                dec_name = random.choice(["Гарантийный ремонт", "Замена товара"])
                                cost = (
                                    Decimal(f"{random.uniform(800, 7500):.2f}")
                                    if (dec_name == "Гарантийный ремонт" and it_id % 2 == 0)
                                    else Decimal("0.00")
                                )
                            comment = (
                                None
                                if it_id % 4 == 0
                                else "Диагностика выполнена."
                            )

                        cur.execute(
                            """
                            INSERT INTO ServiceReportItem
                                (id_report, id_item, id_defect, id_decision, decision_comment, cost)
                            VALUES (%s, %s, %s, %s, %s, %s);
                            """,
                            (
                                report_id,
                                it_id,
                                defect_types[def_name],
                                decision_types[dec_name],
                                comment,
                                cost,
                            ),
                        )

            conn.commit()

            tables = [
                "RequestType", "RequestStatus", "DefectType", "DecisionType",
                "ServiceCenter", "Employee", "Client", "Product",
                "Request", "RequestItem", "ServiceReport", "ServiceReportItem",
            ]
            total_rows = 0
            print("'Таблица' - 'Количество строк'")
            for tbl in tables:
                cur.execute(f"SELECT COUNT(*) FROM {tbl};")
                cnt = cur.fetchone()[0]
                total_rows += cnt
                print(f"{tbl} - {cnt}")
            print(f"Всего в БД {total_rows}")


if __name__ == "__main__":
    database_insertions()
