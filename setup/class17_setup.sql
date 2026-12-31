-- =====================================================================
--  SQL CLASS 17  |  Setup for pgAdmin 4 + PostgreSQL 17
--  Curriculum class 17: Normalization & Data Modeling.
--  Run this before you start, on the sql_class database, and again
--  whenever your tables are in a mess.
--  It gives you the five tables of classes 10 to 16, in their first
--  state:
--    students     12 rows
--    courses      5 rows
--    enrollments  5 rows
--    trainers     6 rows
--    branches     4 rows
--  and three practice tables that are new in class 17:
--    first_sheet   4 rows   one line for each student, with all
--                           the courses of a student in one cell
--    office_sheet  5 rows   one line for each enrollment, with the
--                           city and the fee written into it
--    student_list  12 rows  the students with city and state
--  Safe to run again at any time: it drops first, then makes.
-- =====================================================================
--  HOW: select the database sql_class -> Tools -> Query Tool -> open
--  this file (folder icon) or paste all of it -> press F5.
--  The Data Output tab should show eight figures: 12, 5, 5, 6, 4
--  for the five tables, and 4, 5, 12 for the three new ones.
--
--  IF THIS FILE RUNS WITHOUT END: another Query Tool still has a
--  transaction open. Go to that tab and run the one word ROLLBACK;
--  there. This file then finishes by itself.
-- =====================================================================

-- If a transaction is still open in this Query Tool, it is ended
-- here and its changes are taken back. If none is open, PostgreSQL
-- only remarks that there is no transaction in progress.
ROLLBACK;

-- Tables that point at other tables are removed first.
DROP TABLE IF EXISTS payments;
DROP TABLE IF EXISTS trainers;
DROP TABLE IF EXISTS enrollments;

-- The practice tables of this class, and the table that Part D
-- of the class file makes.
DROP TABLE IF EXISTS first_sheet;
DROP TABLE IF EXISTS office_sheet;
DROP TABLE IF EXISTS student_list;
DROP TABLE IF EXISTS cities;

-- Tables that may be left over from earlier classes.
DROP TABLE IF EXISTS branches;
DROP TABLE IF EXISTS books;
DROP TABLE IF EXISTS seniors;
DROP TABLE IF EXISTS notes;
DROP TABLE IF EXISTS teachers;

-- Remove the two main tables. CASCADE lets a table be removed even
-- if some other table still points at it.
DROP TABLE IF EXISTS courses CASCADE;
DROP TABLE IF EXISTS students CASCADE;

-- The students table, as in classes 5 to 16.
CREATE TABLE students (
    student_id   INT PRIMARY KEY,
    student_name VARCHAR(50) NOT NULL,
    city         VARCHAR(30) NOT NULL,
    age          INT NOT NULL CHECK (age >= 16),
    marks        INT CHECK (marks >= 0),
    joined_on    DATE NOT NULL
);

INSERT INTO students (student_id, student_name, city, age, marks, joined_on)
VALUES
(1,  'Anu',    'Chennai',   19, 82,   '2026-11-02'),
(2,  'Rahul',  'Mumbai',    21, 67,   '2026-11-03'),
(3,  'Meena',  'Chennai',   20, 91,   '2026-11-05'),
(4,  'John',   'Delhi',     22, 45,   '2026-11-09'),
(5,  'Sara',   'Mumbai',    19, 74,   '2026-11-12'),
(6,  'Arjun',  'Bangalore', 23, 58,   '2026-11-16'),
(7,  'Priya',  'Delhi',     20, 88,   '2026-11-20'),
(8,  'Ravi',   'Bangalore', 21, 35,   '2026-11-24'),
(9,  'Kavya',  'Pune',      20, NULL, '2026-11-27'),
(10, 'Deepa',  'Chennai',   22, 79,   '2026-12-03'),
(11, 'Vikram', 'Chennai',   24, 63,   '2026-12-07'),
(12, 'Nisha',  'Mumbai',    18, 49,   '2026-12-10');

-- The courses table, as in classes 5 to 16.
CREATE TABLE courses (
    course_id   INT PRIMARY KEY,
    course_name VARCHAR(20) NOT NULL UNIQUE,
    seats       INT CHECK (seats > 0),
    fee         NUMERIC(8,2) CHECK (fee >= 0),
    is_online   BOOLEAN,
    starts_on   DATE
);

INSERT INTO courses (course_id, course_name, seats, fee, is_online, starts_on)
VALUES
(1, 'Databases',  25, 4500.00, TRUE,  '2027-01-11'),
(2, 'Python',     30, 6000.50, FALSE, '2027-01-18'),
(3, 'Statistics', 40, 3999.99, TRUE,  '2027-01-28'),
(4, 'Excel',      15, 2500.00, FALSE, '2027-02-22'),
(5, 'Tableau',    20, 5200.00, TRUE,  '2027-03-01');

-- The enrollments table: who has joined which course.
CREATE TABLE enrollments (
    enrollment_id INT PRIMARY KEY,
    student_id    INT NOT NULL REFERENCES students (student_id),
    course_id     INT NOT NULL REFERENCES courses (course_id),
    enrolled_on   DATE NOT NULL
);

