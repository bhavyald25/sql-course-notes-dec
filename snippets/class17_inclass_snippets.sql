-- =====================================================================
--  SQL CLASS 17  |  Normalization & Data Modeling
--  The statements from class, in order, each with what to expect.
--  Curriculum class 17: why data is kept in several small tables and
--  not on one big sheet. The three normal forms 1NF, 2NF and 3NF,
--  and the model of a database: its tables and the links between
--  them.
-- =====================================================================
--  HOW TO USE THIS FILE
--  1. Run class17_setup.sql first. It adds three practice tables to
--     the five you know: first_sheet, office_sheet and student_list.
--  2. Open this file in the Query Tool (folder icon -> Open File).
--  3. Select ONE statement with the mouse and press F5.
--  4. Compare what you see with the "Expect" line above it.
--
--  PARTS B AND C CHANGE ROWS INSIDE A TRANSACTION and end with
--  ROLLBACK, so that nothing stays changed. Go through each of
--  them from its BEGIN to its ROLLBACK without a break.
--
--  PART D CHANGES TWO TABLES FOR GOOD: it makes a table cities and
--  takes a column out of student_list. Run its statements once.
--  To repeat Part D, run the setup first.
--
--  ONE STATEMENT IS MEANT TO FAIL: B6. THREE ARE MARKED TRAP: A2,
--  A3 and B2. A trap runs without an error, and its answer is
--  wrong or does harm.
--
--  IF YOU ARE LOST: run the one word ROLLBACK; and then run
--  class17_setup.sql again.
--
--  SHORT ON TIME? The core is Parts A to E. Part O is optional.
-- =====================================================================


-- =====================================================================
-- PART A | 1NF: one value in one cell
-- =====================================================================

-- A1  Start from what you know: a table, read with SELECT. This is
--     the sheet as the office first kept it: one line for each
--     student, and all the courses of a student in one cell.
--     Expect: 4 rows, 3 columns (Anu has "Databases, Python")
SELECT * FROM first_sheet;

-- A2  TRAP. Who takes Python? The cell of Anu does not hold the
--     word Python alone, so the comparison passes her over.
--     Expect: 1 row, 1 column (Rahul; Anu is missing)
SELECT student_name FROM first_sheet
WHERE courses = 'Python';

-- A3  TRAP. How many students has each course? GROUP BY takes
--     "Databases, Python" for a course of its own.
--     Expect: 4 rows, 2 columns (four "courses", each with 1)
SELECT courses, COUNT(*) AS how_many
FROM first_sheet
GROUP BY courses
ORDER BY courses;

-- A4  The same facts with one value in every cell: one line for
--     each course of a student. A line now has room for the fee
--     and for the date as well. A table like this one is in first
--     normal form, 1NF.
--     Expect: 5 rows, 5 columns
SELECT * FROM office_sheet
ORDER BY enrolled_on, course_name;

-- A5  The question of A2 once more.
--     Expect: 2 rows, 1 column (Anu, Rahul)
SELECT student_name FROM office_sheet
WHERE course_name = 'Python'
ORDER BY student_name;

-- A6  TRY IT YOURSELF: the question of A3 once more.
--     Expect: 3 rows, 2 columns (Databases 2, Python 2,
--     Statistics 1)
SELECT course_name, COUNT(*) AS how_many
FROM office_sheet
GROUP BY course_name
ORDER BY course_name;


-- =====================================================================
-- PART B | One big sheet and its three troubles
-- =====================================================================

-- B1  The sheet of A4 repeats itself: Chennai twice for Anu,
--     6000.50 twice for Python. Three things go wrong on such a
--     sheet. They are tried inside a transaction, so that the
--     sheet can be put back afterwards.
--     Expect: Messages: BEGIN
BEGIN;

-- B2  TRAP. The first trouble, with a change. Python is to cost
--     6500, and the fee is corrected in the line of Anu only.
--     Expect: Messages: UPDATE 1
UPDATE office_sheet SET fee = 6500
WHERE student_name = 'Anu' AND course_name = 'Python';

-- B3  The sheet now has two answers to one question: what does
--     Python cost?
--     Expect: 2 rows, 3 columns (Anu 6500.00, Rahul 6000.50)
SELECT student_name, course_name, fee FROM office_sheet
WHERE course_name = 'Python'
ORDER BY student_name;

