-- =====================================================================
--  SQL CLASS 10  |  Cross Join, Set Operations
--  The statements from class, in order, each with what to expect.
--  Curriculum class 10: two ways of putting tables together that
--  need no ON line. CROSS JOIN pairs every row of one table with
--  every row of another. UNION, INTERSECT and EXCEPT make one list
--  out of the answers of two SELECTs.
-- =====================================================================
--  HOW TO USE THIS FILE
--  1. Run class10_setup.sql first (students: 12 rows, courses: 5,
--     enrollments: 5, trainers: 6, and the new table branches: 4).
--  2. Open this file in the Query Tool (folder icon -> Open File).
--  3. Select ONE statement with the mouse and press F5.
--  4. Compare what you see with the "Expect" line above it.
--
--  NOTHING IN THIS FILE CHANGES A TABLE. Every statement is a SELECT,
--  so you can run them in any order and as often as you like.
--
--  TWO STATEMENTS IN PARTS A TO E ARE MEANT TO FAIL: D1 and D3. The
--  statement after D1 shows the way that works.
--
--  ONE STATEMENT IS MARKED TRAP: B1. It runs without any error and
--  returns twelve times as many lines as it should. B2 puts it
--  right.
--
--  From Part C on, a statement consists of two SELECTs with a word
--  such as UNION on a line between them. That is ONE statement, with
--  ONE semicolon at its very end. Select all its lines before F5.
--
--  SHORT ON TIME? The core is Parts A to E. Part O is optional. After
--  it come the answers to the practice tasks in the notes.
-- =====================================================================


-- =====================================================================
-- PART A | CROSS JOIN: every row with every row
-- =====================================================================

-- A1  The new table: the cities in which the institute has classrooms
--     of its own. It has no column that refers to another table.
--     Expect: 4 rows, 2 columns
SELECT * FROM branches;

-- A2  CROSS JOIN puts every row of the first table next to every row
--     of the second. There is no ON line, because nothing has to
--     fit. Each of the 5 courses appears with all 4 branches.
--     Expect: 20 rows, 2 columns (every course four times: with
--     Chennai, Mumbai, Delhi and Hyderabad)
SELECT c.course_name, b.city
FROM courses AS c
CROSS JOIN branches AS b
ORDER BY c.course_id, b.branch_id;

-- A3  Upgrade: WHERE can be used on a cross join as on any join.
--     Two courses are held in a classroom, Python and Excel. Those
--     are the ones that need a branch.
--     Expect: 8 rows, 2 columns (Python with the four cities, then
--     Excel with the four cities)
SELECT c.course_name, b.city
FROM courses AS c
CROSS JOIN branches AS b
WHERE NOT c.is_online
ORDER BY c.course_id, b.branch_id;

-- A4  TRY IT YOURSELF: how many pairs of a student and a course can
--     be formed at all? Let COUNT (class 6) do the counting.
--     Expect: 1 row, 1 column (60)
SELECT COUNT(*) AS possible_pairs
FROM students AS s
CROSS JOIN courses AS c;


-- =====================================================================
-- PART B | A join with far too many lines
-- =====================================================================

-- B1  TRAP. Wanted: the five enrollments with the names of their
--     students, as in class 8. A slip has got into the ON line:
--     the letter s is on both sides. A column is always equal to
--     itself, so the condition holds for every pair of rows, and
--     the join returns all of them: each of the 12 students beside
--     each of the 5 enrollments.
--     Expect: 60 rows, 2 columns (every student five times, with the
--     course_id 1, 2, 2, 3 and 1)
SELECT s.student_name, e.course_id
FROM students AS s
JOIN enrollments AS e ON s.student_id = s.student_id
ORDER BY s.student_id, e.enrollment_id;

-- B2  Put right: e on the right-hand side. A pair is now kept only
--     when the two numbers are equal.
--     Expect: 5 rows, 2 columns (Anu 1, Anu 2, Rahul 2, Sara 3,
--     Ravi 1)
SELECT s.student_name, e.course_id
FROM students AS s
JOIN enrollments AS e ON s.student_id = e.student_id
ORDER BY s.student_id, e.enrollment_id;


-- =====================================================================
-- PART C | UNION ALL and UNION: one answer under another
-- =====================================================================

-- C1  Start from what you know: one column of one table. There is a
--     line for every student, so a city can be there several times.
--     Expect: 12 rows, 1 column
SELECT city FROM students;

-- C2  UNION ALL places the answer of a second SELECT below the
--     answer of the first. Nothing is compared and nothing is
--     taken out, so the list has 12 + 4 lines.
--     Expect: 16 rows, 1 column
SELECT city FROM students
UNION ALL
SELECT city FROM branches;

