/*========================================================
    ЛАБОРАТОРНА РОБОТА №5
    Тема: Адміністрування БД
    Варіант 3 — "Конференції"
    СУБД: Microsoft SQL Server (SSMS)
========================================================*/


/*========================================================
    1. СТВОРЕННЯ БАЗИ ДАНИХ
========================================================*/

CREATE DATABASE ConferencesDB;
GO

USE ConferencesDB;
GO


/*========================================================
    2. СТВОРЕННЯ ТАБЛИЦЬ
========================================================*/

CREATE TABLE Conferences (
    conference_id INT PRIMARY KEY,
    title NVARCHAR(200) NOT NULL,
    start_date DATE,
    end_date DATE,
    building NVARCHAR(100)
);
GO

CREATE TABLE Rooms (
    room_id INT PRIMARY KEY,
    room_name NVARCHAR(100),
    capacity INT
);
GO

CREATE TABLE Speakers (
    speaker_id INT PRIMARY KEY,
    full_name NVARCHAR(150) NOT NULL,
    degree_name NVARCHAR(100),
    workplace NVARCHAR(200),
    position_name NVARCHAR(100),
    biography NVARCHAR(MAX)
);
GO

CREATE TABLE Sections (
    section_id INT PRIMARY KEY,
    conference_id INT,
    section_name NVARCHAR(150),
    section_number INT,
    chairman NVARCHAR(150),
    room_id INT,

    CONSTRAINT FK_Sections_Conference
        FOREIGN KEY (conference_id)
        REFERENCES Conferences(conference_id),

    CONSTRAINT FK_Sections_Room
        FOREIGN KEY (room_id)
        REFERENCES Rooms(room_id)
);
GO

CREATE TABLE Presentations (
    presentation_id INT PRIMARY KEY,
    section_id INT,
    speaker_id INT,
    topic NVARCHAR(300),
    presentation_date DATE,
    start_time TIME,
    duration_minutes INT,

    CONSTRAINT FK_Presentations_Section
        FOREIGN KEY (section_id)
        REFERENCES Sections(section_id),

    CONSTRAINT FK_Presentations_Speaker
        FOREIGN KEY (speaker_id)
        REFERENCES Speakers(speaker_id)
);
GO

CREATE TABLE Equipment (
    equipment_id INT PRIMARY KEY,
    equipment_name NVARCHAR(150),
    room_id INT,
    usage_date DATE,
    usage_time TIME,

    CONSTRAINT FK_Equipment_Room
        FOREIGN KEY (room_id)
        REFERENCES Rooms(room_id)
);
GO


/*========================================================
    3. ДОДАВАННЯ ТЕСТОВИХ ДАНИХ
========================================================*/

INSERT INTO Conferences
VALUES (
    1,
    N'Нові інформаційні технології та інтелектуальна власність',
    '2026-06-10',
    '2026-06-12',
    N'Головний корпус'
);
GO

INSERT INTO Rooms
VALUES (1, N'Аудиторія 101', 100);
GO

INSERT INTO Rooms
VALUES (2, N'Аудиторія 205', 60);
GO

INSERT INTO Speakers
VALUES (
    1,
    N'Іваненко Петро',
    N'Доктор наук',
    N'Львівська політехніка',
    N'Професор',
    N'Фахівець у сфері інформаційних технологій'
);
GO

INSERT INTO Speakers
VALUES (
    2,
    N'Сидоренко Олена',
    N'Кандидат наук',
    N'КНУ ім. Т. Шевченка',
    N'Доцент',
    N'Спеціаліст з інтелектуальної власності'
);
GO

INSERT INTO Sections
VALUES (
    1,
    1,
    N'Інформаційні технології',
    1,
    N'Іваненко Петро',
    1
);
GO

INSERT INTO Sections
VALUES (
    2,
    1,
    N'Інтелектуальна власність',
    2,
    N'Сидоренко Олена',
    2
);
GO

INSERT INTO Presentations
VALUES (
    1,
    1,
    1,
    N'Сучасні інформаційні системи',
    '2026-06-10',
    '10:00:00',
    40
);
GO

INSERT INTO Presentations
VALUES (
    2,
    2,
    2,
    N'Захист авторських прав',
    '2026-06-11',
    '12:00:00',
    30
);
GO

INSERT INTO Equipment
VALUES (
    1,
    N'Проектор',
    1,
    '2026-06-10',
    '09:30:00'
);
GO

INSERT INTO Equipment
VALUES (
    2,
    N'Мікрофон',
    2,
    '2026-06-11',
    '11:30:00'
);
GO


/*========================================================
    4. СТВОРЕННЯ LOGIN-КОРИСТУВАЧІВ
========================================================*/


/* --- Логіни SQL Server --- */

CREATE LOGIN admin_conf_login
WITH PASSWORD = 'Admin123!';
GO

CREATE LOGIN organizer_login
WITH PASSWORD = 'Org123!';
GO

CREATE LOGIN secretary_login
WITH PASSWORD = 'Sec123!';
GO

CREATE LOGIN technician_login
WITH PASSWORD = 'Tech123!';
GO


/*========================================================
    5. СТВОРЕННЯ КОРИСТУВАЧІВ БД
========================================================*/