INSERT INTO enrollments (enrollment_id, student_id, course_id, enrolled_on)
VALUES
(1, 1, 1, '2026-12-01'),
(2, 1, 2, '2026-12-01'),
(3, 2, 2, '2026-12-03'),
(4, 5, 3, '2026-12-05'),
(5, 8, 1, '2026-12-08');

-- The trainers table, as in classes 9 to 16.
CREATE TABLE trainers (
    trainer_id   INT PRIMARY KEY,
    trainer_name VARCHAR(50) NOT NULL,
    course_id    INT REFERENCES courses (course_id),
    mentor_id    INT REFERENCES trainers (trainer_id)
);

INSERT INTO trainers (trainer_id, trainer_name, course_id, mentor_id)
VALUES
(1, 'Lakshmi', 1,    NULL),
(2, 'Farhan',  2,    1),
(3, 'Geetha',  3,    1),
(4, 'Harish',  4,    2),
(5, 'Usha',    NULL, 2),
(6, 'Imran',   NULL, 3);

-- The branches table, as in classes 10 to 16.
CREATE TABLE branches (
    branch_id INT PRIMARY KEY,
    city      VARCHAR(30) NOT NULL UNIQUE
);

INSERT INTO branches (branch_id, city)
VALUES
(1, 'Chennai'),
(2, 'Mumbai'),
(3, 'Delhi'),
(4, 'Hyderabad');

-- NEW IN CLASS 17. The sheet as the office first kept it: one line
-- for each student, and every course of a student in the same cell.
CREATE TABLE first_sheet (
    student_name VARCHAR(50) PRIMARY KEY,
    city         VARCHAR(30) NOT NULL,
    courses      VARCHAR(100) NOT NULL
);

INSERT INTO first_sheet (student_name, city, courses)
VALUES
('Anu',   'Chennai',   'Databases, Python'),
('Rahul', 'Mumbai',    'Python'),
('Sara',  'Mumbai',    'Statistics'),
('Ravi',  'Bangalore', 'Databases');

-- NEW IN CLASS 17. The sheet with one line for each enrollment. A
-- line is found by two columns together, the student and the
-- course, so the primary key has two columns.
CREATE TABLE office_sheet (
    student_name VARCHAR(50) NOT NULL,
    city         VARCHAR(30) NOT NULL,
    course_name  VARCHAR(20) NOT NULL,
    fee          NUMERIC(8,2) NOT NULL,
    enrolled_on  DATE NOT NULL,
    PRIMARY KEY (student_name, course_name)
);

INSERT INTO office_sheet (student_name, city, course_name, fee, enrolled_on)
VALUES
('Anu',   'Chennai',   'Databases',  4500.00, '2026-12-01'),
('Anu',   'Chennai',   'Python',     6000.50, '2026-12-01'),
('Rahul', 'Mumbai',    'Python',     6000.50, '2026-12-03'),
('Sara',  'Mumbai',    'Statistics', 3999.99, '2026-12-05'),
('Ravi',  'Bangalore', 'Databases',  4500.00, '2026-12-08');

-- NEW IN CLASS 17. The twelve students with their city and the
-- state in which that city lies.
CREATE TABLE student_list (
    student_id   INT PRIMARY KEY,
    student_name VARCHAR(50) NOT NULL,
    city         VARCHAR(30) NOT NULL,
    state        VARCHAR(30) NOT NULL
);

INSERT INTO student_list (student_id, student_name, city, state)
VALUES
(1,  'Anu',    'Chennai',   'Tamil Nadu'),
(2,  'Rahul',  'Mumbai',    'Maharashtra'),
(3,  'Meena',  'Chennai',   'Tamil Nadu'),
(4,  'John',   'Delhi',     'Delhi'),
(5,  'Sara',   'Mumbai',    'Maharashtra'),
(6,  'Arjun',  'Bangalore', 'Karnataka'),
(7,  'Priya',  'Delhi',     'Delhi'),
(8,  'Ravi',   'Bangalore', 'Karnataka'),
(9,  'Kavya',  'Pune',      'Maharashtra'),
(10, 'Deepa',  'Chennai',   'Tamil Nadu'),
(11, 'Vikram', 'Chennai',   'Tamil Nadu'),
(12, 'Nisha',  'Mumbai',    'Maharashtra');

-- Quick check: should say 12, 5, 5, 6 and 4, and then 4, 5 and 12.
SELECT (SELECT COUNT(*) FROM students)     AS students_loaded,
       (SELECT COUNT(*) FROM courses)      AS courses_loaded,
       (SELECT COUNT(*) FROM enrollments)  AS enrollments_loaded,
       (SELECT COUNT(*) FROM trainers)     AS trainers_loaded,
       (SELECT COUNT(*) FROM branches)     AS branches_loaded,
       (SELECT COUNT(*) FROM first_sheet)  AS first_sheet_loaded,
       (SELECT COUNT(*) FROM office_sheet) AS office_sheet_loaded,
       (SELECT COUNT(*) FROM student_list) AS student_list_loaded;