-- B4  The second trouble, with a removal. Sara leaves the
--     institute, and her line is deleted.
--     Expect: Messages: DELETE 1
DELETE FROM office_sheet
WHERE student_name = 'Sara';

-- B5  Sara was the only student of Statistics. Together with her
--     line, the sheet has lost the course and its fee.
--     Expect: 0 rows, 2 columns
SELECT course_name, fee FROM office_sheet
WHERE course_name = 'Statistics';

-- B6  MEANT TO FAIL. The third trouble, with an addition. Tableau
--     is a new course that nobody has joined yet. A line of this
--     sheet needs a student, so the course cannot be entered.
--     Expect: ERROR: null value in column "student_name" of relation
--     "office_sheet" violates not-null constraint
INSERT INTO office_sheet (course_name, fee)
VALUES ('Tableau', 5200);

-- B7  The transaction is ended, and the sheet is again as A4
--     showed it.
--     Expect: Messages: ROLLBACK
ROLLBACK;


-- =====================================================================
-- PART C | 2NF: every fact beside the key it belongs to
-- =====================================================================

-- C1  A line of the sheet is found by two columns together, the
--     student and the course. The city has nothing to do with the
--     course. It is a fact about the student alone, and DISTINCT
--     shows each of these facts once.
--     Expect: 4 rows, 2 columns
SELECT DISTINCT student_name, city FROM office_sheet
ORDER BY student_name;

-- C2  The fee is a fact about the course alone.
--     Expect: 3 rows, 2 columns (Databases 4500.00, Python 6000.50,
--     Statistics 3999.99)
SELECT DISTINCT course_name, fee FROM office_sheet
ORDER BY course_name;

-- C3  These two lists are the tables students and courses, and
--     what is left of the sheet is the table enrollments. With
--     three tables the troubles of Part B do not arise. This is
--     tried in a transaction as well.
--     Expect: Messages: BEGIN
BEGIN;

-- C4  A change: the fee of Python stands in one row of one table.
--     Expect: Messages: UPDATE 1
UPDATE courses SET fee = 6500
WHERE course_id = 2;

-- C5  Everybody who takes Python is shown with the new fee.
--     Expect: 2 rows, 3 columns (Anu 6500.00, Rahul 6500.00)
SELECT s.student_name, c.course_name, c.fee
FROM enrollments AS e
JOIN students AS s ON e.student_id = s.student_id
JOIN courses AS c ON e.course_id = c.course_id
WHERE c.course_name = 'Python'
ORDER BY s.student_name;

-- C6  A removal: the enrollment of Sara, number 4, is deleted.
--     Expect: Messages: DELETE 1
DELETE FROM enrollments
WHERE enrollment_id = 4;

-- C7  Statistics is still a course, and its fee is known.
--     Expect: 1 row, 2 columns (Statistics 3999.99)
SELECT course_name, fee FROM courses
WHERE course_id = 3;

-- C8  An addition needs no trial: Excel and Tableau have been rows
--     of courses all along, without a single student.
--     Expect: Messages: ROLLBACK
ROLLBACK;


-- =====================================================================
-- PART D | 3NF: no fact that hangs on another column
-- =====================================================================

-- D1  A list of the students with one more column, the state.
--     Its key is a single column, student_id.
--     Expect: 12 rows, 4 columns
SELECT * FROM student_list
ORDER BY city, student_id;

-- D2  The state is decided by the city, and the city is not the
--     key of this table. Tamil Nadu is written four times.
--     Expect: 5 rows, 2 columns
SELECT DISTINCT city, state FROM student_list
ORDER BY city;

-- D3  CREATE TABLE ... AS makes a new table out of the answer of
--     a query. Here each city gets one row, with its state.
--     Expect: Messages: SELECT 5
CREATE TABLE cities AS
SELECT DISTINCT city, state FROM student_list;

-- D4  The column is not needed in the list of students any more.
--     Expect: Messages: ALTER TABLE
ALTER TABLE student_list
DROP COLUMN state;

-- D5  TRY IT YOURSELF: every student with the state, by a join on
--     the city. Nothing was lost, and each state is stored once.
--     Expect: 12 rows, 3 columns
SELECT s.student_name, s.city, c.state
FROM student_list AS s
JOIN cities AS c ON s.city = c.city
ORDER BY s.student_id;


