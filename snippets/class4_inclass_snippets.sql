-- =====================================================================
--  SQL CLASS 4  |  Constraints & Keys
--  The statements from class, in order, each with what to expect.
--  Curriculum class 4: rules that a table applies to every row.
--  NOT NULL, UNIQUE, CHECK, PRIMARY KEY and FOREIGN KEY.
-- =====================================================================
--  HOW TO USE THIS FILE
--  1. Run class4_setup.sql first (students: 8 rows, courses: 4 rows).
--  2. Open this file in the Query Tool (folder icon -> Open File).
--  3. Select ONE statement with the mouse and press F5.
--  4. Compare what you see with the "Expect" line above it.
--  Go in order. Each part builds on the one before it.
--
--  IN PART A, FOUR WRONG ROWS ARE ACCEPTED. That is the problem this
--  class solves. Part B then starts again with a clean table.
--
--  ELEVEN STATEMENTS IN PARTS A TO F ARE MEANT TO FAIL. They are
--  marked MEANT TO FAIL. In each one PostgreSQL turns something down
--  and says why. A statement that is turned down changes nothing.
--
--  Nearly every row that should not get in has 9 as its id. From
--  Part B on, a 9 in your courses table means that one of those rows
--  was typed differently and got in. The CATCH-UP block at the very
--  end of this file puts the tables right again.
--
--  SHORT ON TIME? The core is Parts A to F. Part O is optional. After
--  it come the answers to the practice tasks, and then CATCH-UP.
-- =====================================================================


-- =====================================================================
-- PART A | A table with types and nothing else
-- =====================================================================

-- A1  Data check: the courses table from class 3, as the setup file
--     built it. Each column has a type, and that is all.
--     Expect: 4 rows, 6 columns
SELECT * FROM courses;

-- A2  A course with an id and some seats, and nothing more. No name,
--     no fee, no date. Does the table take it?
--     Expect: Messages: INSERT 0 1
INSERT INTO courses (course_id, seats) VALUES (9, 20);

-- A3  Python is in the table already. Here it comes a second time.
--     Expect: Messages: INSERT 0 1
INSERT INTO courses (course_id, course_name) VALUES (9, 'Python');

-- A4  A course with minus five seats.
--     Expect: Messages: INSERT 0 1
INSERT INTO courses (course_id, course_name, seats) VALUES (9, 'Tableau', -5);

-- A5  There is a course number 1 already. This is one more.
--     Expect: Messages: INSERT 0 1
INSERT INTO courses (course_id, course_name) VALUES (1, 'Power BI');

-- A6  All four went in. A number went into each number column and
--     text into the text column, and types are the only thing this
--     table looks at. See the damage: a course with no name, Python
--     twice, -5 seats, two courses numbered 1 and three numbered 9.
--     Expect: 8 rows, 6 columns
SELECT * FROM courses;

-- A7  MEANT TO FAIL. Ask for a rule now: seats must be more than 0.
--     Before it takes a rule, PostgreSQL tries it on the rows that are
--     in the table. The -5 does not pass, so the rule is turned down.
--     Expect: ERROR: check constraint "courses_seats_check" of relation
--     "courses" is violated by some row
ALTER TABLE courses ADD CHECK (seats > 0);


-- =====================================================================
-- PART B | NOT NULL: this column must have a value
-- =====================================================================

-- B1  The table is in a mess. Remove it and begin again.
--     Expect: Messages: DROP TABLE
DROP TABLE courses;

-- B2  Start from what you know: the CREATE TABLE of class 3.
--     Upgrade: two new words after the type of course_name. With
--     NOT NULL, a row that has no course_name cannot be stored.
--     Expect: Messages: CREATE TABLE
CREATE TABLE courses (
    course_id   INT,
    course_name VARCHAR(20) NOT NULL,
    seats       INT,
    fee         NUMERIC(8,2),
    is_online   BOOLEAN,
    starts_on   DATE
);

-- B3  The four good courses go back in.
--     Expect: Messages: INSERT 0 4
INSERT INTO courses (course_id, course_name, seats, fee, is_online, starts_on)
VALUES
(1, 'Databases',  25, 4500.00, TRUE,  '2027-01-11'),
(2, 'Python',     30, 6000.50, FALSE, '2027-01-18'),
(3, 'Statistics', 40, 3999.99, TRUE,  '2027-01-28'),
(4, 'Excel',      15, 2500.00, FALSE, '2027-02-22');

