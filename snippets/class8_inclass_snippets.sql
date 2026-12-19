-- =====================================================================
--  SQL CLASS 8  |  Joins - Part 1 (Foundations)
--  The statements from class, in order, each with what to expect.
--  Curriculum class 8: answers that are put together from two or
--  three tables. JOIN names the next table, and ON says which rows
--  of the two tables belong together.
-- =====================================================================
--  HOW TO USE THIS FILE
--  1. Run class8_setup.sql first (students: 12 rows, courses: 5 rows,
--     enrollments: 5 rows). The tables are those of classes 5 to 7.
--  2. Open this file in the Query Tool (folder icon -> Open File).
--  3. Select ONE statement with the mouse and press F5.
--  4. Compare what you see with the "Expect" line above it.
--
--  NOTHING IN THIS FILE CHANGES A TABLE. Every statement is a SELECT,
--  so you can run them in any order and as often as you like.
--
--  ONE STATEMENT IN PARTS A TO F IS MEANT TO FAIL: B3. The statement
--  after it shows the way that works.
--
--  ONE STATEMENT IS MARKED TRAP: C2. It runs without any error and
--  puts a wrong name next to four of the five enrollments. C3 is
--  the correct form.
--
--  Almost every statement is written on several lines. Select all
--  of them, from SELECT down to the semicolon, before F5.
--
--  SHORT ON TIME? The core is Parts A to F. Part O is optional. After
--  it come the answers to the practice tasks in the notes.
-- =====================================================================


-- =====================================================================
-- PART A | Two tables, one question
-- =====================================================================

-- A1  The enrollments table records who has joined which course, in
--     numbers only. Student 1 has joined course 1 and course 2. The
--     name of student 1 is not in this table, and neither is the
--     name of course 2.
--     Expect: 5 rows, 4 columns
SELECT * FROM enrollments;

-- A2  The name is stored in students, once. Up to now it took a
--     second query to fetch it, with the number typed in by hand.
--     Expect: 1 row, 3 columns (1, Anu, Chennai)
SELECT student_id, student_name, city FROM students
WHERE student_id = 1;


-- =====================================================================
-- PART B | JOIN and ON: two tables in one answer
-- =====================================================================

-- B1  JOIN adds a second table to the FROM line. ON gives the rule
--     for pairing: a row of enrollments goes with the row of
--     students that carries the same student_id. Each enrollment
--     now has the complete row of its student to the right of it.
--     Expect: 5 rows, 10 columns (4 from enrollments, then 6 from
--     students; student_id is there twice)
SELECT * FROM enrollments
JOIN students ON enrollments.student_id = students.student_id;

-- B2  Upgrade: a column list in place of the star. The columns may
--     come from either table.
--     Expect: 5 rows, 4 columns (Anu twice, then Rahul, Sara, Ravi)
SELECT enrollment_id, student_name, city, enrolled_on FROM enrollments
JOIN students ON enrollments.student_id = students.student_id;

-- B3  MEANT TO FAIL. student_id is asked for as well. Both tables
--     have a column of that name, and PostgreSQL will not pick one
--     of the two for you.
--     Expect: ERROR: column reference "student_id" is ambiguous
SELECT enrollment_id, student_id, student_name FROM enrollments
JOIN students ON enrollments.student_id = students.student_id;

-- B4  The way that works: put the name of the table and a dot in
--     front of the column.
--     Expect: 5 rows, 3 columns (student_id 1, 1, 2, 5 and 8)
SELECT enrollment_id, students.student_id, student_name FROM enrollments
JOIN students ON enrollments.student_id = students.student_id;

-- B5  Upgrade: a short name for each table, given with AS. From
--     there on the short name stands for the table in the whole
--     statement. With a short name in front of every column, a
--     reader can see at once which table a column belongs to.
--     Expect: 5 rows, 4 columns (the answer of B2)
SELECT e.enrollment_id, s.student_name, s.city, e.enrolled_on
FROM enrollments AS e
JOIN students AS s ON e.student_id = s.student_id;

