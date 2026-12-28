-- =====================================================================
--  SQL CLASS 14  |  Window Functions - Part 2
--  The statements from class, in order, each with what to expect.
--  Curriculum class 14: the numbering of class 13 starts again for
--  every city, with PARTITION BY. Then a line looks at its
--  neighbours: LAG fetches a value from the line before, and LEAD
--  from the line after.
-- =====================================================================
--  HOW TO USE THIS FILE
--  1. Run class14_setup.sql first. It builds the five tables of class
--     13 again: students 12 rows, courses 5, enrollments 5, trainers
--     6, branches 4. If yours are intact, you can do without it.
--  2. Open this file in the Query Tool (folder icon -> Open File).
--  3. Select ONE statement with the mouse and press F5.
--  4. Compare what you see with the "Expect" line above it.
--
--  NOTHING IN THIS FILE CHANGES A TABLE. Every statement only reads,
--  so you can run them in any order and as often as you like.
--
--  ONE STATEMENT IN PARTS A TO D IS MEANT TO FAIL: A2. The statement
--  after it shows the way that works.
--
--  THE BRACKETS BEHIND OVER can now hold two things. PARTITION BY
--  says which lines belong together. ORDER BY says in which order
--  the lines of one such set are taken. PARTITION BY is written
--  first, and no comma stands between the two.
--
--  SHORT ON TIME? The core is Parts A to D. Part O is optional. After
--  it come the answers to the practice tasks in the notes.
-- =====================================================================


-- =====================================================================
-- PART A | PARTITION BY: a numbering of its own for every city
-- =====================================================================

-- A1  Start from what you know: the numbers of class 13, given to
--     all twelve students in one go. The answer is sorted by city
--     here. Inside a city the numbers have gaps: Chennai holds 1,
--     3, 4 and 7.
--     Expect: 12 rows, 4 columns (Bangalore: Arjun 8, Ravi 11.
--     Chennai: Meena 1, Anu 3, Deepa 4, Vikram 7. Delhi: Priya 2,
--     John 10. Mumbai: Sara 5, Rahul 6, Nisha 9. Pune: Kavya 12)
SELECT city, student_name, marks,
       ROW_NUMBER() OVER (ORDER BY marks DESC NULLS LAST) AS row_no
FROM students
ORDER BY city, row_no;

-- A2  MEANT TO FAIL. Wanted: a numbering of its own for every city.
--     GROUP BY has been the word for "every city" so far. It folds
--     the students of a city into one line, and no name can stand
--     in such a line. Classes 6 and 12 got this message too.
--     Expect: ERROR: column "students.student_name" must appear in
--     the GROUP BY clause or be used in an aggregate function
SELECT city, student_name,
       ROW_NUMBER() OVER (ORDER BY marks DESC NULLS LAST) AS row_no
FROM students
GROUP BY city;

-- A3  The way that works: PARTITION BY, written inside the brackets
--     of OVER. No line is folded away. The lines are only sorted
--     into compartments, one for each city, and the numbering
--     begins at 1 in every compartment.
--     Expect: 12 rows, 4 columns (Bangalore: Arjun 1, Ravi 2.
--     Chennai: Meena 1, Anu 2, Deepa 3, Vikram 4. Delhi: Priya 1,
--     John 2. Mumbai: Sara 1, Rahul 2, Nisha 3. Pune: Kavya 1)
SELECT city, student_name, marks,
       ROW_NUMBER() OVER (PARTITION BY city
                          ORDER BY marks DESC NULLS LAST) AS in_city
FROM students
ORDER BY city, in_city;

-- A4  The best student of every city. As in class 13, the numbered
--     list gets a name with WITH, and the statement below it keeps
--     the lines that carry a 1. Kavya is the only student of Pune,
--     so she is its number 1, although she has no marks.
--     Expect: 5 rows, 3 columns (Bangalore Arjun 58, Chennai Meena
--     91, Delhi Priya 88, Mumbai Sara 74, Pune Kavya)
WITH ranked AS (
    SELECT city, student_name, marks,
           ROW_NUMBER() OVER (PARTITION BY city
                              ORDER BY marks DESC NULLS LAST) AS in_city
    FROM students
)
SELECT city, student_name, marks
FROM ranked
WHERE in_city = 1
ORDER BY city;

-- A5  TRY IT YOURSELF: the courses numbered by fee, the dearest
--     first. The courses held in a classroom and those held
--     online are to be counted apart, each kind from 1.
--     Expect: 5 rows, 4 columns (classroom: Python 1, Excel 2.
--     Online: Tableau 1, Databases 2, Statistics 3)
SELECT is_online, course_name, fee,
       ROW_NUMBER() OVER (PARTITION BY is_online
                          ORDER BY fee DESC) AS in_kind