-- =====================================================================
-- PART E | The model: tables and the links between them
-- =====================================================================

-- E1  The big sheet of A4 was not lost when it was cut up. A join
--     of the three tables puts it together again.
--     Expect: 5 rows, 5 columns (the rows of A4)
SELECT s.student_name, s.city, c.course_name, c.fee, e.enrolled_on
FROM enrollments AS e
JOIN students AS s ON e.student_id = s.student_id
JOIN courses AS c ON e.course_id = c.course_id
ORDER BY e.enrolled_on, c.course_name;

-- E2  In a drawing of the database every table is a box, and every
--     foreign key is a line between two boxes. PostgreSQL keeps a
--     list of these lines.
--     Expect: 4 rows, 2 columns (two for enrollments, two for
--     trainers)
SELECT table_name, constraint_name
FROM information_schema.table_constraints
WHERE constraint_type = 'FOREIGN KEY'
  AND table_schema = 'public'
ORDER BY table_name, constraint_name;


-- =====================================================================
-- PART O | OPTIONAL — only if you have time
-- =====================================================================

-- O1  O1 to O4 belong together. A new need: a student may pay a
--     fee in several parts. A payment is a thing of its own, with
--     a key of its own, and it belongs to one enrollment. In the
--     drawing that is a new box, with a line to enrollments.
--     Expect: Messages: CREATE TABLE
CREATE TABLE payments (
    payment_id    INT PRIMARY KEY,
    enrollment_id INT NOT NULL REFERENCES enrollments (enrollment_id),
    amount        NUMERIC(8,2) NOT NULL CHECK (amount > 0),
    paid_on       DATE NOT NULL
);

-- O2  Expect: Messages: INSERT 0 3
INSERT INTO payments (payment_id, enrollment_id, amount, paid_on)
VALUES
(1, 1, 2500.00, '2026-12-01'),
(2, 1, 2000.00, '2026-12-15'),
(3, 3, 6000.50, '2026-12-03');

-- O3  Expect: 2 rows, 2 columns (enrollment 1: 4500.00,
--     enrollment 3: 6000.50)
SELECT enrollment_id, SUM(amount) AS paid
FROM payments
GROUP BY enrollment_id
ORDER BY enrollment_id;

-- O4  The list of E2 has a fifth line now.
--     Expect: 5 rows, 2 columns
SELECT table_name, constraint_name
FROM information_schema.table_constraints
WHERE constraint_type = 'FOREIGN KEY'
  AND table_schema = 'public'
ORDER BY table_name, constraint_name;

-- O5  A test for the words "depends on": if every course has
--     exactly one fee on the sheet, the fee depends on the course.
--     Expect: 3 rows, 2 columns (1 for each course)
SELECT course_name, COUNT(DISTINCT fee) AS different_fees
FROM office_sheet
GROUP BY course_name
ORDER BY course_name;

-- O6  The proof for E1, with EXCEPT from class 10: the rows of the
--     join without the rows of the sheet. Nothing is left over.
--     Expect: 0 rows, 5 columns
SELECT s.student_name, s.city, c.course_name, c.fee, e.enrolled_on
FROM enrollments AS e
JOIN students AS s ON e.student_id = s.student_id
JOIN courses AS c ON e.course_id = c.course_id
EXCEPT
SELECT * FROM office_sheet;


-- =====================================================================
-- PRACTICE | Answers for the task list at the end of the notes
-- =====================================================================
-- Try each task yourself before you read its answer here.
-- Tasks 1, 2, 13 and 14 need no query; their answers are in the
-- notes.
-- An answer may consist of several statements. Run them one by one,
-- in the order given.
-- The answers are right on tables that come straight from the
-- setup, and also on tables on which Parts A to E have been run.
-- Where an answer changes something, it does so between BEGIN and
-- ROLLBACK, and nothing is left behind.

-- P3  On first_sheet the comparison finds only the cell that
--     holds the one word. Anu is not counted.
--     Expect: 1 row, 1 column (1)
SELECT COUNT(*) AS in_databases FROM first_sheet
WHERE courses = 'Databases';

--     Expect: 1 row, 1 column (2)
SELECT COUNT(*) AS in_databases FROM office_sheet
WHERE course_name = 'Databases';

-- P4  LIKE finds both students this time.
--     Expect: 2 rows, 1 column (Anu, Rahul)
SELECT student_name FROM first_sheet
WHERE courses LIKE '%Python%'
ORDER BY student_name;