-- B6  TRY IT YOURSELF: the same for the courses. Show each
--     enrollment with the name and the fee of its course. The
--     column that the two tables share is course_id.
--     Expect: 5 rows, 4 columns (Databases, Python, Python,
--     Statistics, Databases)
SELECT e.enrollment_id, c.course_name, c.fee, e.enrolled_on
FROM enrollments AS e
JOIN courses AS c ON e.course_id = c.course_id;


-- =====================================================================
-- PART C | Which rows a join returns
-- =====================================================================

-- C1  INNER JOIN is the full name of JOIN. Here students stands
--     first. That table has 12 rows, and the answer has 5. The
--     answer holds one row for every pair that satisfies the ON
--     line. Anu belongs to two enrollments, so she is there twice.
--     Eight students belong to none and are missing.
--     Expect: 5 rows, 3 columns (Anu with course 1, Anu with course
--     2, Rahul with 2, Sara with 3, Ravi with 1)
SELECT s.student_id, s.student_name, e.course_id
FROM students AS s
INNER JOIN enrollments AS e ON s.student_id = e.student_id;

-- C2  TRAP. The ON line compares the wrong pair of columns: the
--     number of the enrollment with the number of the student. Both
--     are whole numbers, so PostgreSQL has no objection. Look at
--     enrollment 2: its student_id is 1, yet Rahul is named.
--     Expect: 5 rows, 3 columns (Anu, Rahul, Meena, John, Sara: four
--     of the five names are wrong)
SELECT e.enrollment_id, e.student_id, s.student_name
FROM enrollments AS e
INNER JOIN students AS s ON e.enrollment_id = s.student_id;

-- C3  Put right: the two columns in the ON line must stand for the
--     same thing. Here each of them is the number of a student.
--     Expect: 5 rows, 3 columns (Anu, Anu, Rahul, Sara, Ravi)
SELECT e.enrollment_id, e.student_id, s.student_name
FROM enrollments AS e
INNER JOIN students AS s ON e.student_id = s.student_id;


-- =====================================================================
-- PART D | Three tables
-- =====================================================================

-- D1  A second JOIN brings in a third table and has an ON line of
--     its own. enrollments is the table in the middle: it holds a
--     number for the student and a number for the course. The
--     answer has no numbers left in it, only names.
--     Expect: 5 rows, 2 columns (Anu Databases, Anu Python, Rahul
--     Python, Sara Statistics, Ravi Databases)
SELECT s.student_name, c.course_name
FROM enrollments AS e
JOIN students AS s ON e.student_id = s.student_id
JOIN courses AS c ON e.course_id = c.course_id;

-- D2  Upgrade: columns from all three tables, and an ORDER BY at
--     the end, as in any other SELECT.
--     Expect: 5 rows, 5 columns (Anu Databases first, Sara
--     Statistics last)
SELECT s.student_name, s.city, c.course_name, c.fee, e.enrolled_on
FROM enrollments AS e
JOIN students AS s ON e.student_id = s.student_id
JOIN courses AS c ON e.course_id = c.course_id
ORDER BY s.student_name, c.course_name;

-- D3  TRY IT YOURSELF: who starts when? The student, the course and
--     the day the course begins, earliest course first. Students of
--     the same course in the order of their names.
--     Expect: 5 rows, 3 columns (Anu and Ravi on 2027-01-11, Anu and
--     Rahul on 2027-01-18, Sara on 2027-01-28)
SELECT s.student_name, c.course_name, c.starts_on
FROM enrollments AS e
JOIN students AS s ON e.student_id = s.student_id
JOIN courses AS c ON e.course_id = c.course_id
ORDER BY c.starts_on, s.student_name;


-- =====================================================================
-- PART E | A join with WHERE and GROUP BY
-- =====================================================================