FROM courses
ORDER BY is_online, in_kind;


-- =====================================================================
-- PART B | LAG: a value from the line before
-- =====================================================================

-- B1  LAG(joined_on) fetches joined_on from the line before. Which
--     line that is, the brackets behind OVER decide: here the lines
--     are taken in the order of joining. Nobody joined before Anu,
--     so her cell is empty.
--     Expect: 12 rows, 3 columns (Anu empty, Rahul 2026-11-02, Meena
--     2026-11-03 ... Nisha 2026-12-07)
SELECT student_name, joined_on,
       LAG(joined_on) OVER (ORDER BY joined_on) AS previous_joined
FROM students
ORDER BY joined_on;

-- B2  Upgrade: the fetched value goes into a calculation. Class 3
--     subtracted one date from another and got days. Here that
--     shows how long the institute waited for each new student.
--     Expect: 12 rows, 3 columns (Anu empty, Rahul 1, Meena 2, John
--     4, Sara 3, Arjun 4, Priya 4, Ravi 4, Kavya 3, Deepa 6, Vikram
--     4, Nisha 3)
SELECT student_name, joined_on,
       joined_on - LAG(joined_on) OVER (ORDER BY joined_on)
           AS days_after_previous
FROM students
ORDER BY joined_on;

-- B3  TRY IT YOURSELF: sort the students by marks, the highest
--     first. Then show the distance in marks between every
--     student and the neighbour one place higher.
--     Expect: 12 rows, 3 columns (Meena empty, Priya 3, Anu 6, Deepa
--     3, Sara 5, Rahul 7, Vikram 4, Arjun 5, Nisha 9, John 4, Ravi
--     10, Kavya empty)
SELECT student_name, marks,
       LAG(marks) OVER (ORDER BY marks DESC NULLS LAST) - marks
           AS behind_next
FROM students
ORDER BY marks DESC NULLS LAST;


-- =====================================================================
-- PART C | LEAD: a value from the line after
-- =====================================================================

-- C1  LEAD does what LAG does, looking down the list and not up.
--     It fetches a value from the line after: which course
--     starts next? No course starts after Tableau, so the last
--     cell is empty.
--     Expect: 5 rows, 3 columns (Databases: Python. Python:
--     Statistics. Statistics: Excel. Excel: Tableau. Tableau: empty)
SELECT course_name, starts_on,
       LEAD(course_name) OVER (ORDER BY starts_on) AS next_course
FROM courses
ORDER BY starts_on;

-- C2  Upgrade: the days from the start of a course to the start of
--     the next one.
--     Expect: 5 rows, 3 columns (Databases 7, Python 10, Statistics
--     25, Excel 7, Tableau empty)
SELECT course_name, starts_on,
       LEAD(starts_on) OVER (ORDER BY starts_on) - starts_on
           AS days_to_next
FROM courses
ORDER BY starts_on;

-- C3  TRY IT YOURSELF: every course with the course before it and
--     the course after it.
--     Expect: 5 rows, 3 columns (Databases: empty and Python ...
--     Tableau: Excel and empty)
SELECT course_name,
       LAG(course_name)  OVER (ORDER BY starts_on) AS previous_course,
       LEAD(course_name) OVER (ORDER BY starts_on) AS next_course
FROM courses
ORDER BY starts_on;


-- =====================================================================
-- PART D | LAG inside every city: PARTITION BY and ORDER BY together
-- =====================================================================

-- D1  Both words in one pair of brackets. PARTITION BY city keeps
--     the cities apart: for a student of Chennai, only the three
--     other students of Chennai count. ORDER BY joined_on puts
--     those four into the sequence of their joining dates. The
--     earliest student of a city finds no date to subtract, and
--     there are five such students.
--     Expect: 12 rows, 4 columns (Bangalore: Arjun empty, Ravi 8.
--     Chennai: Anu empty, Meena 3, Deepa 28, Vikram 4. Delhi: John
--     empty, Priya 11. Mumbai: Rahul empty, Sara 9, Nisha 28. Pune:
--     Kavya empty)
SELECT city, student_name, joined_on,
       joined_on - LAG(joined_on) OVER (PARTITION BY city
                                        ORDER BY joined_on)
           AS days_after_previous
FROM students
ORDER BY city, joined_on;

-- D2  TRY IT YOURSELF: B3 once more, city by city. The distance
--     in marks is now wanted to the neighbour one place higher
--     within the same city.
--     Expect: 12 rows, 4 columns (Bangalore: Arjun empty, Ravi 23.
--     Chennai: Meena empty, Anu 9, Deepa 3, Vikram 16. Delhi: Priya
--     empty, John 43. Mumbai: Sara empty, Rahul 7, Nisha 18. Pune:
--     Kavya empty)
SELECT city, student_name, marks,
       LAG(marks) OVER (PARTITION BY city
                        ORDER BY marks DESC NULLS LAST) - marks
           AS behind_next
