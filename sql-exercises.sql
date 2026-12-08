-- Drop existing objects so the script can be re-run
DROP VIEW IF EXISTS klient_zamowienia, projekty_pracownicy, aktywni_pracownicy CASCADE;
DROP TABLE IF EXISTS klienci, produkty, zamowienia, pracownicy, dzialy, pracownicy_dzialy,
    projekty, projekty_pracownicy_map, historia_statusow CASCADE;
DROP FUNCTION IF EXISTS zapisz_zmiane_statusu() CASCADE;
-- Zadanie 1
CREATE TABLE klienci (
    id INT,
    imie TEXT,
    nazwisko TEXT
);
-- Zadanie 2
INSERT INTO klienci (id, imie, nazwisko) VALUES
(1, 'Jan', 'Kowalski'),
(2, 'Anna', 'Nowak'),
(3, 'Marek', 'Wiśniewski');
-- Zadanie 3
SELECT * FROM klienci;
-- Zadanie 4
-- First add the column
ALTER TABLE klienci ADD COLUMN wiek INT;
-- Zadanie 5
-- Then update the age
UPDATE klienci SET wiek = 36 WHERE imie = 'Marek' AND nazwisko = 'Wiśniewski';
-- Zadanie 6
DELETE FROM klienci WHERE id = 1;
-- Zadanie 7
CREATE TABLE produkty (
    id INTEGER,
    nazwa TEXT,
    cena NUMERIC
);
-- Zadanie 8
INSERT INTO produkty (id, nazwa, cena) VALUES
(1, 'Laptop', 3500),
(2, 'Telefon', 1200),
(3, 'Monitor', 800);
-- Zadanie 9
SELECT * FROM produkty WHERE cena > 1000;
-- Zadanie 10
CREATE TABLE zamowienia (
    id INTEGER,
    klient_id INTEGER,
    data_zamowienia DATE,
    produkt_id INTEGER
);
-- Zadanie 11
INSERT INTO zamowienia (id, klient_id, data_zamowienia, produkt_id) VALUES
(1, 2, '2025-03-15', 1),
(2, 3, '2025-03-20', 2),
(3, 2, '2025-03-25', 3);
-- Zadanie 12
SELECT * FROM zamowienia WHERE data_zamowienia > '2025-03-19';
-- Zadanie 13
CREATE VIEW klient_zamowienia AS
SELECT k.imie, k.nazwisko, p.nazwa AS produkt
FROM klienci k
JOIN zamowienia z ON k.id = z.klient_id
JOIN produkty p ON z.produkt_id = p.id;
-- Zadanie 14
SELECT * FROM klient_zamowienia;
-- Zadanie 15
SELECT AVG(p.cena) AS srednia_cena
FROM produkty p
JOIN zamowienia z ON p.id = z.produkt_id;
-- Zadanie 16
CREATE TABLE pracownicy (
    id INTEGER,
    imie TEXT,
    nazwisko TEXT,
    stanowisko TEXT,
    pensja NUMERIC
);
-- Zadanie 17
INSERT INTO pracownicy (id, imie, nazwisko, stanowisko, pensja) VALUES
(1, 'Adam', 'Kowalczyk', 'Programista', 7500),
(2, 'Marta', 'Zielińska', 'Analityk', 6500),
(3, 'Piotr', 'Wójcik', 'Tester', 4500);
-- Zadanie 18
SELECT * FROM pracownicy WHERE pensja > 5000;
-- Zadanie 19
UPDATE pracownicy SET pensja = 8500 WHERE imie = 'Marta' AND nazwisko = 'Zielińska';
-- Zadanie 20
DELETE FROM pracownicy WHERE id = 3;
-- Zadanie 21
CREATE TABLE dzialy (
    id INTEGER,
    nazwa TEXT,
    lokalizacja TEXT
);
-- Zadanie 22
INSERT INTO dzialy (id, nazwa, lokalizacja) VALUES
(1, 'IT', 'Warszawa'),
(2, 'HR', 'Kraków');
-- Zadanie 23
SELECT * FROM dzialy WHERE lokalizacja = 'Warszawa';
-- Zadanie 24
CREATE TABLE pracownicy_dzialy (
    id_pracownika INTEGER,
    id_dzialu INTEGER
);
-- Zadanie 25
INSERT INTO pracownicy_dzialy (id_pracownika, id_dzialu) VALUES
(1, 1),
(2, 1);
-- Zadanie 26
SELECT p.imie, p.nazwisko, d.nazwa AS dzial
FROM pracownicy p
JOIN pracownicy_dzialy pd ON p.id = pd.id_pracownika
JOIN dzialy d ON pd.id_dzialu = d.id;
-- Zadanie 27
CREATE TABLE projekty (
    id INTEGER,
    nazwa TEXT,
    budzet NUMERIC,
    data_rozpoczecia DATE,
    data_zakonczenia DATE,
    status TEXT
);
-- Zadanie 28
INSERT INTO projekty (id, nazwa, budzet, data_rozpoczecia, data_zakonczenia, status) VALUES
(1, 'Projekt A', 70000, '2025-01-10', '2025-06-15', 'W trakcie'),
(2, 'Projekt B', 50000, '2025-02-20', '2025-05-30', 'W trakcie'),
(3, 'Projekt C', 90000, '2025-03-01', '2025-08-20', 'Zakończony');
-- Zadanie 29
SELECT * FROM projekty WHERE status = 'W trakcie' AND budzet > 60000;
-- Zadanie 30
CREATE INDEX idx_data_zakonczenia ON projekty(data_zakonczenia);
-- Zadanie 31
UPDATE projekty SET status = 'Wstrzymany' WHERE nazwa = 'Projekt C';
-- Zadanie 32
DELETE FROM projekty WHERE budzet < 60000;
-- Zadanie 33
CREATE TABLE projekty_pracownicy_map (
    id_projektu INTEGER,
    id_pracownika INTEGER
);
-- Zadanie 34
CREATE VIEW projekty_pracownicy AS
SELECT p.nazwisko, pr.nazwa AS projekt
FROM pracownicy p
JOIN projekty_pracownicy_map ppm ON p.id = ppm.id_pracownika
JOIN projekty pr ON ppm.id_projektu = pr.id;
-- Zadanie 35
SELECT DISTINCT p.imie, p.nazwisko
FROM pracownicy p
JOIN projekty_pracownicy_map ppm ON p.id = ppm.id_pracownika
JOIN projekty pr ON ppm.id_projektu = pr.id
WHERE pr.status = 'Wstrzymany';
-- Zadanie 36
BEGIN;
INSERT INTO pracownicy (id, imie, nazwisko, stanowisko, pensja) VALUES (4, 'Katarzyna', 'Nowak', 'Designer', 6000);
INSERT INTO pracownicy_dzialy (id_pracownika, id_dzialu) VALUES (4, 2);
UPDATE pracownicy SET pensja = 6500 WHERE id = 4;
COMMIT;
-- Zadanie 37
CREATE TABLE historia_statusow (
    id SERIAL PRIMARY KEY,
    id_projektu INTEGER NOT NULL,
    stary_status TEXT NOT NULL,
    nowy_status TEXT NOT NULL,
    zmieniono_dnia TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_id_projektu ON historia_statusow(id_projektu);
CREATE INDEX idx_zmieniono_dnia ON historia_statusow(zmieniono_dnia);
-- Zadanie 38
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
-- Zadanie 39
SELECT * FROM historia_statusow
WHERE id_projektu = (SELECT id FROM projekty WHERE nazwa = 'Projekt C')
ORDER BY zmieniono_dnia;
-- Zadanie 40
SELECT status, COUNT(*) AS liczba_projektow
FROM projekty
GROUP BY status
ORDER BY liczba_projektow DESC;
-- Zadanie 41
SELECT p.id, p.imie, p.nazwisko, SUM(pr.budzet) AS suma_budzetu
FROM pracownicy p
JOIN projekty_pracownicy_map ppm ON p.id = ppm.id_pracownika
JOIN projekty pr ON ppm.id_projektu = pr.id
GROUP BY p.id, p.imie, p.nazwisko;
-- Zadanie 42
SELECT * FROM projekty
WHERE data_zakonczenia BETWEEN CURRENT_DATE AND (CURRENT_DATE + INTERVAL '30 days');
-- Zadanie 43
CREATE VIEW aktywni_pracownicy AS
SELECT DISTINCT p.*
FROM pracownicy p
JOIN projekty_pracownicy_map ppm ON p.id = ppm.id_pracownika;
-- Zadanie 44
SELECT p.*
FROM pracownicy p
LEFT JOIN projekty_pracownicy_map ppm ON p.id = ppm.id_pracownika
WHERE ppm.id_pracownika IS NULL;
-- Zadanie 45
ALTER TABLE projekty ADD COLUMN priorytet TEXT DEFAULT 'Normalny'
CONSTRAINT check_priorytet CHECK (priorytet IN ('Niski', 'Normalny', 'Wysoki'));


