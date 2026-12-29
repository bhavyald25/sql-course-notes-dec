-- =====================================================================
--  SQL CLASS 15  |  Transactions & Error Control
--  The statements from class, in order, each with what to expect.
--  Curriculum class 15: UPDATE and DELETE change and remove rows.
--  BEGIN, COMMIT and ROLLBACK put several changes into one
--  transaction: either all of them happen, or none of them does.
-- =====================================================================
--  HOW TO USE THIS FILE
--  1. Run class15_setup.sql first, even if your tables are intact.
--  2. Open this file in the Query Tool (folder icon -> Open File).
--  3. Select ONE statement with the mouse and press F5.
--  4. Compare what you see with the "Expect" line above it.
--
--  THIS FILE CHANGES YOUR TABLES. Go through a part from its first
--  statement to its last, and do not run a statement twice. The
--  figures in the "Expect" lines are only right the first time.
--
--  MANY ANSWERS ARE IN THE MESSAGES TAB TODAY. A statement that
--  changes rows shows no grid. It reports a word and a number,
--  such as UPDATE 1, and its "Expect" line begins with the word
--  Messages.
--
--  THREE STATEMENTS IN PARTS A TO E ARE MEANT TO FAIL: B3, E5 and
--  E6. TWO ARE MARKED TRAP: A4 and C3. They run without an error
--  and do something that was not intended.
--
--  IF YOU ARE LOST: run the one word ROLLBACK; and then run
--  class15_setup.sql again. You are back at the start.
--
--  SHORT ON TIME? The core is Parts A to E. Part O is optional. After
--  it come the answers to the practice tasks in the notes.
-- =====================================================================


-- =====================================================================
-- PART A | UPDATE: changing values in rows that exist
-- =====================================================================

-- A1  Start from what you know: one row, read with SELECT. Until
--     now the marks cell of Kavya has been empty.
--     Expect: 1 row, 3 columns (Kavya, Pune, an empty cell)
SELECT student_name, city, marks FROM students
WHERE student_id = 9;

-- A2  UPDATE changes values in rows that are already there. SET
--     names the column and its new value. WHERE picks the row.
--     No grid appears: the answer is in the Messages tab, and its
--     number says how many rows were changed.
--     Expect: Messages: UPDATE 1
UPDATE students SET marks = 71
WHERE student_id = 9;

-- A3  The same row after the change.
--     Expect: 1 row, 3 columns (Kavya, Pune, 71)
SELECT student_name, city, marks FROM students
WHERE student_id = 9;

-- A4  TRAP. The name is typed with a small k, and no row holds
--     that spelling. PostgreSQL reports no error. The 0 in the
--     message is the only sign that nothing was changed.
--     Expect: Messages: UPDATE 0
UPDATE students SET marks = 60
WHERE student_name = 'kavya';

-- A5  One UPDATE can change several rows, and the new value can be
--     worked out from the old one. Every online course costs 500
--     more from now on.
--     Expect: Messages: UPDATE 3
UPDATE courses SET fee = fee + 500
WHERE is_online;

-- A6  The five fees after the change. Python and Excel are not
--     online and cost what they cost before.
--     Expect: 5 rows, 3 columns (Databases 5000.00, Python 6000.50,
--     Statistics 4499.99, Excel 2500.00, Tableau 5700.00)
SELECT course_name, is_online, fee FROM courses
ORDER BY course_id;

-- A7  TRY IT YOURSELF: two columns in one UPDATE, with a comma
--     between them. For John two values are out of date: the
--     age is 23 now, and a repeated test gave 52 marks.
--     Expect: Messages: UPDATE 1
UPDATE students SET age = 23, marks = 52
WHERE student_id = 4;


-- =====================================================================
-- PART B | DELETE: removing rows
-- =====================================================================

-- B1  DELETE removes whole rows, and WHERE picks them. Ravi leaves
--     the Databases course. The row to remove carries the
--     enrollment_id 5.
--     Expect: Messages: DELETE 1
DELETE FROM enrollments
WHERE enrollment_id = 5;

-- B2  Four enrollments are left.
--     Expect: 4 rows, 4 columns
SELECT * FROM enrollments
ORDER BY enrollment_id;