-- B4  MEANT TO FAIL. A2 once more, letter for letter. It supplies no
--     course_name, and the new table insists on one.
--     Expect: ERROR: null value in column "course_name" of relation
--     "courses" violates not-null constraint
INSERT INTO courses (course_id, seats) VALUES (9, 20);


-- =====================================================================
-- PART C | UNIQUE: no value may appear twice
-- =====================================================================

-- C1  In class 2, ALTER TABLE ... ADD COLUMN gave a table one more
--     column. ALTER TABLE ... ADD can also give it one more rule. The
--     column that the rule is about goes inside the brackets.
--     Expect: Messages: ALTER TABLE
ALTER TABLE courses ADD UNIQUE (course_name);

-- C2  MEANT TO FAIL. A3 once more: a second Python.
--     Expect: ERROR: duplicate key value violates unique constraint
--     "courses_course_name_key"
INSERT INTO courses (course_id, course_name) VALUES (9, 'Python');


-- =====================================================================
-- PART D | CHECK: a condition that every row must pass
-- =====================================================================

-- D1  The very line that was turned down in A7. The table holds only
--     good rows now, so the rule is taken. The condition is written
--     inside the brackets, and > stands for "more than".
--     Expect: Messages: ALTER TABLE
ALTER TABLE courses ADD CHECK (seats > 0);

-- D2  MEANT TO FAIL. A4 once more: minus five seats.
--     Expect: ERROR: new row for relation "courses" violates check
--     constraint "courses_seats_check"
INSERT INTO courses (course_id, course_name, seats) VALUES (9, 'Tableau', -5);

-- D3  TRY IT YOURSELF before reading the answer below. Write a rule
--     that keeps a negative fee out. A free course, with a fee of 0,
--     must still be possible. >= stands for "more than or equal to".
--     Expect: Messages: ALTER TABLE
ALTER TABLE courses ADD CHECK (fee >= 0);

-- D4  MEANT TO FAIL. A fee of minus one hundred rupees.
--     Expect: ERROR: new row for relation "courses" violates check
--     constraint "courses_fee_check"
INSERT INTO courses (course_id, course_name, fee) VALUES (9, 'Tableau', -100);


-- =====================================================================
-- PART E | PRIMARY KEY: one column to tell the rows apart
-- =====================================================================

-- E1  PRIMARY KEY is NOT NULL and UNIQUE in one, placed on the column
--     that tells one row from another. A table has room for just one.
--     Expect: Messages: ALTER TABLE
ALTER TABLE courses ADD PRIMARY KEY (course_id);

-- E2  MEANT TO FAIL. A5 once more: a second course 1. The UNIQUE half
--     of the primary key stops it.
--     Expect: ERROR: duplicate key value violates unique constraint
--     "courses_pkey"
INSERT INTO courses (course_id, course_name) VALUES (1, 'Power BI');

-- E3  MEANT TO FAIL. A course that has no id at all. The NOT NULL half
--     of the primary key stops this one.
--     Expect: ERROR: null value in column "course_id" of relation
--     "courses" violates not-null constraint
INSERT INTO courses (course_name) VALUES ('Power BI');

-- E4  MEANT TO FAIL. Ask for a second primary key on the same table.
--     Expect: ERROR: multiple primary keys for table "courses" are not
--     allowed
ALTER TABLE courses ADD PRIMARY KEY (course_name);

-- E5  A row with nothing wrong in it: a new id, a new name, seats
--     above 0 and a fee that is not negative. All four rules let it
--     through.
--     Expect: Messages: INSERT 0 1
INSERT INTO courses (course_id, course_name, seats, fee, is_online, starts_on)
VALUES (5, 'Tableau', 20, 5200.00, TRUE, '2027-03-01');

-- E6  Five courses, and none of the wrong rows from Part A.
--     Expect: 5 rows, 6 columns
SELECT * FROM courses;


-- =====================================================================
-- PART F | FOREIGN KEY: a value that must exist in another table
-- =====================================================================