-- C3  Upgrade: UNION without ALL. Each value is kept once, however
--     often it occurred and in whichever of the two lists. ORDER BY
--     is written last of all and sorts the whole list.
--     Expect: 6 rows, 1 column (Bangalore, Chennai, Delhi, Hyderabad,
--     Mumbai, Pune)
SELECT city FROM students
UNION
SELECT city FROM branches
ORDER BY city;

-- C4  TRY IT YOURSELF: one list of everybody at the institute, the
--     names of the students and the names of the trainers. The two
--     columns are called differently. The answer takes its heading
--     from the first SELECT.
--     Expect: 18 rows, 1 column (the heading is student_name)
SELECT student_name FROM students
UNION ALL
SELECT trainer_name FROM trainers;


-- =====================================================================
-- PART D | What the two SELECTs must have in common
-- =====================================================================

-- D1  MEANT TO FAIL. The students are to bring their city along. The
--     first SELECT now has two columns, and the second still has
--     one. Lists of different width cannot be placed under each
--     other.
--     Expect: ERROR: each UNION query must have the same number of
--     columns
SELECT student_name, city FROM students
UNION ALL
SELECT trainer_name FROM trainers;

-- D2  The way that works: two columns in both SELECTs. The second
--     column is a fixed word that says which list a line comes from.
--     The names of the columns are set by the first SELECT and
--     nowhere else, and ORDER BY sorts by one of them.
--     Expect: 18 rows, 2 columns (Anu, student first; Vikram, student
--     last; the six trainers in between, by name)
SELECT student_name AS person, 'student' AS role FROM students
UNION ALL
SELECT trainer_name, 'trainer' FROM trainers
ORDER BY person;

-- D3  MEANT TO FAIL. One column in each SELECT, but text in the
--     first and a whole number in the second. A column has one type
--     (class 3), also when it is put together from two lists.
--     Expect: ERROR: UNION types character varying and integer cannot
--     be matched
SELECT student_name FROM students
UNION ALL
SELECT trainer_id FROM trainers;


-- =====================================================================
-- PART E | INTERSECT and EXCEPT
-- =====================================================================

-- E1  INTERSECT keeps the values that occur in both lists, each of
--     them once: the cities in which students live and the institute
--     has a branch.
--     Expect: 3 rows, 1 column (Chennai, Delhi, Mumbai)
SELECT city FROM students
INTERSECT
SELECT city FROM branches
ORDER BY city;

-- E2  EXCEPT keeps the values of the first list that do not occur in
--     the second: cities with students and without a branch.
--     Expect: 2 rows, 1 column (Bangalore and Pune)
SELECT city FROM students
EXCEPT
SELECT city FROM branches
ORDER BY city;

-- E3  The two SELECTs of E2 in the other order. With EXCEPT the
--     order decides the answer. Now it is the branch in whose city
--     no student lives.
--     Expect: 1 row, 1 column (Hyderabad)
SELECT city FROM branches
EXCEPT
SELECT city FROM students;

-- E4  TRY IT YOURSELF: the numbers of the students who have no
--     enrollment. Class 9 found them with LEFT JOIN and IS NULL.
--     EXCEPT gets there with two short SELECTs.
--     Expect: 8 rows, 1 column (3, 4, 6, 7, 9, 10, 11 and 12)
SELECT student_id FROM students
EXCEPT
SELECT student_id FROM enrollments
ORDER BY student_id;


-- =====================================================================
-- PART O | OPTIONAL — only if you have time
-- =====================================================================

-- O1  Text put together (class 7) from the two tables of a cross
--     join.
--     Expect: 8 rows, 1 column (Python in Chennai ... Excel in
--     Hyderabad)
SELECT c.course_name || ' in ' || b.city AS offer
FROM courses AS c
CROSS JOIN branches AS b
WHERE NOT c.is_online
ORDER BY c.course_id, b.branch_id;

-- O2  An older way to write a cross join: both tables after FROM,
--     with a comma between them. If the WHERE that should connect
--     the two tables is forgotten in this form, the answer is a
--     cross join, and no error is reported.
--     Expect: 20 rows, 2 columns (the answer of A2)
SELECT c.course_name, b.city
FROM courses AS c, branches AS b
ORDER BY c.course_id, b.branch_id;

-- O3  A SELECT without FROM (class 7) can be one of the two lists.
--     Here a city typed in by hand joins the cities of the branches.
--     Expect: 5 rows, 1 column (Chennai, Delhi, Hyderabad, Kochi,
--     Mumbai)
SELECT city FROM branches
UNION
SELECT 'Kochi'
ORDER BY city;

-- O4  The lines of a table and a line with their total in a single
--     answer. The total is the largest figure, so ORDER BY puts it
--     at the bottom.
--     Expect: 6 rows, 2 columns (Excel 2500.00 first, All courses
--     22200.49 last)
SELECT course_name, fee FROM courses
UNION ALL
SELECT 'All courses', SUM(fee) FROM courses
ORDER BY fee;