-- B3  MEANT TO FAIL. Anu is to be removed from students. Two rows
--     of enrollments still carry her number, and the foreign key
--     of class 4 does not let them lose their student.
--     Expect: ERROR: update or delete on table "students" violates
--     foreign key constraint "enrollments_student_id_fkey" on table
--     "enrollments"
DELETE FROM students
WHERE student_id = 1;

-- B4  TRY IT YOURSELF: the branch in Hyderabad is closed. The
--     branches table has no foreign key aimed at it, and the row
--     goes without objection.
--     Expect: Messages: DELETE 1
DELETE FROM branches
WHERE city = 'Hyderabad';


-- =====================================================================
-- PART C | BEGIN and ROLLBACK: a change that can be taken back
-- =====================================================================

-- C1  Start from what you know: the number of students in every
--     city.
--     Expect: 5 rows, 2 columns (Bangalore 2, Chennai 4, Delhi 2,
--     Mumbai 3, Pune 1)
SELECT city, COUNT(*) AS how_many
FROM students
GROUP BY city
ORDER BY city;

-- C2  BEGIN opens a transaction. What is changed from here on is
--     not final yet.
--     Expect: Messages: BEGIN
BEGIN;

-- C3  TRAP. One student was to move to Chennai, and the WHERE was
--     forgotten. An UPDATE that has no WHERE spares no row.
--     Expect: Messages: UPDATE 12
UPDATE students SET city = 'Chennai';

-- C4  All twelve students live in Chennai now.
--     Expect: 1 row, 2 columns (Chennai 12)
SELECT city, COUNT(*) AS how_many
FROM students
GROUP BY city
ORDER BY city;

-- C5  ROLLBACK takes back everything that was changed since BEGIN,
--     and the transaction is over.
--     Expect: Messages: ROLLBACK
ROLLBACK;

-- C6  The five cities are back, as if C3 had never been run.
--     Expect: 5 rows, 2 columns (the answer of C1)
SELECT city, COUNT(*) AS how_many
FROM students
GROUP BY city
ORDER BY city;


-- =====================================================================
-- PART D | BEGIN and COMMIT: a move of seats in two steps
-- =====================================================================

-- D1  Excel is to grow by five seats at the cost of Python. That
--     takes two changes, one for each course. First a look at
--     the two rows.
--     Expect: 2 rows, 2 columns (Python 30, Excel 15)
SELECT course_name, seats FROM courses
WHERE course_id IN (2, 4)
ORDER BY course_id;

-- D2  Expect: Messages: BEGIN
BEGIN;

-- D3  The first half: Python gives five seats away.
--     Expect: Messages: UPDATE 1
UPDATE courses SET seats = seats - 5
WHERE course_id = 2;

-- D4  The second half: Excel receives them.
--     Expect: Messages: UPDATE 1
UPDATE courses SET seats = seats + 5
WHERE course_id = 4;

-- D5  Inside the transaction both changes can be seen already.
--     Expect: 2 rows, 2 columns (Python 25, Excel 20)
SELECT course_name, seats FROM courses
WHERE course_id IN (2, 4)
ORDER BY course_id;

-- D6  COMMIT ends the transaction, and D3 and D4 take effect
--     together.
--     Expect: Messages: COMMIT
COMMIT;

-- D7  After COMMIT nothing is left that could be taken back. This
--     ROLLBACK is accepted, with the remark that there is no
--     transaction in progress, and it changes nothing.
--     Expect: Messages: ROLLBACK
ROLLBACK;

-- D8  Expect: 2 rows, 2 columns (Python 25, Excel 20)
SELECT course_name, seats FROM courses
WHERE course_id IN (2, 4)
ORDER BY course_id;


-- =====================================================================
-- PART E | An error inside a transaction: all or nothing
-- =====================================================================

-- E1  The five courses have 130 seats between them. Moving seats
--     from one course to another must leave that figure alone.
--     Expect: 1 row, 1 column (130)
SELECT SUM(seats) AS all_seats FROM courses;

-- E2  The plan: Statistics grows by thirty seats, and Tableau
--     shrinks by as many.
--     Expect: Messages: BEGIN
BEGIN;

-- E3  The first half: Statistics receives thirty seats.
--     Expect: Messages: UPDATE 1
UPDATE courses SET seats = seats + 30
WHERE course_id = 3;

-- E4  Half the work is done, and the figure is wrong by thirty.
--     Expect: 1 row, 1 column (160)
SELECT SUM(seats) AS all_seats FROM courses;