-- E1  WHERE is written below the last ON line. It can test a column
--     of any of the joined tables. Who has joined Python?
--     Expect: 2 rows, 2 columns (Anu and Rahul)
SELECT s.student_name, c.course_name
FROM enrollments AS e
JOIN students AS s ON e.student_id = s.student_id
JOIN courses AS c ON e.course_id = c.course_id
WHERE c.course_name = 'Python';

-- E2  GROUP BY (class 6) forms its groups out of the joined rows.
--     In class 6 the enrollments could only be counted by
--     course_id. Now each count stands beside the name of its
--     course. Two courses are absent from the answer, Excel and
--     Tableau. There is no enrollment for either.
--     Expect: 3 rows, 2 columns (Databases 2, Python 2, Statistics 1)
SELECT c.course_name, COUNT(*) AS enrolled
FROM enrollments AS e
JOIN courses AS c ON e.course_id = c.course_id
GROUP BY c.course_name
ORDER BY enrolled DESC, c.course_name;

-- E3  Upgrade: three tables and two figures. For every student who
--     has joined something: the number of courses, and what the
--     fees of those courses add up to.
--     Expect: 4 rows, 3 columns (Anu 2 and 10500.50, Rahul 1 and
--     6000.50, Ravi 1 and 4500.00, Sara 1 and 3999.99)
SELECT s.student_name, COUNT(*) AS courses_taken, SUM(c.fee) AS total_fee
FROM enrollments AS e
JOIN students AS s ON e.student_id = s.student_id
JOIN courses AS c ON e.course_id = c.course_id
GROUP BY s.student_name
ORDER BY total_fee DESC;

-- E4  TRY IT YOURSELF: the students from Mumbai and the courses
--     they have joined. The city is a column of students.
--     Expect: 2 rows, 3 columns (Rahul with Python, Sara with
--     Statistics)
SELECT s.student_name, s.city, c.course_name
FROM enrollments AS e
JOIN students AS s ON e.student_id = s.student_id
JOIN courses AS c ON e.course_id = c.course_id
WHERE s.city = 'Mumbai';


-- =====================================================================
-- PART F | LEFT JOIN: a first look
-- =====================================================================

-- F1  C1 lost eight students. LEFT JOIN keeps every row of the
--     table on the left, the one written before the word JOIN. A
--     student without an enrollment gets one line, and in that line
--     the columns of enrollments are empty.
--     Expect: 13 rows, 3 columns (Anu twice; a course_id in 5 lines;
--     empty in 8)
SELECT s.student_id, s.student_name, e.course_id
FROM students AS s
LEFT JOIN enrollments AS e ON s.student_id = e.student_id
ORDER BY s.student_id, e.course_id;

-- F2  Upgrade: keep just the lines with the empty cells. IS NULL
--     (class 5) finds them. These are the students who have not
--     joined any course so far.
--     Expect: 8 rows, 2 columns (Meena, John, Arjun, Priya, Kavya,
--     Deepa, Vikram, Nisha)
SELECT s.student_id, s.student_name
FROM students AS s
LEFT JOIN enrollments AS e ON s.student_id = e.student_id
WHERE e.enrollment_id IS NULL
ORDER BY s.student_id;


-- =====================================================================
-- PART O | OPTIONAL — only if you have time
-- =====================================================================

-- O1  A column made of text (class 7) can take its pieces from two
--     tables.
--     Expect: 5 rows, 1 column (Anu takes Databases ... Ravi takes
--     Databases)
SELECT s.student_name || ' takes ' || c.course_name AS line
FROM enrollments AS e
JOIN students AS s ON e.student_id = s.student_id
JOIN courses AS c ON e.course_id = c.course_id
ORDER BY e.enrollment_id;

-- O2  CASE (class 7) on a column of the third table. A column that
--     holds true or false can be the test by itself.
--     Expect: 5 rows, 3 columns (Online 3 times, Classroom twice)
SELECT s.student_name, c.course_name,
       CASE WHEN c.is_online THEN 'Online' ELSE 'Classroom' END AS mode
