-- =====================================================================
--  SQL CLASS 6  |  Aggregate Functions & Grouping
--  The statements from class, in order, each with what to expect.
--  Curriculum class 6: one figure worked out from many rows (COUNT,
--  SUM, AVG, MIN, MAX), the same figure for each group of rows
--  (GROUP BY), and a test on the groups (HAVING).
-- =====================================================================
--  HOW TO USE THIS FILE
--  1. Run class6_setup.sql first (students: 12 rows, courses: 5 rows,
--     enrollments: 5 rows). The tables are those of class 5.
--  2. Open this file in the Query Tool (folder icon -> Open File).
--  3. Select ONE statement with the mouse and press F5.
--  4. Compare what you see with the "Expect" line above it.
--
--  NOTHING IN THIS FILE CHANGES A TABLE. Every statement is a SELECT,
--  so you can run them in any order and as often as you like.
--
--  TWO STATEMENTS IN PARTS A TO E ARE MEANT TO FAIL: C1 and E1. Each
--  is a natural first attempt, and PostgreSQL's message leads to the
--  word that the next statement adds.
--
--  READ THE CELL, NOT THE ROW COUNT. Many answers today have a single
--  row. The figure you asked for is the number inside the grid.
--
--  Longer statements are written on several lines. Select all the
--  lines of a statement, down to its semicolon, before F5.
--
--  SHORT ON TIME? The core is Parts A to E. Part O is optional. After
--  it come the answers to the practice tasks in the notes.
-- =====================================================================


-- =====================================================================
-- PART A | COUNT: how many rows
-- =====================================================================

