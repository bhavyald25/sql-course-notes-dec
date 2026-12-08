-- =====================================================================
--  SQL CLASS 2  |  Setup for pgAdmin 4 + PostgreSQL 17
--  Curriculum class 2: Basic Queries & DDL Commands.
--  Run this ONCE at the start of class, on the sql_class database.
--  It rebuilds the small students table (same one from class 1) so the
--  first SELECT queries have something to read, and it clears out any
--  tables we build live today (courses) so the class starts clean.
--  Safe to run again any time: it drops first, then makes.
-- =====================================================================
--  HOW: click the database sql_class -> Tools -> Query Tool -> paste
--  this whole file -> press F5. The Messages tab should say
--  "Query returned successfully" and show students_loaded = 8.
-- =====================================================================

-- Remove today's build-it-live tables if they are left over from a
-- previous run, so CREATE TABLE works cleanly. (The order matters only
-- when tables are linked; these are not, so plain drops are fine.)
DROP TABLE IF EXISTS courses;
DROP TABLE IF EXISTS seniors;
DROP TABLE IF EXISTS notes;

-- Rebuild the students table from class 1.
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
