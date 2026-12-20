-- =====================================================================
--  SQL CLASS 9  |  Joins - Part 2 (Advanced)
--  The statements from class, in order, each with what to expect.
--  Curriculum class 9: joins that also return the rows for which the
--  other table has nothing (LEFT JOIN, RIGHT JOIN, FULL JOIN), and a
--  table that is joined to itself.
-- =====================================================================
--  HOW TO USE THIS FILE
--  1. Run class9_setup.sql first (students: 12 rows, courses: 5 rows,
--     enrollments: 5 rows, and the new table trainers: 6 rows).
--  2. Open this file in the Query Tool (folder icon -> Open File).
--  3. Select ONE statement with the mouse and press F5.
--  4. Compare what you see with the "Expect" line above it.
--
--  NOTHING IN THIS FILE CHANGES A TABLE. Every statement is a SELECT,
--  so you can run them in any order and as often as you like.
--
--  PARTS A AND B go through LEFT JOIN from the beginning. Class 8
--  ended with a short first look at it. A2 and A3 are the two
--  statements you met there.
--
--  ONE STATEMENT IN PARTS A TO E IS MEANT TO FAIL: E2. The statement
--  after it shows the way that works.
--
--  TWO STATEMENTS ARE MARKED TRAP: B1 and B3. Each runs without any
--  error and gives an answer that is not the one that was wanted.
--  The statement after each of them puts it right.
--
--  Almost every statement is written on several lines. Select all
--  of them, from SELECT down to the semicolon, before F5.
--
--  SHORT ON TIME? The core is Parts A to E. Part O is optional. After
--  it come the answers to the practice tasks in the notes.
-- =====================================================================


-- =====================================================================
-- PART A | LEFT JOIN, from the beginning
-- =====================================================================

-- A1  Start from what you know: the INNER JOIN of class 8, with
--     students named first. Twelve students go in and five lines
--     come out. A student whose number is not found in enrollments
--     gets no line.
--     Expect: 5 rows, 3 columns (Anu with course 1, Anu with course
--     2, Rahul with 2, Sara with 3, Ravi with 1)
SELECT s.student_id, s.student_name, e.course_id
FROM students AS s
INNER JOIN enrollments AS e ON s.student_id = e.student_id
ORDER BY s.student_id, e.course_id;

-- A2  Upgrade: one word is exchanged, INNER for LEFT. Every row of
--     the table named before LEFT JOIN is now in the answer at
--     least once. For the eight students who were missing in A1,
--     the column that comes from enrollments is empty.
--     Expect: 13 rows, 3 columns (the five lines of A1, and eight
--     lines with an empty course_id)
SELECT s.student_id, s.student_name, e.course_id
FROM students AS s
LEFT JOIN enrollments AS e ON s.student_id = e.student_id
ORDER BY s.student_id, e.course_id;

-- A3  Upgrade: keep just the added lines. In a line that LEFT JOIN
--     added, every column of enrollments is empty, the primary key
--     included. IS NULL (class 5) on that key finds those lines:
--     the students who have not joined any course.
--     Expect: 8 rows, 2 columns (Meena, John, Arjun, Priya, Kavya,
--     Deepa, Vikram, Nisha)
SELECT s.student_id, s.student_name
FROM students AS s
LEFT JOIN enrollments AS e ON s.student_id = e.student_id
WHERE e.enrollment_id IS NULL
ORDER BY s.student_id;

-- A4  TRY IT YOURSELF: the courses that no student has joined. The
--     table whose rows must all be kept is courses this time, so
--     courses is named first.
--     Expect: 2 rows, 2 columns (4 Excel and 5 Tableau)
SELECT c.course_id, c.course_name
FROM courses AS c
LEFT JOIN enrollments AS e ON c.course_id = e.course_id
WHERE e.enrollment_id IS NULL
ORDER BY c.course_id;


-- =====================================================================
-- PART B | LEFT JOIN at work: counting and filtering
-- =====================================================================

