# 📝 SQL Exercises

![PostgreSQL](https://img.shields.io/badge/PostgreSQL-12%2B-336791?logo=postgresql&logoColor=white)
![SQL](https://img.shields.io/badge/Language-SQL-orange)
![Exercises](https://img.shields.io/badge/Exercises-45-brightgreen)

A set of **45 SQL exercises** in PostgreSQL — from simple `SELECT` queries
to views, transactions and triggers. All exercises are in one script
that builds a small company database: clients, products, orders,
employees, departments and projects.

> Table and column names are in Polish (for example `klienci` = clients,
> `pracownicy` = employees), because the exercises were made during my studies in Poland.

---

## 📑 Contents

- [What is covered](#-what-is-covered)
- [Exercises by topic](#-exercises-by-topic)
- [Example: trigger](#-example-trigger)
- [How to run](#-how-to-run)

---

## 🎯 What is covered

| Topic | SQL |
|---|---|
| 🧱 Creating and changing tables | `CREATE TABLE`, `ALTER TABLE`, `DEFAULT`, `CHECK` |
| ✏️ Working with data | `INSERT`, `UPDATE`, `DELETE` |
| 🔍 Filtering | `WHERE`, `AND`, `BETWEEN`, `DISTINCT` |
| 🔗 Joining tables | `JOIN`, `LEFT JOIN`, junction tables |
| 📊 Aggregation | `AVG`, `SUM`, `COUNT`, `GROUP BY`, `ORDER BY` |
| 🪟 Views | `CREATE VIEW` |
| 🧩 Subqueries | `WHERE id = (SELECT ...)` |
| 📅 Dates | `CURRENT_DATE`, `INTERVAL` |
| ⚡ Indexes | `CREATE INDEX` |
| 🔒 Transactions | `BEGIN` / `COMMIT` |
| ⚙️ Triggers | PL/pgSQL function + `CREATE TRIGGER` |

---

## 📚 Exercises by topic

| # | Exercise |
|---|---|
| 1–3 | Create the `klienci` (clients) table, add rows, read all data |
| 4–6 | Add a column, update a row, delete a row |
| 7–9 | Create the `produkty` (products) table and find products more expensive than 1000 |
| 10–12 | Create the `zamowienia` (orders) table and find orders after a given date |
| 13–14 | Create a view that joins clients, orders and products |
| 15 | Average price of ordered products (`AVG` + `JOIN`) |
| 16–20 | Create the `pracownicy` (employees) table, filter by salary, update and delete |
| 21–23 | Create the `dzialy` (departments) table and filter by location |
| 24–26 | Junction table employees ↔ departments and a join across three tables |
| 27–29 | Create the `projekty` (projects) table and filter by status and budget |
| 30 | Index on the project end date |
| 31–32 | Change a project status and delete projects with a small budget |
| 33–35 | Junction table projects ↔ employees, a view and a filtered join |
| 36 | Transaction: add an employee and assign them to a department |
| 37 | Status history table with indexes and an automatic timestamp |
| 38 | Trigger that saves every project status change to the history table |
| 39 | Subquery: status history of one project |
| 40 | Number of projects per status (`GROUP BY`) |
| 41 | Total project budget per employee (`SUM`) |
| 42 | Projects that end in the next 30 days (`INTERVAL`) |
| 43 | View of employees who work on at least one project |
| 44 | Employees without any project (`LEFT JOIN` + `IS NULL`) |
| 45 | New column with a default value and a `CHECK` constraint |

---

## 🔧 Example: trigger

Exercise 38 — every time a project status changes, the old and new status
are saved to the `historia_statusow` (status history) table:

```sql
CREATE OR REPLACE FUNCTION zapisz_zmiane_statusu()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.status <> OLD.status THEN
        INSERT INTO historia_statusow (id_projektu, stary_status, nowy_status)
        VALUES (OLD.id, OLD.status, NEW.status);
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_zmiana_statusu
BEFORE UPDATE ON projekty
FOR EACH ROW
EXECUTE FUNCTION zapisz_zmiane_statusu();
```

---

## 🚀 How to run

1. Install **PostgreSQL 12 or newer** (pgAdmin is included in the installer).
2. Open `sql-exercises.sql` in pgAdmin's Query Tool (or run it with `psql`).
3. Run the whole script. It removes old objects first, so it can be run many times.

```bash
psql -U postgres -d postgres -f sql-exercises.sql
```

---

## 👤 Author

**Bohdan Fomin** — [GitHub](https://github.com/BogdanFomin-2612)