CREATE USER admin_conf
FOR LOGIN admin_conf_login;
GO

CREATE USER organizer
FOR LOGIN organizer_login;
GO

CREATE USER secretary
FOR LOGIN secretary_login;
GO

CREATE USER technician
FOR LOGIN technician_login;
GO


/*========================================================
    6. НАДАННЯ ПРЯМИХ ПРИВІЛЕЇВ
========================================================*/


/* --- Адміністратор --- */

ALTER ROLE db_owner
ADD MEMBER admin_conf;
GO


/* --- Організатор --- */

GRANT SELECT, INSERT, UPDATE
ON Conferences TO organizer;
GO

GRANT SELECT, INSERT, UPDATE
ON Sections TO organizer;
GO

GRANT SELECT, INSERT, UPDATE
ON Rooms TO organizer;
GO

GRANT SELECT, INSERT, UPDATE
ON Equipment TO organizer;
GO


/* --- Секретар --- */

GRANT SELECT, INSERT, UPDATE
ON Speakers TO secretary;
GO

GRANT SELECT, INSERT, UPDATE
ON Presentations TO secretary;
GO

GRANT SELECT
ON Conferences TO secretary;
GO

GRANT SELECT
ON Sections TO secretary;
GO


/* --- Технічний працівник --- */

GRANT SELECT
ON Equipment TO technician;
GO

GRANT SELECT
ON Rooms TO technician;
GO

GRANT SELECT
ON Sections TO technician;
GO


/*========================================================
    7. СТВОРЕННЯ РОЛЕЙ
========================================================*/

CREATE ROLE conference_manager;
GO

CREATE ROLE speaker_manager;
GO

CREATE ROLE equipment_manager;
GO


/*========================================================
    8. НАДАННЯ ПРИВІЛЕЇВ РОЛЯМ
========================================================*/


/* --- conference_manager --- */

GRANT SELECT, INSERT, UPDATE
ON Conferences TO conference_manager;
GO

GRANT SELECT, INSERT, UPDATE
ON Sections TO conference_manager;
GO

GRANT SELECT, INSERT, UPDATE
ON Rooms TO conference_manager;
GO


/* --- speaker_manager --- */

GRANT SELECT, INSERT, UPDATE
ON Speakers TO speaker_manager;
GO

GRANT SELECT, INSERT, UPDATE
ON Presentations TO speaker_manager;
GO


/* --- equipment_manager --- */

GRANT SELECT
ON Equipment TO equipment_manager;
GO

GRANT SELECT
ON Rooms TO equipment_manager;
GO


/*========================================================
    9. ПРИЗНАЧЕННЯ РОЛЕЙ КОРИСТУВАЧАМ
========================================================*/

ALTER ROLE conference_manager
ADD MEMBER organizer;
GO

ALTER ROLE speaker_manager
ADD MEMBER secretary;
GO

ALTER ROLE equipment_manager
ADD MEMBER technician;
GO


/*========================================================
    10. ПЕРЕВІРКА РОБОТИ ПРИВІЛЕЇВ
========================================================*/

SELECT * FROM Presentations;
GO


/*========================================================
    11. ВІДКЛИКАННЯ ПРИВІЛЕЮ У КОРИСТУВАЧА
========================================================*/


/*
    Відкликаємо прямий привілей.
    Але доступ залишиться через роль.
*/

REVOKE SELECT
ON Presentations FROM secretary;
GO


/*========================================================
    12. ВІДКЛИКАННЯ РОЛІ
========================================================*/

ALTER ROLE speaker_manager
DROP MEMBER secretary;
GO


/*
    Тепер користувач втратить доступ,
    який був лише через роль.
*/


/*========================================================
    13. НАДАННЯ ОСОБИСТОГО ПРИВІЛЕЮ
========================================================*/

GRANT SELECT
ON Conferences TO secretary;
GO


/*========================================================
    14. ВИДАЛЕННЯ РОЛІ
========================================================*/

DROP ROLE equipment_manager;
GO


/*========================================================
    15. ВИДАЛЕННЯ КОРИСТУВАЧА
========================================================*/

DROP USER technician;
GO

DROP LOGIN technician_login;
GO


/*========================================================
    16. ЗВІТИ
========================================================*/


/*--------------------------------------------------------
    Розклад конференції
--------------------------------------------------------*/

SELECT
    c.title AS conference_name,
    s.section_name,
    r.room_name,
    p.topic,
    sp.full_name,
    p.presentation_date,
    p.start_time,
    p.duration_minutes
FROM Conferences c
JOIN Sections s
    ON c.conference_id = s.conference_id
JOIN Rooms r
    ON s.room_id = r.room_id
JOIN Presentations p
    ON s.section_id = p.section_id
JOIN Speakers sp
    ON p.speaker_id = sp.speaker_id;
GO


/*--------------------------------------------------------
    Список учасників конференції
--------------------------------------------------------*/

SELECT
    full_name,
    workplace,
    position_name
FROM Speakers;
GO


/*--------------------------------------------------------
    Список потрібного обладнання
--------------------------------------------------------*/

SELECT
    e.equipment_name,
    r.room_name,
    e.usage_date,
    e.usage_time
FROM Equipment e
JOIN Rooms r
    ON e.room_id = r.room_id;
GO