FROM students
ORDER BY city, marks DESC NULLS LAST;


-- =====================================================================
-- PART O | OPTIONAL — only if you have time
-- =====================================================================

-- O1  OVER is not reserved for the numbering functions. Written
--     behind AVG, it stops the folding: every student keeps a
--     line, and the average of the own city appears in it. In
--     class 13 the same column took a named SELECT and a JOIN.
--     Expect: 12 rows, 4 columns (Anu 78.75, Rahul 63.33, Meena
--     78.75, John 66.50 ... Kavya empty ... Nisha 63.33)
SELECT student_name, city, marks,
       ROUND(AVG(marks) OVER (PARTITION BY city), 2) AS city_average
FROM students
ORDER BY student_id;

-- O2  A running total. SUM with an ORDER BY behind OVER adds up
--     from the first line to the current one.
--     Expect: 5 rows, 4 columns (4500.00, 10500.50, 14500.49,
--     17000.49, 22200.49)
SELECT course_name, starts_on, fee,
       SUM(fee) OVER (ORDER BY starts_on) AS fees_so_far
FROM courses
ORDER BY starts_on;

-- O3  LEAD can take two more values in its brackets: how many lines
--     ahead to look, and what to show where no such line exists.
--     Expect: 5 rows, 3 columns (as C1, with the word none beside
--     Tableau)
SELECT course_name, starts_on,
       LEAD(course_name, 1, 'none') OVER (ORDER BY starts_on)
           AS next_course
FROM courses
ORDER BY starts_on;

-- O4  The two best students of every city: A4 with another test in
--     its last part. Pune has one student only.
--     Expect: 9 rows, 4 columns (Bangalore: Arjun, Ravi. Chennai:
--     Meena, Anu. Delhi: Priya, John. Mumbai: Sara, Rahul. Pune:
--     Kavya)
WITH ranked AS (
    SELECT city, student_name, marks,
           ROW_NUMBER() OVER (PARTITION BY city
                              ORDER BY marks DESC NULLS LAST) AS in_city
    FROM students
)
SELECT city, student_name, marks, in_city
FROM ranked
WHERE in_city <= 2
ORDER BY city, in_city;

-- O5  MEANT TO FAIL. The word OVER and its brackets are missing.
--     PostgreSQL then has no order in which a line before could
--     be looked for.
--     Expect: ERROR: window function lag requires an OVER clause
SELECT student_name, LAG(joined_on) FROM students;

-- O6  TRAP. Wanted: beside every student, the student of the same
--     city who joined just before. PARTITION BY was forgotten, so
--     the line before may belong to another city. No error is
--     reported. Beside Meena of Chennai stands Rahul of Mumbai.
--     Expect: 12 rows, 3 columns (Arjun: Sara. Ravi: Priya. Anu:
--     empty. Meena: Rahul. Deepa: Kavya. Vikram: Deepa ...)
SELECT city, student_name,
       LAG(student_name) OVER (ORDER BY joined_on) AS joined_before
FROM students
ORDER BY city, joined_on;

-- O7  Put right: with PARTITION BY city, a student is only set
--     beside students of the same city.
--     Expect: 12 rows, 3 columns (Arjun: empty. Ravi: Arjun. Anu:
--     empty. Meena: Anu. Deepa: Meena. Vikram: Deepa ...)
SELECT city, student_name,
       LAG(student_name) OVER (PARTITION BY city
                               ORDER BY joined_on) AS joined_before
FROM students
ORDER BY city, joined_on;


-- =====================================================================
-- PRACTICE | Answers for the task list at the end of the notes
-- =====================================================================
-- Try each task yourself before you read its answer here.
-- Tasks 1, 2 and 14 need no query; their answers are in the notes.

-- P3  Expect: 12 rows, 4 columns (Bangalore: Arjun 1, Ravi 2.
--     Chennai: Vikram 1, Deepa 2, Meena 3, Anu 4. Delhi: John 1,
--     Priya 2. Mumbai: Rahul 1, Sara 2, Nisha 3. Pune: Kavya 1)
SELECT city, student_name, age,
       ROW_NUMBER() OVER (PARTITION BY city
                          ORDER BY age DESC) AS in_city
FROM students
ORDER BY city, in_city;

-- P4  Expect: 5 rows, 3 columns (Bangalore Ravi 21, Chennai Anu 19,
--     Delhi Priya 20, Mumbai Nisha 18, Pune Kavya 20)
WITH ranked AS (
    SELECT city, student_name, age,
           ROW_NUMBER() OVER (PARTITION BY city
                              ORDER BY age) AS in_city
    FROM students
)
SELECT city, student_name, age
FROM ranked
WHERE in_city = 1
ORDER BY city;