-- B1  TRAP. Wanted: all twelve students, each with the number of
--     courses joined. COUNT(*) counts lines. LEFT JOIN gave every
--     student without a course one line, and that line is counted.
--     So eight students without any course come out with a 1.
--     Expect: 12 rows, 2 columns (Anu 2, each of the other eleven 1)
SELECT s.student_name, COUNT(*) AS courses_taken
FROM students AS s
LEFT JOIN enrollments AS e ON s.student_id = e.student_id
GROUP BY s.student_name
ORDER BY courses_taken DESC, s.student_name;

-- B2  Put right: COUNT with a column of enrollments in the brackets.
--     It counts values (class 6), and in an added line that column
--     has none.
--     Expect: 12 rows, 2 columns (Anu 2; Rahul, Ravi and Sara 1; the
--     other eight 0)
SELECT s.student_name, COUNT(e.enrollment_id) AS courses_taken
FROM students AS s
LEFT JOIN enrollments AS e ON s.student_id = e.student_id
GROUP BY s.student_name
ORDER BY courses_taken DESC, s.student_name;

-- B3  TRAP. Wanted: all twelve students, and beside each name the
--     day he or she joined Python, which is course 2. The test for
--     course 2 is written in WHERE. WHERE works on the finished
--     join, and an empty course_id does not pass the test. So the
--     lines that LEFT JOIN had added are thrown out again, and ten
--     students are gone.
--     Expect: 2 rows, 2 columns (Anu 2026-12-01 and Rahul 2026-12-03)
SELECT s.student_name, e.enrolled_on AS joined_python
FROM students AS s
LEFT JOIN enrollments AS e ON s.student_id = e.student_id
WHERE e.course_id = 2
ORDER BY s.student_id;

-- B4  Put right: the test moves into the ON line, tied to the first
--     condition with AND. It now belongs to the rule for pairing:
--     only an enrollment for course 2 is accepted as a partner. A
--     student without such a partner is kept all the same, which is
--     what LEFT JOIN is for.
--     Expect: 12 rows, 2 columns (a date for Anu and for Rahul, empty
--     for the other ten)
SELECT s.student_name, e.enrolled_on AS joined_python
FROM students AS s
LEFT JOIN enrollments AS e ON s.student_id = e.student_id
                           AND e.course_id = 2
ORDER BY s.student_id;


-- =====================================================================
-- PART C | RIGHT JOIN: the same idea for the other table
-- =====================================================================

-- C1  RIGHT JOIN returns the second table in full: the one that
--     stands behind the words RIGHT JOIN, here courses. Two of
--     the courses have nobody enrolled. Each of them gets one
--     line, in which enrollment_id is empty.
--     Expect: 7 rows, 2 columns (Databases 1 and 5, Python 2 and 3,
--     Statistics 4, then Excel and Tableau with an empty cell)
SELECT c.course_name, e.enrollment_id
FROM enrollments AS e
RIGHT JOIN courses AS c ON e.course_id = c.course_id
ORDER BY c.course_id, e.enrollment_id;

-- C2  The answer of C1 once more, from a LEFT JOIN. The two tables
--     have changed places, and that is all. Whatever is written
--     with RIGHT JOIN can be written with LEFT JOIN too, which is
--     why RIGHT JOIN is the rarer of the two.
--     Expect: 7 rows, 2 columns (the answer of C1)
SELECT c.course_name, e.enrollment_id
FROM courses AS c
LEFT JOIN enrollments AS e ON c.course_id = e.course_id
ORDER BY c.course_id, e.enrollment_id;


-- =====================================================================
-- PART D | FULL JOIN: every row of both tables
-- =====================================================================

-- D1  The new table. A trainer teaches one course at most. Usha and
--     Imran have no course so far, so their course_id is empty. The
--     last column, mentor_id, is needed in Part E.
--     Expect: 6 rows, 4 columns
SELECT * FROM trainers;

-- D2  Start from what you know: the INNER JOIN of courses and
--     trainers. It has a line for each course that has a trainer.
--     Tableau is missing, and so are Usha and Imran.
--     Expect: 4 rows, 2 columns (Databases Lakshmi, Python Farhan,
--     Statistics Geetha, Excel Harish)
SELECT c.course_name, t.trainer_name
FROM courses AS c
INNER JOIN trainers AS t ON c.course_id = t.course_id
ORDER BY c.course_id;