-- P5  Expect: Messages: BEGIN
BEGIN;

--     Expect: Messages: UPDATE 1
UPDATE office_sheet SET city = 'Madurai'
WHERE student_name = 'Anu' AND course_name = 'Databases';

--     Anu now has two cities.
--     Expect: 5 rows, 2 columns
SELECT DISTINCT student_name, city FROM office_sheet
ORDER BY student_name, city;

--     Expect: Messages: ROLLBACK
ROLLBACK;

-- P6  Expect: Messages: BEGIN
BEGIN;

--     Expect: Messages: DELETE 2
DELETE FROM office_sheet
WHERE course_name = 'Databases';

--     Databases and its fee of 4500.00 are gone with the two rows.
--     Expect: 2 rows, 2 columns (Python 6000.50, Statistics 3999.99)
SELECT DISTINCT course_name, fee FROM office_sheet
ORDER BY course_name;

--     Expect: Messages: ROLLBACK
ROLLBACK;

-- P7  Expect: Messages: BEGIN
BEGIN;

--     A course without a student is no difficulty for courses.
--     Expect: Messages: INSERT 0 1
INSERT INTO courses (course_id, course_name, seats, fee, is_online, starts_on)
VALUES (6, 'Power BI', 20, 4800, TRUE, '2027-04-05');

--     Expect: 1 row, 1 column (6)
SELECT COUNT(*) AS all_courses FROM courses;

--     Expect: Messages: ROLLBACK
ROLLBACK;

-- P8  Expect: 5 rows, 3 columns
SELECT student_name, course_name, enrolled_on FROM office_sheet
ORDER BY enrolled_on, course_name;

-- P9  Expect: 4 rows, 2 columns (1 for each student)
SELECT student_name, COUNT(DISTINCT city) AS different_cities
FROM office_sheet
GROUP BY student_name
ORDER BY student_name;

-- P10 Expect: 5 rows, 4 columns (Lakshmi twice, Farhan twice,
--     Geetha once in the last column)
SELECT t.trainer_id, t.trainer_name, t.mentor_id,
       m.trainer_name AS mentor_name
FROM trainers AS t
JOIN trainers AS m ON t.mentor_id = m.trainer_id
ORDER BY t.trainer_id;

-- P11 Expect: Messages: BEGIN
BEGIN;

--     Expect: Messages: SELECT 5
CREATE TABLE trainer_sheet AS
SELECT t.trainer_id, t.trainer_name, t.mentor_id,
       m.trainer_name AS mentor_name
FROM trainers AS t
JOIN trainers AS m ON t.mentor_id = m.trainer_id;

--     Expect: Messages: SELECT 3
CREATE TABLE mentors AS
SELECT DISTINCT mentor_id, mentor_name FROM trainer_sheet;

--     Expect: Messages: ALTER TABLE
ALTER TABLE trainer_sheet
DROP COLUMN mentor_name;

--     Expect: 5 rows, 2 columns
SELECT s.trainer_name, m.mentor_name
FROM trainer_sheet AS s
JOIN mentors AS m ON s.mentor_id = m.mentor_id
ORDER BY s.trainer_id;

--     The two new tables disappear with the ROLLBACK.
--     Expect: Messages: ROLLBACK
ROLLBACK;

-- P12 Expect: 5 rows, 3 columns (Lakshmi, Farhan, Farhan, Geetha,
--     Lakshmi in the last column)
SELECT s.student_name, c.course_name, t.trainer_name
FROM enrollments AS e
JOIN students AS s ON e.student_id = s.student_id
JOIN courses AS c ON e.course_id = c.course_id
JOIN trainers AS t ON t.course_id = c.course_id
ORDER BY e.enrollment_id;

-- P15 A student with several courses ...
--     Expect: 1 row, 2 columns (student 1 with 2)
SELECT student_id, COUNT(*) AS courses_taken
FROM enrollments
GROUP BY student_id
HAVING COUNT(*) > 1;

--     ... and courses with several students.
--     Expect: 2 rows, 2 columns (courses 1 and 2, each with 2)
SELECT course_id, COUNT(*) AS students_in_it
FROM enrollments
GROUP BY course_id
HAVING COUNT(*) > 1
ORDER BY course_id;