-- F1  A third table: which student has joined which course. This time
--     the rules are part of the CREATE TABLE statement. Each one
--     follows the type of the column it belongs to. REFERENCES makes
--     a foreign key: enrollments will take a student_id only if the
--     students table has it, and a course_id only if the courses
--     table has it.
--     Expect: Messages: CREATE TABLE
CREATE TABLE enrollments (
    enrollment_id INT PRIMARY KEY,
    student_id    INT NOT NULL REFERENCES students (student_id),
    course_id     INT NOT NULL REFERENCES courses (course_id),
    enrolled_on   DATE NOT NULL
);

-- F2  Five enrollments. Student 1 (Anu) joins two courses, and courses
--     1 and 2 get two students each. Repeats are fine in a foreign key
--     column, as long as every value is found in the other table.
--     Expect: Messages: INSERT 0 5
INSERT INTO enrollments (enrollment_id, student_id, course_id, enrolled_on)
VALUES
(1, 1, 1, '2026-12-01'),
(2, 1, 2, '2026-12-01'),
(3, 2, 2, '2026-12-03'),
(4, 5, 3, '2026-12-05'),
(5, 8, 1, '2026-12-08');

-- F3  Read it back.
--     Expect: 5 rows, 4 columns
SELECT * FROM enrollments;

-- F4  MEANT TO FAIL. The students table ends at student 8. Nobody has
--     the number 99.
--     Expect: ERROR: insert or update on table "enrollments" violates
--     foreign key constraint "enrollments_student_id_fkey"
INSERT INTO enrollments (enrollment_id, student_id, course_id, enrolled_on)
VALUES (9, 99, 1, '2026-12-10');

-- F5  MEANT TO FAIL. Student 1 is real, but no course has the number
--     99.
--     Expect: ERROR: insert or update on table "enrollments" violates
--     foreign key constraint "enrollments_course_id_fkey"
INSERT INTO enrollments (enrollment_id, student_id, course_id, enrolled_on)
VALUES (9, 1, 99, '2026-12-10');

-- F6  MEANT TO FAIL. The link protects the other side too. While
--     enrollments refers to courses, the courses table cannot be
--     removed. (The message suggests the word CASCADE. Leave it out.)
--     Expect: ERROR: cannot drop table courses because other objects
--     depend on it
DROP TABLE courses;


-- =====================================================================
-- PART O | OPTIONAL — only if you have time
-- =====================================================================

-- O1  MEANT TO FAIL. F6 for a single row. DELETE removes rows, and
--     WHERE says which rows (WHERE is the subject of class 5). Two
--     enrollments refer to course 1, so that course has to stay.
--     Expect: ERROR: update or delete on table "courses" violates
--     foreign key constraint "enrollments_course_id_fkey" on table
--     "enrollments"
DELETE FROM courses WHERE course_id = 1;

-- O2  One rule can cover two columns at once, and it can carry a name
--     of your choice. This one keeps a student from being entered
--     twice for the same course.
--     Expect: Messages: ALTER TABLE
ALTER TABLE enrollments
ADD CONSTRAINT no_double_enrollment UNIQUE (student_id, course_id);

-- O3  MEANT TO FAIL. Student 1 is in course 1 already. Look for the
--     name from O2 in the message.
--     Expect: ERROR: duplicate key value violates unique constraint
--     "no_double_enrollment"
INSERT INTO enrollments (enrollment_id, student_id, course_id, enrolled_on)
VALUES (9, 1, 1, '2026-12-10');

-- O4  The name is also how a rule is taken away again.
--     Expect: Messages: ALTER TABLE
ALTER TABLE enrollments DROP CONSTRAINT no_double_enrollment;


-- =====================================================================
-- PRACTICE | Answers for the task list at the end of the notes
-- =====================================================================
-- Try each task yourself before you read its answer here.
-- Tasks 1, 2, 13 and 14 need no query; their answers are in the notes.

-- P3  MEANT TO FAIL. Student 3 is Meena, so that id is taken.
--     Expect: ERROR: duplicate key value violates unique constraint
--     "students_pkey"
INSERT INTO students (student_id, student_name, city, age)
VALUES (3, 'Kavya', 'Pune', 20);