-- D3  Upgrade: LEFT JOIN keeps every course. Tableau is back, with
--     an empty cell where its trainer would stand. The two trainers
--     without a course are still missing.
--     Expect: 5 rows, 2 columns (the four lines of D2, then Tableau
--     with an empty cell)
SELECT c.course_name, t.trainer_name
FROM courses AS c
LEFT JOIN trainers AS t ON c.course_id = t.course_id
ORDER BY c.course_id;

-- D4  Upgrade: FULL JOIN keeps every row of both tables. A row
--     without a partner gets a line of its own, whichever table it
--     comes from, and the columns of the other table are empty.
--     Expect: 7 rows, 2 columns (the four lines of D2, then Tableau
--     without a trainer, then Usha and Imran without a course)
SELECT c.course_name, t.trainer_name
FROM courses AS c
FULL JOIN trainers AS t ON c.course_id = t.course_id
ORDER BY c.course_id, t.trainer_id;

-- D5  TRY IT YOURSELF: only what is still open. Keep the lines of
--     D4 in which one side is empty: the course that needs a
--     trainer, and the trainers who need a course.
--     Expect: 3 rows, 2 columns (Tableau; Usha; Imran)
SELECT c.course_name, t.trainer_name
FROM courses AS c
FULL JOIN trainers AS t ON c.course_id = t.course_id
WHERE c.course_id IS NULL OR t.trainer_id IS NULL
ORDER BY c.course_id, t.trainer_id;


-- =====================================================================
-- PART E | The same table twice: a self join
-- =====================================================================

-- E1  mentor_id holds the number of another trainer. Farhan's
--     mentor is trainer 1. The name of trainer 1 is not kept in
--     some other table. It is one line further up in this one.
--     Expect: 6 rows, 3 columns (mentor_id: empty, 1, 1, 2, 2, 3)
SELECT trainer_id, trainer_name, mentor_id FROM trainers;

-- E2  MEANT TO FAIL. The mentor's name is in trainers, so trainers
--     is joined to trainers. The statement now contains that name
--     twice, and PostgreSQL has no way of knowing which of the two
--     is meant by trainers.mentor_id.
--     Expect: ERROR: table name "trainers" specified more than once
SELECT trainer_name FROM trainers
JOIN trainers ON trainers.mentor_id = trainers.trainer_id;

-- E3  The way that works: a short name of its own for each use of
--     the table. Read t as the trainer and m as the mentor. A row
--     of m is the partner of a row of t if its trainer_id is what
--     t holds as mentor_id. Lakshmi has no mentor and gets no line.
--     Expect: 5 rows, 2 columns (Farhan and Geetha with Lakshmi,
--     Harish and Usha with Farhan, Imran with Geetha)
SELECT t.trainer_name, m.trainer_name AS mentor
FROM trainers AS t
JOIN trainers AS m ON t.mentor_id = m.trainer_id
ORDER BY t.trainer_id;

-- E4  Upgrade: LEFT JOIN from Part A keeps Lakshmi, and COALESCE
--     (class 7) writes words into her empty cell.
--     Expect: 6 rows, 2 columns (Lakshmi: no mentor; then the five
--     lines of E3)
SELECT t.trainer_name, COALESCE(m.trainer_name, 'no mentor') AS mentor
FROM trainers AS t
LEFT JOIN trainers AS m ON t.mentor_id = m.trainer_id
ORDER BY t.trainer_id;


-- =====================================================================
-- PART O | OPTIONAL — only if you have time
-- =====================================================================

-- O1  Two LEFT JOINs in a row, and COALESCE (class 7) for the empty
--     cells: every student with the name of each course joined.
--     Expect: 13 rows, 2 columns (no course yet 8 times)
SELECT s.student_name, COALESCE(c.course_name, 'no course yet') AS course
FROM students AS s
LEFT JOIN enrollments AS e ON s.student_id = e.student_id
LEFT JOIN courses AS c ON e.course_id = c.course_id
ORDER BY s.student_id, c.course_name;

-- O2  TRAP. The second join of O1 written as a plain JOIN. An inner
--     join needs a partner, and a line with an empty course_id has
--     none in courses. The eight students are lost again.
--     Expect: 5 rows, 2 columns (Anu twice, Rahul, Sara, Ravi)
SELECT s.student_name, c.course_name
FROM students AS s
LEFT JOIN enrollments AS e ON s.student_id = e.student_id
JOIN courses AS c ON e.course_id = c.course_id
ORDER BY s.student_id, c.course_name;

