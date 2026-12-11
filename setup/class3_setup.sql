-- =====================================================================
--  SQL CLASS 3  |  Setup for pgAdmin 4 + PostgreSQL 17
--  Curriculum class 3: PostgreSQL Data Types.
--  Run this ONCE before you start, on the sql_class database.
--  It rebuilds the small students table (the same 8 rows as before)
--  and removes the tables that class 3 creates (courses, books), plus
--  anything left over from class 2. Safe to run again at any time:
--  it drops first, then makes.
-- =====================================================================
--  HOW: select the database sql_class -> Tools -> Query Tool -> open
--  this file (folder icon) or paste all of it -> press F5.
--  The Data Output tab should show students_loaded = 8.
-- =====================================================================

-- Tables created during class 3 and in its practice set.
DROP TABLE IF EXISTS courses;
DROP TABLE IF EXISTS books;

-- Tables that may be left over from class 2.
DROP TABLE IF EXISTS seniors;
DROP TABLE IF EXISTS notes;
DROP TABLE IF EXISTS teachers;

-- Rebuild the students table.
DROP TABLE IF EXISTS students;

CREATE TABLE students (
    student_id   INT PRIMARY KEY,
    student_name VARCHAR(50) NOT NULL,
    city         VARCHAR(30) NOT NULL,
    age          INT NOT NULL
);

INSERT INTO students (student_id, student_name, city, age) VALUES
(1, 'Anu',   'Chennai',   19),
(2, 'Rahul', 'Mumbai',    21),
(3, 'Meena', 'Chennai',   20),
(4, 'John',  'Delhi',     22),
(5, 'Sara',  'Mumbai',    19),
(6, 'Arjun', 'Bangalore', 23),
(7, 'Priya', 'Delhi',     20),
(8, 'Ravi',  'Bangalore', 21);

-- Quick check: should say 8.
SELECT COUNT(*) AS students_loaded FROM students;