-- P4  MEANT TO FAIL. No city is given, and city is NOT NULL.
--     Expect: ERROR: null value in column "city" of relation "students"
--     violates not-null constraint
INSERT INTO students (student_id, student_name, age) VALUES (9, 'Kavya', 20);

-- P5  Expect: Messages: CREATE TABLE
CREATE TABLE payments (
    payment_id INT PRIMARY KEY,
    student_id INT NOT NULL REFERENCES students (student_id),
    amount     NUMERIC(8,2) NOT NULL CHECK (amount > 0),
    paid_on    DATE NOT NULL
);

-- P6  Expect: Messages: INSERT 0 3
INSERT INTO payments (payment_id, student_id, amount, paid_on) VALUES
(1, 1, 2000.00, '2026-12-02'),
(2, 2, 3000.50, '2026-12-04'),
(3, 1, 2500.00, '2026-12-09');

-- P7  Expect: 3 rows, 4 columns
SELECT * FROM payments;

-- P8  MEANT TO FAIL. FOREIGN KEY: there is no student 99.
--     Expect: ERROR: insert or update on table "payments" violates
--     foreign key constraint "payments_student_id_fkey"
INSERT INTO payments (payment_id, student_id, amount, paid_on)
VALUES (9, 99, 1000.00, '2026-12-10');

-- P9  MEANT TO FAIL. CHECK: an amount has to be above zero.
--     Expect: ERROR: new row for relation "payments" violates check
--     constraint "payments_amount_check"
INSERT INTO payments (payment_id, student_id, amount, paid_on)
VALUES (9, 3, 0, '2026-12-10');

-- P10 MEANT TO FAIL. NOT NULL: the date is missing.
--     Expect: ERROR: null value in column "paid_on" of relation
--     "payments" violates not-null constraint
INSERT INTO payments (payment_id, student_id, amount) VALUES (9, 3, 1000.00);

-- P11 MEANT TO FAIL. PRIMARY KEY: there is a payment 1 already.
--     Expect: ERROR: duplicate key value violates unique constraint
--     "payments_pkey"
INSERT INTO payments (payment_id, student_id, amount, paid_on)
VALUES (1, 3, 1000.00, '2026-12-10');

-- P12 Expect: Messages: ALTER TABLE
ALTER TABLE students ADD CHECK (age >= 16);

-- P12b MEANT TO FAIL. A student aged 12.
--     Expect: ERROR: new row for relation "students" violates check
--     constraint "students_age_check"
INSERT INTO students (student_id, student_name, city, age)
VALUES (9, 'Kavya', 'Pune', 12);

-- P15 Expect: Messages: DROP TABLE
DROP TABLE payments;


-- =====================================================================
-- CATCH-UP | Only if your tables are in a mess
-- =====================================================================
-- These four statements work from any state. They remove enrollments
-- and courses, and then build courses as it stands at the end of
-- Part E: five courses, with all the rules. Here the rules sit inside
-- CREATE TABLE, which is the usual way to write a table once you know
-- which rules it needs. Afterwards, carry on from F1.
-- (IF EXISTS: remove the table if it is there, and make no fuss if it
-- is not.)

-- Expect: Messages: DROP TABLE
DROP TABLE IF EXISTS enrollments;

-- Expect: Messages: DROP TABLE
DROP TABLE IF EXISTS courses;

-- Expect: Messages: CREATE TABLE
CREATE TABLE courses (
    course_id   INT PRIMARY KEY,
    course_name VARCHAR(20) NOT NULL UNIQUE,
    seats       INT CHECK (seats > 0),
    fee         NUMERIC(8,2) CHECK (fee >= 0),
    is_online   BOOLEAN,
    starts_on   DATE
);

-- Expect: Messages: INSERT 0 5
INSERT INTO courses (course_id, course_name, seats, fee, is_online, starts_on)
VALUES
(1, 'Databases',  25, 4500.00, TRUE,  '2027-01-11'),
(2, 'Python',     30, 6000.50, FALSE, '2027-01-18'),
(3, 'Statistics', 40, 3999.99, TRUE,  '2027-01-28'),
(4, 'Excel',      15, 2500.00, FALSE, '2027-02-22'),
(5, 'Tableau',    20, 5200.00, TRUE,  '2027-03-01');