-- A1  Data check: the students table, unchanged since class 5. Twelve
--     students, and one empty marks cell (Kavya's).
--     Expect: 12 rows, 6 columns
SELECT * FROM students;

-- A2  COUNT(*) gives the number of rows. The answer is a small table
--     of its own: one row, one column, under the heading count.
--     Expect: 1 row, 1 column (12)
SELECT COUNT(*) FROM students;

-- A3  Upgrade: a WHERE in front of the counting, and AS for a heading
--     of your choice. In class 5 this WHERE listed four students. Now
--     only their number comes back.
--     Expect: 1 row, 1 column (4)
SELECT COUNT(*) AS chennai_students FROM students WHERE city = 'Chennai';

-- A4  With a column name in the brackets, COUNT counts the rows that
--     have a value in that column. Kavya's marks cell is empty, so the
--     figure on the right is one smaller.
--     Expect: 1 row, 2 columns (12 and 11)
SELECT COUNT(*) AS all_rows, COUNT(marks) AS with_marks FROM students;

-- A5  Put DISTINCT (class 2) inside the brackets, and a city that
--     occurs again is not counted again. Plain COUNT(city) gives 12.
--     Expect: 1 row, 1 column (5)
SELECT COUNT(DISTINCT city) AS different_cities FROM students;

-- A6  TRY IT YOURSELF before reading the answer below. How many
--     students passed the entry test? The pass mark is 50.
--     Expect: 1 row, 1 column (8)
SELECT COUNT(*) AS passed FROM students WHERE marks >= 50;


-- =====================================================================
-- PART B | SUM, MIN, MAX and AVG
-- =====================================================================

-- B1  SUM adds up a number column. The five courses offer 25, 30, 40,
--     15 and 20 seats.
--     Expect: 1 row, 1 column (130)
SELECT SUM(seats) AS total_seats FROM courses;

-- B2  MIN picks the smallest value of a column and MAX the largest.
--     Several functions can share one SELECT.
--     Expect: 1 row, 2 columns (35 and 91)
SELECT MIN(marks) AS lowest, MAX(marks) AS highest FROM students;

-- B3  MAX says 91. It does not say whose 91 it is. For the name, use
--     class 5: sort the students, and keep the top row.
--     Expect: 1 row, 2 columns (Meena, 91)
SELECT student_name, marks FROM students
ORDER BY marks DESC NULLS LAST
LIMIT 1;

-- B4  AVG works out the average. PostgreSQL prints it with sixteen
--     decimals.
--     Expect: 1 row, 1 column (66.4545454545454545)
SELECT AVG(marks) AS average FROM students;

-- B5  Upgrade: ROUND from class 3, wrapped round the AVG.
--     Expect: 1 row, 1 column (66.45)
SELECT ROUND(AVG(marks), 2) AS average FROM students;

-- B6  Where 66.45 comes from: 731 marks shared among 11 students, not
--     among 12. Like COUNT(marks), SUM and AVG pass over an empty
--     cell. Missing marks are not taken as 0.
--     Expect: 1 row, 3 columns (11, 731 and 66.45)
SELECT COUNT(marks) AS with_marks, SUM(marks) AS total,
       ROUND(AVG(marks), 2) AS average
FROM students;

-- B7  TRY IT YOURSELF: in one answer, the lowest course fee, the
--     highest course fee, and the average fee with two decimals.
--     Expect: 1 row, 3 columns (2500.00, 6000.50 and 4440.10)
SELECT MIN(fee) AS cheapest, MAX(fee) AS costliest,
       ROUND(AVG(fee), 2) AS average
FROM courses;


-- =====================================================================
-- PART C | GROUP BY: one line for each group
-- =====================================================================

-- C1  MEANT TO FAIL. Wanted: a student count for every city. The
--     first idea: write city next to the COUNT. But COUNT turns
--     twelve rows into one, and the city column has twelve values.
--     Which of them belongs next to the 12? PostgreSQL does not guess.
--     Expect: ERROR: column "students.city" must appear in the GROUP BY
--     clause or be used in an aggregate function
SELECT city, COUNT(*) FROM students;

-- C2  The message names the cure. GROUP BY city puts the students of
--     one city together and counts every group by itself. The answer
--     has one line per city. Your screen may list them differently.
--     Expect: 5 rows, 2 columns (Chennai 4, Mumbai 3, Delhi 2,
--     Bangalore 2, Pune 1, in any order)
SELECT city, COUNT(*) AS student_count FROM students
GROUP BY city;

-- C3  Upgrade: a second figure for every group. Look at Pune: a
--     count of 1 beside a blank average. Kavya has no marks to
--     average.
--     Expect: 5 rows, 3 columns (averages: Chennai 78.75, Delhi 66.50,
--     Mumbai 63.33, Bangalore 46.50, Pune empty)
SELECT city, COUNT(*) AS student_count, ROUND(AVG(marks), 2) AS average
FROM students
GROUP BY city;

-- C4  TRY IT YOURSELF: every row of enrollments is one student in
--     one course. Count the rows for each course_id.
--     Expect: 3 rows, 2 columns (course 1: 2, course 2: 2, course 3: 1,
--     in any order; courses 4 and 5 get no line at all)
SELECT course_id, COUNT(*) AS enrolled FROM enrollments
GROUP BY course_id;


-- =====================================================================
-- PART D | Groups together with WHERE and ORDER BY
-- =====================================================================

-- D1  The lines of a grouped answer can be sorted like any others.
--     ORDER BY goes below GROUP BY. The name set with AS is enough
--     to sort by.
--     Expect: 5 rows, 2 columns (Chennai 4 first, Pune 1 last)
SELECT city, COUNT(*) AS student_count FROM students
GROUP BY city
ORDER BY student_count DESC;

-- D2  Upgrade: one more line, a WHERE. Its place is before GROUP BY,
--     and that is also when it does its work: rows are filtered
--     first, and what is left is grouped. Pune has no line now. Its
--     only student did not get past the WHERE.
--     Expect: 4 rows, 2 columns (Chennai 4, Mumbai 2, Delhi 1,
--     Bangalore 1)
SELECT city, COUNT(*) AS student_count FROM students
WHERE marks >= 50
GROUP BY city
ORDER BY student_count DESC;

-- D3  TRY IT YOURSELF: find the city with the largest number of
--     students. D1 needs just one more line, with a word of class 5.
--     Expect: 1 row, 2 columns (Chennai, 4)
SELECT city, COUNT(*) AS student_count FROM students
GROUP BY city
ORDER BY student_count DESC
LIMIT 1;

-- D4  The cities by average marks, best first. NULLS LAST (class 5)
--     keeps Pune, which has no average, at the bottom.
--     Expect: 5 rows, 2 columns (Chennai 78.75 first, Pune last)
SELECT city, ROUND(AVG(marks), 2) AS average FROM students
GROUP BY city
ORDER BY average DESC NULLS LAST;


-- =====================================================================
-- PART E | HAVING: a test for the groups
-- =====================================================================

-- E1  MEANT TO FAIL. Wanted: the cities where the count is above 1.
--     WHERE has done every test so far, so WHERE is tried here. But
--     WHERE examines the rows one at a time, before any group is
--     made. There is no count yet that it could test.
--     Expect: ERROR: aggregate functions are not allowed in WHERE
SELECT city, COUNT(*) AS student_count FROM students
WHERE COUNT(*) > 1
GROUP BY city;

-- E2  A test on a whole group is written with HAVING, after GROUP BY.
--     Pune, with one student, is left out.
--     Expect: 4 rows, 2 columns (Chennai 4, Mumbai 3, Delhi 2,
--     Bangalore 2, in any order)
SELECT city, COUNT(*) AS student_count FROM students
GROUP BY city
HAVING COUNT(*) > 1;

-- E3  HAVING can test any figure of the group. Here: an average of 65
--     or more.
--     Expect: 2 rows, 2 columns (Chennai 78.75, Delhi 66.50, in any
--     order)
SELECT city, ROUND(AVG(marks), 2) AS average FROM students
GROUP BY city
HAVING AVG(marks) >= 65;

-- E4  WHERE and HAVING in one statement, each with a job of its own.
--     WHERE keeps the students who passed. HAVING then keeps the
--     cities where at least two of them live.
--     Expect: 2 rows, 2 columns (Chennai 4, Mumbai 2, in any order)
SELECT city, COUNT(*) AS student_count FROM students
WHERE marks >= 50
GROUP BY city
HAVING COUNT(*) >= 2;

-- E5  TRY IT YOURSELF: find the ages that at least two students
--     have. Group by age this time.
--     Expect: 4 rows, 2 columns (19: 2, 20: 3, 21: 2, 22: 2, in any
--     order)
SELECT age, COUNT(*) AS student_count FROM students
GROUP BY age
HAVING COUNT(*) > 1;


-- =====================================================================
-- PART O | OPTIONAL — only if you have time
-- =====================================================================

-- O1  MEANT TO FAIL. The mistake of C1 in another form: a name next
--     to a MAX. Twelve names, one maximum. B3 is the way to get the
--     name.
--     Expect: ERROR: column "students.student_name" must appear in the
--     GROUP BY clause or be used in an aggregate function
SELECT student_name, MAX(marks) FROM students;

-- O2  MIN and MAX also work on dates: the earliest and the latest.
--     Expect: 1 row, 2 columns (2026-11-02 and 2026-12-10)
SELECT MIN(joined_on) AS first_joined, MAX(joined_on) AS last_joined
FROM students;

-- O3  Two functions in one calculation: how far apart the best marks
--     and the lowest marks are.
--     Expect: 1 row, 1 column (56)
SELECT MAX(marks) - MIN(marks) AS gap FROM students;

-- O4  An average worked out by hand loses its decimals, because a
--     whole number divided by a whole number stays whole (class 3).
--     AVG does not have this problem.
--     Expect: 1 row, 2 columns (66 and 66.45)
SELECT SUM(marks) / COUNT(marks) AS by_hand,
       ROUND(AVG(marks), 2) AS by_avg
FROM students;

-- O5  Grouping on a true-or-false column gives two groups: classroom
--     courses and online courses.
--     Expect: 2 rows, 3 columns (false: 2 courses, 45 seats; true:
--     3 courses, 85 seats; in any order)
SELECT is_online, COUNT(*) AS course_count, SUM(seats) AS seats
FROM courses
GROUP BY is_online;

-- O6  No student lives in Kochi. The answer has one row all the same:
--     a count of 0, and an empty cell for the maximum.
--     Expect: 1 row, 2 columns (0 and empty)
SELECT COUNT(*) AS student_count, MAX(marks) AS highest FROM students
WHERE city = 'Kochi';


-- =====================================================================
-- PRACTICE | Answers for the task list at the end of the notes
-- =====================================================================
-- Try each task yourself before you read its answer here.
-- Tasks 1, 2 and 14 need no query; their answers are in the notes.

-- P3  Expect: 1 row, 1 column (3)
SELECT COUNT(*) AS mumbai_students FROM students WHERE city = 'Mumbai';

-- P4  Expect: 1 row, 2 columns (18 and 24)
SELECT MIN(age) AS youngest, MAX(age) AS oldest FROM students;

-- P5  Expect: 1 row, 1 column (20.75)
SELECT ROUND(AVG(age), 2) AS average_age FROM students;

-- P6  Expect: 1 row, 1 column (22200.49)
SELECT SUM(fee) AS all_fees FROM courses;

-- P7  One row comes back, and it says 0. Pune has one student, and
--     her marks cell is empty, so COUNT(marks) finds nothing to count.
--     Expect: 1 row, 1 column (0)
SELECT COUNT(marks) FROM students WHERE city = 'Pune';

-- P8  Expect: 5 rows, 2 columns (Bangalore 2, Chennai 4, Delhi 2,
--     Mumbai 3, Pune 1)
SELECT city, COUNT(*) AS student_count FROM students
GROUP BY city
ORDER BY city;

-- P9  Expect: 5 rows, 3 columns (Bangalore 58 and 35, Chennai 91 and
--     63, Delhi 88 and 45, Mumbai 74 and 49, Pune empty twice)
SELECT city, MAX(marks) AS highest, MIN(marks) AS lowest FROM students
GROUP BY city
ORDER BY city;

-- P10 Expect: 7 rows, 2 columns (24: 1, 23: 1, 22: 2, 21: 2, 20: 3,
--     19: 2, 18: 1)
SELECT age, COUNT(*) AS student_count FROM students
GROUP BY age
ORDER BY age DESC;

-- P11 Expect: 2 rows, 2 columns (Chennai 2, Mumbai 1, in any order)
SELECT city, COUNT(*) AS student_count FROM students
WHERE joined_on >= '2026-12-01'
GROUP BY city;

-- P12 Expect: 2 rows, 2 columns (Chennai 21.25, Bangalore 22.00, in
--     any order)
SELECT city, ROUND(AVG(age), 2) AS average_age FROM students
GROUP BY city
HAVING AVG(age) > 21;

-- P13 Expect: 2 rows, 2 columns (course 1: 2, course 2: 2, in any
--     order)
SELECT course_id, COUNT(*) AS enrolled FROM enrollments
GROUP BY course_id
HAVING COUNT(*) > 1;

-- P15 Expect: 3 rows, 3 columns (Chennai 3 and 77.67, Delhi 2 and
--     66.50, Bangalore 2 and 46.50, in any order)
SELECT city, COUNT(*) AS student_count, ROUND(AVG(marks), 2) AS average
FROM students
WHERE age >= 20
GROUP BY city
HAVING COUNT(*) >= 2;