-- E5  MEANT TO FAIL. The second half: thirty seats are asked of
--     Tableau, which owns twenty. The CHECK of class 4 refuses a
--     course with fewer than one seat.
--     Expect: ERROR: new row for relation "courses" violates check
--     constraint "courses_seats_check"
UPDATE courses SET seats = seats - 30
WHERE course_id = 5;

-- E6  MEANT TO FAIL. After an error a transaction accepts nothing
--     more, not even a SELECT. It waits for its end.
--     Expect: ERROR: current transaction is aborted, commands ignored
--     until end of transaction block
SELECT SUM(seats) AS all_seats FROM courses;

-- E7  The end: ROLLBACK. The thirty seats that Statistics received
--     in E3 are taken back as well.
--     Expect: Messages: ROLLBACK
ROLLBACK;

-- E8  All or nothing: here it is nothing, and the figure is right
--     again.
--     Expect: 1 row, 1 column (130)
SELECT SUM(seats) AS all_seats FROM courses;


-- =====================================================================
-- PART O | OPTIONAL — only if you have time
-- =====================================================================

-- O1  DELETE without a WHERE empties a table. Inside a transaction
--     this can be tried without danger. O1 to O5 belong together.
--     Expect: Messages: BEGIN
BEGIN;

-- O2  Expect: Messages: DELETE 6
DELETE FROM trainers;

-- O3  Expect: 1 row, 1 column (0)
SELECT COUNT(*) AS trainers_left FROM trainers;

-- O4  Expect: Messages: ROLLBACK
ROLLBACK;

-- O5  Expect: 1 row, 1 column (6)
SELECT COUNT(*) AS trainers_left FROM trainers;

-- O6  O6 to O8 belong together: a COMMIT after an error.
--     Expect: Messages: BEGIN
BEGIN;

-- O7  MEANT TO FAIL. A course cannot have 0 seats.
--     Expect: ERROR: new row for relation "courses" violates check
--     constraint "courses_seats_check"
UPDATE courses SET seats = 0
WHERE course_id = 1;

-- O8  COMMIT cannot make a failed transaction final. PostgreSQL
--     ends it and answers with the word ROLLBACK.
--     Expect: Messages: ROLLBACK
COMMIT;

-- O9  O9 to O13 belong together: a new row that is taken back.
--     INSERT is provisional inside a transaction, like UPDATE and
--     DELETE.
--     Expect: Messages: BEGIN
BEGIN;

-- O10 Expect: Messages: INSERT 0 1
INSERT INTO branches (branch_id, city)
VALUES (5, 'Kochi');

-- O11 Expect: 1 row, 1 column (Kochi)
SELECT city FROM branches
WHERE branch_id = 5;

-- O12 Expect: Messages: ROLLBACK
ROLLBACK;

-- O13 Expect: 0 rows, 1 column
SELECT city FROM branches
WHERE branch_id = 5;


-- =====================================================================
-- PRACTICE | Answers for the task list at the end of the notes
-- =====================================================================
-- Try each task yourself before you read its answer here.
-- Tasks 1, 2 and 14 need no query; their answers are in the notes.
-- An answer may consist of several statements. Run them one by one,
-- in the order given, and run each of them once.

-- P3  Expect: Messages: UPDATE 1
UPDATE students SET city = 'Pune'
WHERE student_id = 5;

--     Expect: 1 row, 2 columns (Sara, Pune)
SELECT student_name, city FROM students
WHERE student_id = 5;

-- P4  Expect: Messages: UPDATE 3
UPDATE courses SET seats = seats + 5
WHERE is_online;

--     Expect: 3 rows, 2 columns (Databases 30, Statistics 45,
--     Tableau 25)
SELECT course_name, seats FROM courses
WHERE is_online
ORDER BY course_id;

-- P5  Expect: Messages: DELETE 1
DELETE FROM enrollments
WHERE enrollment_id = 3;

--     One enrollment for Python is left, that of Anu.
--     Expect: 1 row, 1 column (1)
SELECT COUNT(*) AS python_enrollments FROM enrollments
WHERE course_id = 2;

-- P6  No student lives in Kolkata.
--     Expect: Messages: UPDATE 0
UPDATE students SET marks = 0
WHERE city = 'Kolkata';

-- P7  Expect: Messages: BEGIN
BEGIN;

