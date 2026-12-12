-- =====================================================================
--  SQL CLASS 4  |  Setup for pgAdmin 4 + PostgreSQL 17
--  Curriculum class 4: Constraints & Keys.
--  Run this ONCE before you start, on the sql_class database.
--  It gives you two tables:
--    students   the same 8 rows as before
--    courses    the 4 courses from class 3, exactly as you created
--               them then: every column has a type, and the table
--               has no other rules yet
--  It also removes the tables that class 4 creates (enrollments,
--  payments) and anything left over from earlier classes.
--  Safe to run again at any time: it drops first, then makes.
-- =====================================================================
--  HOW: select the database sql_class -> Tools -> Query Tool -> open
--  this file (folder icon) or paste all of it -> press F5.
--  The Data Output tab should show students_loaded = 8 and
--  courses_loaded = 4.
-- =====================================================================

-- Tables created during class 4 and in its practice set. They point
-- at students and courses, so they are removed first.
DROP TABLE IF EXISTS enrollments;
DROP TABLE IF EXISTS payments;

-- Tables that may be left over from earlier classes.
DROP TABLE IF EXISTS books;
DROP TABLE IF EXISTS seniors;
DROP TABLE IF EXISTS notes;
DROP TABLE IF EXISTS teachers;

-- Remove the two main tables. CASCADE lets a table be removed even
-- if some other table still points at it.
DROP TABLE IF EXISTS courses CASCADE;
DROP TABLE IF EXISTS students CASCADE;

-- The students table.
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

-- The courses table from class 3: types only.
CREATE TABLE courses (
    course_id   INT,
    course_name VARCHAR(20),
    seats       INT,
    fee         NUMERIC(8,2),
    is_online   BOOLEAN,
    starts_on   DATE
);

INSERT INTO courses (course_id, course_name, seats, fee, is_online, starts_on)
VALUES
(1, 'Databases',  25, 4500.00, TRUE,  '2027-01-11'),
(2, 'Python',     30, 6000.50, FALSE, '2027-01-18'),
(3, 'Statistics', 40, 3999.99, TRUE,  '2027-01-28'),
(4, 'Excel',      15, 2500.00, FALSE, '2027-02-22');

-- Quick check: should say 8 and 4.
SELECT (SELECT COUNT(*) FROM students) AS students_loaded,
       (SELECT COUNT(*) FROM courses)  AS courses_loaded;