-- O5  Either list may come from a longer SELECT, a join included:
--     all names, except the names of the students who have an
--     enrollment.
--     Expect: 8 rows, 1 column (Arjun, Deepa, John, Kavya, Meena,
--     Nisha, Priya, Vikram)
SELECT student_name FROM students
EXCEPT
SELECT s.student_name
FROM students AS s
JOIN enrollments AS e ON s.student_id = e.student_id
ORDER BY student_name;

-- O6  INTERSECT returns each value once. Anu has two enrollments,
--     and her number is in the answer a single time.
--     Expect: 4 rows, 1 column (1, 2, 5 and 8)
SELECT student_id FROM students
INTERSECT
SELECT student_id FROM enrollments
ORDER BY student_id;

-- O7  A list placed under itself with UNION: each city is left
--     once. DISTINCT (class 2) gives the same answer.
--     Expect: 5 rows, 1 column (Bangalore, Chennai, Delhi, Mumbai,
--     Pune)
SELECT city FROM students
UNION
SELECT city FROM students
ORDER BY city;


-- =====================================================================
-- PRACTICE | Answers for the task list at the end of the notes
-- =====================================================================
-- Try each task yourself before you read its answer here.
-- Tasks 1, 2 and 14 need no query; their answers are in the notes.

-- P3  Expect: 8 rows, 2 columns (Usha with the four cities, then
--     Imran with the four cities)
SELECT t.trainer_name, b.city
FROM trainers AS t
CROSS JOIN branches AS b
WHERE t.course_id IS NULL
ORDER BY t.trainer_id, b.branch_id;

-- P4  Expect: 12 rows, 1 column (Databases (Chennai) ... Tableau
--     (Hyderabad))
SELECT c.course_name || ' (' || b.city || ')' AS offer
FROM courses AS c
CROSS JOIN branches AS b
WHERE c.is_online
ORDER BY c.course_id, b.branch_id;

-- P5  The statement in the task compares c.course_id with itself
--     and returns 30 lines, every course beside every trainer. This
--     is the corrected form.
--     Expect: 4 rows, 2 columns (Databases Lakshmi, Python Farhan,
--     Statistics Geetha, Excel Harish)
SELECT c.course_name, t.trainer_name
FROM courses AS c
JOIN trainers AS t ON c.course_id = t.course_id
ORDER BY c.course_id;

-- P6  Expect: 17 rows, 2 columns (12 lines student joined, from
--     2026-11-02 to 2026-12-10, then 5 lines course starts, from
--     2027-01-11 to 2027-03-01)
SELECT joined_on AS day, 'student joined' AS event FROM students
UNION ALL
SELECT starts_on, 'course starts' FROM courses
ORDER BY day;

-- P7  The two empty cells of trainers count as one and the same
--     value. With UNION ALL there would be 11 lines.
--     Expect: 5 rows, 1 column (1, 2, 3, 4 and an empty cell)
SELECT course_id FROM enrollments
UNION
SELECT course_id FROM trainers
ORDER BY course_id;

-- P8  Expect: 5 rows, 2 columns (Imran trainer, Nisha student, Rahul
--     student, Sara student, Usha trainer)
SELECT student_name AS person, 'student' AS role FROM students
WHERE city = 'Mumbai'
UNION ALL
SELECT trainer_name, 'trainer' FROM trainers
WHERE course_id IS NULL
ORDER BY person;

-- P9  Expect: 3 rows, 1 column (1, 2 and 3)
SELECT course_id FROM enrollments
INTERSECT
SELECT course_id FROM trainers
ORDER BY course_id;

-- P10 Expect: 2 rows, 1 column (4 and 5)
SELECT course_id FROM courses
EXCEPT
SELECT course_id FROM enrollments
ORDER BY course_id;

-- P11 No single row of enrollments has course_id 1 and course_id 2
--     at once, so a WHERE with AND finds nothing. INTERSECT compares
--     two lists of students.
--     Expect: 1 row, 1 column (1, which is Anu)
SELECT student_id FROM enrollments WHERE course_id = 1
INTERSECT
SELECT student_id FROM enrollments WHERE course_id = 2;

-- P12 Expect: 1 row, 1 column (8, which is Ravi)
SELECT student_id FROM enrollments WHERE course_id = 1
EXCEPT
SELECT student_id FROM enrollments WHERE course_id = 2;

-- P13 Expect: 1 row, 1 column (Hyderabad)
SELECT b.city
FROM branches AS b
LEFT JOIN students AS s ON b.city = s.city
WHERE s.student_id IS NULL;

-- P15 Expect: 3 rows, 2 columns (students 12, trainers 6, courses 5)
SELECT 'students' AS what, COUNT(*) AS how_many FROM students
UNION ALL
SELECT 'trainers', COUNT(*) FROM trainers
UNION ALL
SELECT 'courses', COUNT(*) FROM courses
ORDER BY how_many DESC;