--     Expect: Messages: UPDATE 5
UPDATE courses SET fee = 0;

--     Expect: 1 row, 1 column (5)
SELECT COUNT(*) AS free_courses FROM courses
WHERE fee = 0;

--     Expect: Messages: ROLLBACK
ROLLBACK;

--     Expect: 1 row, 1 column (0)
SELECT COUNT(*) AS free_courses FROM courses
WHERE fee = 0;

-- P8  Expect: Messages: BEGIN
BEGIN;

--     Usha and Imran have no course.
--     Expect: Messages: DELETE 2
DELETE FROM trainers
WHERE course_id IS NULL;

--     Expect: 1 row, 1 column (4)
SELECT COUNT(*) AS trainers_left FROM trainers;

--     Expect: Messages: ROLLBACK
ROLLBACK;

--     Expect: 1 row, 1 column (6)
SELECT COUNT(*) AS trainers_left FROM trainers;

-- P9  Expect: Messages: BEGIN
BEGIN;

--     Expect: Messages: DELETE 1
DELETE FROM enrollments
WHERE enrollment_id = 1;

--     Expect: Messages: INSERT 0 1
INSERT INTO enrollments (enrollment_id, student_id, course_id, enrolled_on)
VALUES (6, 3, 1, '2026-12-28');

--     Expect: Messages: COMMIT
COMMIT;

--     Of Anu and Meena, only Meena is in Databases now.
--     Expect: 1 row, 1 column (3)
SELECT student_id FROM enrollments
WHERE course_id = 1 AND student_id IN (1, 3);

-- P10 Expect: Messages: BEGIN
BEGIN;

--     Expect: Messages: UPDATE 1
UPDATE courses SET seats = seats + 40
WHERE course_id = 1;

--     MEANT TO FAIL. Tableau has 25 seats since P4 and cannot give
--     40.
--     Expect: ERROR: new row for relation "courses" violates check
--     constraint "courses_seats_check"
UPDATE courses SET seats = seats - 40
WHERE course_id = 5;

--     Expect: Messages: ROLLBACK
ROLLBACK;

--     The 130 seats of the setup and the 15 that P4 added.
--     Expect: 1 row, 1 column (145)
SELECT SUM(seats) AS all_seats FROM courses;

-- P11 Expect: Messages: BEGIN
BEGIN;

--     MEANT TO FAIL. A student must be 16 or older.
--     Expect: ERROR: new row for relation "students" violates check
--     constraint "students_age_check"
UPDATE students SET age = 15
WHERE student_id = 12;

--     A failed transaction cannot be made final. The answer to
--     COMMIT is the word ROLLBACK.
--     Expect: Messages: ROLLBACK
COMMIT;

-- P12 Expect: Messages: BEGIN
BEGIN;

--     Harish and Usha get Lakshmi as their mentor.
--     Expect: Messages: UPDATE 2
UPDATE trainers SET mentor_id = 1
WHERE mentor_id = 2;

--     Now no row refers to Farhan, and he can be removed.
--     Expect: Messages: DELETE 1
DELETE FROM trainers
WHERE trainer_id = 2;

--     Expect: Messages: COMMIT
COMMIT;

--     Expect: 5 rows, 2 columns (Lakshmi empty, Geetha 1, Harish 1,
--     Usha 1, Imran 3)
SELECT trainer_name, mentor_id FROM trainers
ORDER BY trainer_id;

-- P13 Expect: Messages: BEGIN
BEGIN;

--     Expect: Messages: INSERT 0 1
INSERT INTO students (student_id, student_name, city, age, marks, joined_on)
VALUES (13, 'Tara', 'Pune', 20, 65, '2026-12-28');

--     Expect: 1 row, 1 column (13)
SELECT COUNT(*) AS all_students FROM students;

--     Expect: Messages: ROLLBACK
ROLLBACK;

--     Expect: 1 row, 1 column (12)
SELECT COUNT(*) AS all_students FROM students;

-- P15 Expect: Messages: BEGIN
BEGIN;

--     Expect: Messages: UPDATE 2
UPDATE courses SET fee = fee * 1.10
WHERE NOT is_online;

--     Expect: 2 rows, 2 columns (Python 6600.55, Excel 2750.00)
SELECT course_name, fee FROM courses
WHERE NOT is_online
ORDER BY course_id;

--     Expect: Messages: COMMIT
COMMIT;