-- O3  RIGHT JOIN on courses and trainers: every trainer is kept, and
--     Tableau is missing. Four joins of these two tables give 4, 5,
--     6 and 7 lines: D2, D3, this statement and D4.
--     Expect: 6 rows, 2 columns (the four lines of D2, then Usha and
--     Imran with an empty cell)
SELECT c.course_name, t.trainer_name
FROM courses AS c
RIGHT JOIN trainers AS t ON c.course_id = t.course_id
ORDER BY t.trainer_id;

-- O4  FULL JOIN with COALESCE on both sides, so that no cell of the
--     answer is empty.
--     Expect: 7 rows, 2 columns (Tableau: no trainer yet; Usha and
--     Imran: no course yet)
SELECT COALESCE(c.course_name, 'no course yet') AS course,
       COALESCE(t.trainer_name, 'no trainer yet') AS trainer
FROM courses AS c
FULL JOIN trainers AS t ON c.course_id = t.course_id
ORDER BY c.course_id, t.trainer_id;

-- O5  GROUP BY (class 6) on a self join: each mentor with the
--     number of trainers he or she looks after.
--     Expect: 3 rows, 2 columns (Farhan 2, Lakshmi 2, Geetha 1)
SELECT m.trainer_name AS mentor, COUNT(*) AS mentees
FROM trainers AS t
JOIN trainers AS m ON t.mentor_id = m.trainer_id
GROUP BY m.trainer_name
ORDER BY mentees DESC, mentor;

-- O6  The table used three times: a trainer, the mentor, and the
--     mentor of that mentor.
--     Expect: 3 rows, 3 columns (Harish, Farhan, Lakshmi; Usha,
--     Farhan, Lakshmi; Imran, Geetha, Lakshmi)
SELECT t.trainer_name, m.trainer_name AS mentor,
       g.trainer_name AS mentors_mentor
FROM trainers AS t
JOIN trainers AS m ON t.mentor_id = m.trainer_id
JOIN trainers AS g ON m.mentor_id = g.trainer_id
ORDER BY t.trainer_id;

-- O7  A self join without a column that points anywhere: pairs of
--     students from the same city. The second condition keeps each
--     pair once, and it stops a student from being paired with
--     himself or herself.
--     Expect: 11 rows, 3 columns (Bangalore 1 pair, Chennai 6, Delhi
--     1, Mumbai 3)
SELECT a.student_name AS first_student, b.student_name AS second_student,
       a.city
FROM students AS a
JOIN students AS b ON a.city = b.city AND a.student_id < b.student_id
ORDER BY a.city, a.student_id, b.student_id;


-- =====================================================================
-- PRACTICE | Answers for the task list at the end of the notes
-- =====================================================================
-- Try each task yourself before you read its answer here.
-- Tasks 1, 2 and 14 need no query; their answers are in the notes.

-- P3  Expect: 7 rows, 2 columns (Databases 2026-12-01 and 2026-12-08,
--     Python 2026-12-01 and 2026-12-03, Statistics 2026-12-05, then
--     Excel and Tableau with an empty cell)
SELECT c.course_name, e.enrolled_on
FROM courses AS c
LEFT JOIN enrollments AS e ON c.course_id = e.course_id
ORDER BY c.course_id, e.enrolled_on;

-- P4  The first condition finds the students without an enrollment.
--     The second is about a column of students, the table whose
--     rows are kept, and so it may stand in WHERE.
--     Expect: 3 rows, 2 columns (Deepa 79, Meena 91, Vikram 63)
SELECT s.student_name, s.marks
FROM students AS s
LEFT JOIN enrollments AS e ON s.student_id = e.student_id
WHERE e.enrollment_id IS NULL AND s.city = 'Chennai'
ORDER BY s.student_name;

-- P5  Expect: 5 rows, 2 columns (Databases 2, Python 2, Statistics 1,
--     Excel 0, Tableau 0)
SELECT c.course_name, COUNT(e.enrollment_id) AS enrolled
FROM courses AS c
LEFT JOIN enrollments AS e ON c.course_id = e.course_id
GROUP BY c.course_name
ORDER BY enrolled DESC, c.course_name;