-- P5  Expect: 2 rows, 3 columns (classroom: Excel 2500.00. Online:
--     Statistics 3999.99)
WITH ranked AS (
    SELECT is_online, course_name, fee,
           ROW_NUMBER() OVER (PARTITION BY is_online
                              ORDER BY fee) AS in_kind
    FROM courses
)
SELECT is_online, course_name, fee
FROM ranked
WHERE in_kind = 1
ORDER BY is_online;

-- P6  Expect: 5 rows, 3 columns (Excel empty, Statistics 1499.99,
--     Databases 500.01, Tableau 700.00, Python 800.50)
SELECT course_name, fee,
       fee - LAG(fee) OVER (ORDER BY fee) AS dearer_by
FROM courses
ORDER BY fee;

-- P7  The first student of every city has nobody before.
--     Expect: 1 row, 1 column (5)
WITH neighbours AS (
    SELECT student_name,
           LAG(student_name) OVER (PARTITION BY city
                                   ORDER BY joined_on) AS joined_before
    FROM students
)
SELECT COUNT(*) AS first_of_a_city
FROM neighbours
WHERE joined_before IS NULL;

-- P8  Expect: 12 rows, 3 columns (Anu: Rahul. Rahul: Meena ...
--     Vikram: Nisha. Nisha: empty)
SELECT student_name, joined_on,
       LEAD(student_name) OVER (ORDER BY joined_on) AS joined_next
FROM students
ORDER BY joined_on;

-- P9  Two enrollments were made on the same day. A second column
--     in the ORDER BY settles which of them comes first.
--     Expect: 5 rows, 3 columns (0, 2, 2, 3 and an empty cell)
SELECT enrollment_id, enrolled_on,
       LEAD(enrolled_on) OVER (ORDER BY enrolled_on, enrollment_id)
           - enrolled_on AS days_to_next
FROM enrollments
ORDER BY enrolled_on, enrollment_id;

-- P10 Expect: 12 rows, 3 columns (Bangalore: Arjun then Ravi.
--     Chennai: Anu, Meena, Deepa, Vikram. Delhi: John, Priya.
--     Mumbai: Rahul, Sara, Nisha. Pune: Kavya. The last student of
--     every city has an empty cell)
SELECT city, student_name,
       LEAD(student_name) OVER (PARTITION BY city
                                ORDER BY joined_on) AS joined_next
FROM students
ORDER BY city, joined_on;

-- P11 Expect: 12 rows, 4 columns (Bangalore: Arjun 23, Ravi empty.
--     Chennai: Meena 9, Anu 3, Deepa 16, Vikram empty. Delhi: Priya
--     43, John empty. Mumbai: Sara 7, Rahul 18, Nisha empty. Pune:
--     Kavya empty)
SELECT city, student_name, marks,
       marks - LEAD(marks) OVER (PARTITION BY city
                                 ORDER BY marks DESC NULLS LAST)
           AS ahead_by
FROM students
ORDER BY city, marks DESC NULLS LAST;

-- P12 The numbers of days get a name first. The statement below
--     reads that name twice.
--     Expect: 1 row, 3 columns (Deepa, 2026-12-03, 6)
WITH gaps AS (
    SELECT student_name, joined_on,
           joined_on - LAG(joined_on) OVER (ORDER BY joined_on) AS gap
    FROM students
)
SELECT student_name, joined_on, gap
FROM gaps
WHERE gap = (SELECT MAX(gap) FROM gaps);

-- P13 Pune has one student, so it has no line with a 2.
--     Expect: 4 rows, 3 columns (Bangalore Ravi 35, Chennai Anu 82,
--     Delhi John 45, Mumbai Rahul 67)
WITH ranked AS (
    SELECT city, student_name, marks,
           ROW_NUMBER() OVER (PARTITION BY city
                              ORDER BY marks DESC NULLS LAST) AS in_city
    FROM students
)
SELECT city, student_name, marks
FROM ranked
WHERE in_city = 2
ORDER BY city;

-- P15 Expect: 12 rows, 5 columns (Meena 1 and 1, Priya 2 and 1, Anu
--     3 and 2, Deepa 4 and 3, Sara 5 and 1, Rahul 6 and 2, Vikram 7
--     and 4, Arjun 8 and 1, Nisha 9 and 3, John 10 and 2, Ravi 11
--     and 2, Kavya 12 and 1)
SELECT student_name, city, marks,
       ROW_NUMBER() OVER (ORDER BY marks DESC NULLS LAST) AS overall,
       ROW_NUMBER() OVER (PARTITION BY city
                          ORDER BY marks DESC NULLS LAST) AS in_city
FROM students
ORDER BY overall;