FROM enrollments AS e
JOIN students AS s ON e.student_id = s.student_id
JOIN courses AS c ON e.course_id = c.course_id;

-- O3  HAVING (class 6) after a join: the courses that two or more
--     students have joined.
--     Expect: 2 rows, 2 columns (Databases 2, Python 2)
SELECT c.course_name, COUNT(*) AS enrolled
FROM enrollments AS e
JOIN courses AS c ON e.course_id = c.course_id
GROUP BY c.course_name
HAVING COUNT(*) >= 2
ORDER BY c.course_name;

-- O4  TRAP. After a join, COUNT(*) counts joined rows. Chennai
--     shows 2, but only one student from Chennai has joined a
--     course: Anu, twice. COUNT(DISTINCT ...) counts the students.
--     Expect: 3 rows, 3 columns (Bangalore 1 and 1, Chennai 2 and 1,
--     Mumbai 2 and 2)
SELECT s.city, COUNT(*) AS enrollments,
       COUNT(DISTINCT s.student_id) AS students
FROM enrollments AS e
JOIN students AS s ON e.student_id = s.student_id
GROUP BY s.city
ORDER BY s.city;

-- O5  USING is a shorter ON for two columns that have the same
--     name. The shared column is then in the answer only once, and
--     it needs no table name in front.
--     Expect: 5 rows, 3 columns (the answer of B4)
SELECT enrollment_id, student_id, student_name
FROM enrollments
JOIN students USING (student_id);

-- O6  An older way to write the same join, still found in many
--     existing queries: both tables after FROM with a comma between
--     them, and the pairing rule in WHERE.
--     Expect: 5 rows, 2 columns (Anu, Anu, Rahul, Sara, Ravi)
SELECT e.enrollment_id, s.student_name
FROM enrollments AS e, students AS s
WHERE e.student_id = s.student_id;

-- O7  LEFT JOIN with courses on the left: every course, and how
--     many students have joined it. COUNT with a column of
--     enrollments in the brackets gives 0 where no enrollment was
--     found, because it counts values (class 6).
--     Expect: 5 rows, 2 columns (Databases 2, Python 2, Statistics 1,
--     Excel 0, Tableau 0)
SELECT c.course_name, COUNT(e.enrollment_id) AS enrolled
FROM courses AS c
LEFT JOIN enrollments AS e ON c.course_id = e.course_id
GROUP BY c.course_name
ORDER BY enrolled DESC, c.course_name;

-- O8  RIGHT JOIN keeps every row of the table on the right, the one
--     written after the word JOIN. The two courses that nobody has
--     joined get a line with an empty enrollment_id.
--     Expect: 7 rows, 2 columns (Excel and Tableau at the end, each
--     with an empty cell)
SELECT c.course_name, e.enrollment_id
FROM enrollments AS e
RIGHT JOIN courses AS c ON e.course_id = c.course_id
ORDER BY c.course_id, e.enrollment_id;


-- =====================================================================
-- PRACTICE | Answers for the task list at the end of the notes
-- =====================================================================
-- Try each task yourself before you read its answer here.
-- Tasks 1, 2 and 14 need no query; their answers are in the notes.

-- P3  Expect: 5 rows, 3 columns (Anu 19 twice, Rahul 21, Sara 19,
--     Ravi 21)
SELECT e.enrollment_id, s.student_name, s.age
FROM enrollments AS e
JOIN students AS s ON e.student_id = s.student_id;

-- P4  Expect: 5 rows, 3 columns (Databases 25, Python 30, Python 30,
--     Statistics 40, Databases 25)
SELECT e.enrollment_id, c.course_name, c.seats
FROM enrollments AS e
JOIN courses AS c ON e.course_id = c.course_id;