-- P6  Expect: 5 rows, 2 columns (Bangalore 1, Chennai 2, Delhi 0,
--     Mumbai 2, Pune 0)
SELECT s.city, COUNT(e.enrollment_id) AS enrollments
FROM students AS s
LEFT JOIN enrollments AS e ON s.student_id = e.student_id
GROUP BY s.city
ORDER BY s.city;

-- P7  The date test in WHERE removes every line with an empty
--     enrolled_on, and the three enrollments before 5 December as
--     well. With the test in the ON line the figure would be 12,
--     one line for each student.
--     Expect: 1 row, 1 column (2)
SELECT COUNT(*) AS lines
FROM students AS s
LEFT JOIN enrollments AS e ON s.student_id = e.student_id
WHERE e.enrolled_on >= '2026-12-05';

-- P8  Expect: 5 rows, 2 columns (the answer of P5)
SELECT c.course_name, COUNT(e.enrollment_id) AS enrolled
FROM enrollments AS e
RIGHT JOIN courses AS c ON e.course_id = c.course_id
GROUP BY c.course_name
ORDER BY enrolled DESC, c.course_name;

-- P9  Expect: 6 rows, 2 columns (Usha and Imran: no course yet)
SELECT t.trainer_name, COALESCE(c.course_name, 'no course yet') AS course
FROM trainers AS t
LEFT JOIN courses AS c ON t.course_id = c.course_id
ORDER BY t.trainer_id;

-- P10 Expect: 7 rows, 3 columns (settled 4 times, needs a trainer
--     once, needs a course twice)
SELECT c.course_name, t.trainer_name,
       CASE WHEN t.trainer_id IS NULL THEN 'needs a trainer'
            WHEN c.course_id IS NULL THEN 'needs a course'
            ELSE 'settled'
       END AS status
FROM courses AS c
FULL JOIN trainers AS t ON c.course_id = t.course_id
ORDER BY c.course_id, t.trainer_id;

-- P11 Three LEFT JOINs. Each of them keeps what the joins before it
--     have put together.
--     Expect: 7 rows, 3 columns (Databases and Lakshmi with Anu and
--     with Ravi, Python and Farhan with Anu and with Rahul,
--     Statistics and Geetha with Sara, Excel and Harish with nobody,
--     Tableau with two empty cells)
SELECT c.course_name, t.trainer_name, s.student_name
FROM courses AS c
LEFT JOIN trainers AS t ON c.course_id = t.course_id
LEFT JOIN enrollments AS e ON c.course_id = e.course_id
LEFT JOIN students AS s ON e.student_id = s.student_id
ORDER BY c.course_id, s.student_name;

-- P12 Expect: 5 rows, 3 columns (Lakshmi teaches Databases, Farhan
--     Python, Geetha Statistics)
SELECT t.trainer_name, m.trainer_name AS mentor,
       c.course_name AS mentor_teaches
FROM trainers AS t
JOIN trainers AS m ON t.mentor_id = m.trainer_id
JOIN courses AS c ON m.course_id = c.course_id
ORDER BY t.trainer_id;

-- P13 The second use of the table plays the junior here. A trainer
--     for whom no junior is found is nobody's mentor.
--     Expect: 3 rows, 1 column (Harish, Usha, Imran)
SELECT t.trainer_name
FROM trainers AS t
LEFT JOIN trainers AS junior ON junior.mentor_id = t.trainer_id
WHERE junior.trainer_id IS NULL
ORDER BY t.trainer_id;

-- P15 Expect: 6 rows, 3 columns (Lakshmi, Databases, no mentor first;
--     Imran, no course yet, Geetha last)
SELECT t.trainer_name,
       COALESCE(c.course_name, 'no course yet') AS course,
       COALESCE(m.trainer_name, 'no mentor') AS mentor
FROM trainers AS t
LEFT JOIN courses AS c ON t.course_id = c.course_id
LEFT JOIN trainers AS m ON t.mentor_id = m.trainer_id
ORDER BY t.trainer_id;