-- P5  Expect: 5 rows, 3 columns (Anu and Rahul with Python at
--     6000.50, Anu and Ravi with Databases at 4500.00, Sara with
--     Statistics at 3999.99)
SELECT s.student_name, c.course_name, c.fee
FROM enrollments AS e
JOIN students AS s ON e.student_id = s.student_id
JOIN courses AS c ON e.course_id = c.course_id
ORDER BY c.fee DESC, s.student_name;

-- P6  The date tested here is enrolled_on, a column of enrollments.
--     Expect: 2 rows, 3 columns (Sara on 2026-12-05, Ravi on
--     2026-12-08)
SELECT s.student_name, c.course_name, e.enrolled_on
FROM enrollments AS e
JOIN students AS s ON e.student_id = s.student_id
JOIN courses AS c ON e.course_id = c.course_id
WHERE e.enrolled_on >= '2026-12-05'
ORDER BY e.enrolled_on;

-- P7  Expect: 3 rows, 3 columns (Anu and Ravi with Databases, Sara
--     with Statistics)
SELECT s.student_name, c.course_name, c.fee
FROM enrollments AS e
JOIN students AS s ON e.student_id = s.student_id
JOIN courses AS c ON e.course_id = c.course_id
WHERE c.fee < 5000
ORDER BY s.student_name;

-- P8  Expect: 3 rows, 2 columns (Bangalore 1, Chennai 2, Mumbai 2)
SELECT s.city, COUNT(*) AS enrollments
FROM enrollments AS e
JOIN students AS s ON e.student_id = s.student_id
GROUP BY s.city
ORDER BY s.city;

-- P9  Expect: 3 rows, 3 columns (Python 2 and 12001.00, Databases 2
--     and 9000.00, Statistics 1 and 3999.99)
SELECT c.course_name, COUNT(*) AS enrolled, SUM(c.fee) AS income
FROM enrollments AS e
JOIN courses AS c ON e.course_id = c.course_id
GROUP BY c.course_name
ORDER BY income DESC;

-- P10 A fee is added once for each enrollment of its course: twice
--     for Databases and for Python, once for Statistics, and never
--     for Excel and Tableau.
--     Expect: 1 row, 1 column (25000.99)
SELECT SUM(c.fee) AS all_fees
FROM enrollments AS e
JOIN courses AS c ON e.course_id = c.course_id;

-- P11 Expect: 4 rows, 4 columns (Anu 5310.00 and 7080.59, Rahul
--     7080.59, Sara 4719.99)
SELECT s.student_name, s.city, c.course_name,
       ROUND(c.fee * 1.18, 2) AS fee_with_gst
FROM enrollments AS e
JOIN students AS s ON e.student_id = s.student_id
JOIN courses AS c ON e.course_id = c.course_id
WHERE s.city IN ('Chennai', 'Mumbai')
ORDER BY s.student_name, c.course_name;

-- P12 Expect: 7 rows, 2 columns (Databases 1 and 5, Python 2 and 3,
--     Statistics 4, then Excel and Tableau with an empty cell)
SELECT c.course_name, e.enrollment_id
FROM courses AS c
LEFT JOIN enrollments AS e ON c.course_id = e.course_id
ORDER BY c.course_id, e.enrollment_id;

-- P13 Expect: 2 rows, 1 column (Excel and Tableau)
SELECT c.course_name
FROM courses AS c
LEFT JOIN enrollments AS e ON c.course_id = e.course_id
WHERE e.enrollment_id IS NULL
ORDER BY c.course_name;

-- P15 COUNT with a column in the brackets counts values (class 6).
--     For a student without an enrollment that column is empty,
--     which gives a 0. COUNT(*) would say 1 for such a student.
--     Expect: 12 rows, 2 columns (Anu 2; Rahul, Ravi and Sara 1; the
--     other eight 0)
SELECT s.student_name, COUNT(e.enrollment_id) AS courses_taken
FROM students AS s
LEFT JOIN enrollments AS e ON s.student_id = e.student_id
GROUP BY s.student_name
ORDER BY courses_taken DESC, s.student_name;
