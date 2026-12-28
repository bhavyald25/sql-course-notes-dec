-- =====================================================================
--  SQL CLASS 13  |  WITH continued, and Window Functions - Part 1
--  The statements from class, in order, each with what to expect.
--  Curriculum class 13: the first half goes on with WITH, of which
--  class 12 showed one example. In the second half a function
--  writes a place number into every line. The three functions are
--  called ROW_NUMBER, RANK and DENSE_RANK, and each treats equal
--  values in its own way.
-- =====================================================================
--  HOW TO USE THIS FILE
--  1. Run class13_setup.sql first. It builds the five tables of class
--     12 again: students 12 rows, courses 5, enrollments 5, trainers
--     6, branches 4. If yours are intact, you can do without it.
--  2. Open this file in the Query Tool (folder icon -> Open File).
--  3. Select ONE statement with the mouse and press F5.
--  4. Compare what you see with the "Expect" line above it.
--
--  NOTHING IN THIS FILE CHANGES A TABLE. Every statement only reads,
--  so you can run them in any order and as often as you like.
--
--  TWO STATEMENTS IN PARTS A TO E ARE MEANT TO FAIL: A2 and D1. A2
--  shows what is left of a name once its statement has finished.
--  After D1 comes the way that works.
--
--  A STATEMENT THAT BEGINS WITH THE WORD WITH IS ONE STATEMENT. It
--  runs from WITH down to the semicolon, and all of it has to be
--  selected before F5. The lower half alone asks for a name that
--  nobody has defined.
--
--  SHORT ON TIME? The core is Parts A to E. Part O is optional. After
--  it come the answers to the practice tasks in the notes.
-- =====================================================================


-- =====================================================================
-- PART A | WITH: from one example to a join
-- =====================================================================

-- A1  Start from what you know: the WITH statement of class 12.
--     Its upper part defines city_marks, a SELECT that has been
--     given a name. Its lower part treats city_marks as it would
--     treat a table.
--     Expect: 3 rows, 2 columns (Chennai 78.75, Delhi 66.50, Mumbai
--     63.33)
WITH city_marks AS (
    SELECT city, ROUND(AVG(marks), 2) AS city_average
    FROM students
    GROUP BY city
)
SELECT city, city_average
FROM city_marks
WHERE city_average > 60
ORDER BY city_average DESC;

-- A2  MEANT TO FAIL. The name city_marks belonged to A1 and to no
--     other statement. No table of that name was ever created.
--     Expect: ERROR: relation "city_marks" does not exist
SELECT * FROM city_marks;

-- A3  A name defined with WITH can be joined like a table: every
--     student beside the average of his or her own city, and only
--     the students who lie above it.
--     Expect: 7 rows, 4 columns (Anu, Rahul, Meena, Sara, Arjun,
--     Priya, Deepa)
WITH city_marks AS (
    SELECT city, ROUND(AVG(marks), 2) AS city_average
    FROM students
    GROUP BY city
)
SELECT s.student_name, s.city, s.marks, c.city_average
FROM students AS s
JOIN city_marks AS c ON s.city = c.city
WHERE s.marks > c.city_average
ORDER BY s.student_id;

-- A4  TRY IT YOURSELF: the courses that have enrollments, each with
--     the number of them. The name course_counts is to hold one
--     line for every course_id found in enrollments. Joined to
--     courses, those lines get their course names.
--     Expect: 3 rows, 2 columns (Databases 2, Python 2, Statistics 1)
WITH course_counts AS (
    SELECT course_id, COUNT(*) AS enrolled
    FROM enrollments
    GROUP BY course_id
)
SELECT c.course_name, n.enrolled
FROM courses AS c
JOIN course_counts AS n ON c.course_id = n.course_id
ORDER BY c.course_id;


-- =====================================================================
-- PART B | Two names in one WITH
-- =====================================================================

-- B1  One WITH can define several names, with a comma between
--     them. The second name here holds a single line, the average
--     of all marks. CROSS JOIN sets that line beside every city,
--     as in class 10: 5 x 1 = 5 lines.
--     Expect: 5 rows, 3 columns (66.45 beside every city)
WITH city_marks AS (
    SELECT city, ROUND(AVG(marks), 2) AS city_average
    FROM students
    GROUP BY city
),
overall AS (
    SELECT ROUND(AVG(marks), 2) AS class_average
    FROM students
)
SELECT city, city_average, class_average
FROM city_marks
CROSS JOIN overall
ORDER BY city;

-- B2  Upgrade: one more line keeps the cities that lie above the
--     average of all students. Delhi gets in by five hundredths.
--     Expect: 2 rows, 3 columns (Chennai 78.75 and Delhi 66.50, each
--     beside 66.45)
WITH city_marks AS (
    SELECT city, ROUND(AVG(marks), 2) AS city_average
    FROM students
    GROUP BY city
),
overall AS (
    SELECT ROUND(AVG(marks), 2) AS class_average
    FROM students
)
SELECT city, city_average, class_average
FROM city_marks
CROSS JOIN overall
WHERE city_average > class_average
ORDER BY city;

-- B3  A later name may read an earlier one. best is worked out
--     from city_marks, and the last SELECT uses both of them: it
--     returns the city whose average is the best average.
--     Expect: 1 row, 2 columns (Chennai 78.75)
WITH city_marks AS (
    SELECT city, ROUND(AVG(marks), 2) AS city_average
    FROM students
    GROUP BY city
),
best AS (
    SELECT MAX(city_average) AS best_average
    FROM city_marks
)
SELECT city, city_average
FROM city_marks
CROSS JOIN best
WHERE city_average = best_average;


-- =====================================================================
-- PART C | ROW_NUMBER: a number beside every line
-- =====================================================================

-- C1  Start from what you know: the students sorted by marks, the
--     best first, as in class 5. NULLS LAST sends the student
--     without marks to the end of the list.
--     Expect: 12 rows, 2 columns (Meena 91, Priya 88, Anu 82 ... Ravi
--     35, Kavya empty)
SELECT student_name, marks FROM students
ORDER BY marks DESC NULLS LAST;

-- C2  ROW_NUMBER() writes a number beside every line: 1, 2, 3 and
--     so on. The brackets behind OVER say in which order the lines
--     are numbered. The ORDER BY in the last line is another one:
--     it sorts the lines of the answer.
--     Expect: 12 rows, 3 columns (Meena 1, Priya 2, Anu 3 ... Ravi
--     11, Kavya 12)
SELECT student_name, marks,
       ROW_NUMBER() OVER (ORDER BY marks DESC NULLS LAST) AS row_no
FROM students
ORDER BY row_no;

-- C3  The numbers stay with their lines. Here the answer is sorted
--     by name, and the numbers are still those of the marks.
--     Expect: 12 rows, 3 columns (Anu 3, Arjun 8, Deepa 4 ... Vikram
--     7)
SELECT student_name, marks,
       ROW_NUMBER() OVER (ORDER BY marks DESC NULLS LAST) AS row_no
FROM students
ORDER BY student_name;

-- C4  TRY IT YOURSELF: the courses numbered by fee, the dearest
--     course first.
--     Expect: 5 rows, 3 columns (Python 1, Tableau 2, Databases 3,
--     Statistics 4, Excel 5)
SELECT course_name, fee,
       ROW_NUMBER() OVER (ORDER BY fee DESC) AS row_no
FROM courses
ORDER BY row_no;


-- =====================================================================
-- PART D | The first three: a numbered list under a name
-- =====================================================================

-- D1  MEANT TO FAIL. Wanted: the three best students. A function
--     with OVER is worked out after WHERE has done its work, so
--     WHERE cannot test it.
--     Expect: ERROR: window functions are not allowed in WHERE
SELECT student_name, marks FROM students
WHERE ROW_NUMBER() OVER (ORDER BY marks DESC NULLS LAST) <= 3;

-- D2  The way that works: the numbered list gets a name with WITH.
--     For the statement below it, row_no is a column like any
--     other, and WHERE can test it.
--     Expect: 3 rows, 3 columns (Meena 91 and 1, Priya 88 and 2, Anu
--     82 and 3)
WITH ranked AS (
    SELECT student_name, marks,
           ROW_NUMBER() OVER (ORDER BY marks DESC NULLS LAST) AS row_no
    FROM students
)
SELECT student_name, marks, row_no
FROM ranked
WHERE row_no <= 3
ORDER BY row_no;

-- D3  TRY IT YOURSELF: the two cheapest courses. A numbered list
--     of the courses comes first, as in D2. The lower part lets
--     only two of its lines through.
--     Expect: 2 rows, 2 columns (Excel 2500.00, Statistics 3999.99)
WITH ranked AS (
    SELECT course_name, fee,
           ROW_NUMBER() OVER (ORDER BY fee) AS row_no
    FROM courses
)
SELECT course_name, fee
FROM ranked
WHERE row_no <= 2
ORDER BY row_no;


-- =====================================================================
-- PART E | RANK and DENSE_RANK: one number for equal values
-- =====================================================================

-- E1  ROW_NUMBER by age, the oldest student first. John and Deepa
--     are both 22. One of them is given 3 and the other 4.
--     PostgreSQL decides between them, and no rule says how.
--     Expect: 12 rows, 3 columns (Vikram 1, Arjun 2, the two students
--     of 22 on 3 and 4 ... Nisha 12)
SELECT student_name, age,
       ROW_NUMBER() OVER (ORDER BY age DESC) AS row_no
FROM students
ORDER BY row_no;

-- E2  RANK() gives equal values the same number. After two lines
--     with a 3 the next number is 5: the 4 is left out.
--     Expect: 12 rows, 3 columns (Vikram 1, Arjun 2, Deepa 3, John 3,
--     Rahul 5, Ravi 5, Kavya 7, Meena 7, Priya 7, Anu 10, Sara 10,
--     Nisha 12)
SELECT student_name, age,
       RANK() OVER (ORDER BY age DESC) AS age_rank
FROM students
ORDER BY age_rank, student_name;

-- E3  DENSE_RANK() gives equal values the same number as well, and
--     leaves no number out.
--     Expect: 12 rows, 3 columns (Vikram 1, Arjun 2, Deepa 3, John 3,
--     Rahul 4, Ravi 4, Kavya 5, Meena 5, Priya 5, Anu 6, Sara 6,
--     Nisha 7)
SELECT student_name, age,
       DENSE_RANK() OVER (ORDER BY age DESC) AS dense_no
FROM students
ORDER BY dense_no, student_name;

-- E4  TRY IT YOURSELF: the three functions side by side, over the
--     same order.
--     Expect: 12 rows, 5 columns (the three numbers read 1 1 1, then
--     2 2 2, 3 3 3, 4 3 3, 5 5 4 ... 12 12 7)
SELECT student_name, age,
       ROW_NUMBER() OVER (ORDER BY age DESC) AS row_no,
       RANK()       OVER (ORDER BY age DESC) AS age_rank,
       DENSE_RANK() OVER (ORDER BY age DESC) AS dense_no
FROM students
ORDER BY row_no;


-- =====================================================================
-- PART O | OPTIONAL — only if you have time
-- =====================================================================

-- O1  A name defined with WITH may be used more than once. Here it
--     is read behind FROM, and once more by a subquery in the
--     WHERE, the kind that Part A of class 11 began with.
--     Expect: 1 row, 2 columns (Chennai 78.75)
WITH city_marks AS (
    SELECT city, ROUND(AVG(marks), 2) AS city_average
    FROM students
    GROUP BY city
)
SELECT city, city_average
FROM city_marks
WHERE city_average = (SELECT MAX(city_average) FROM city_marks);

-- O2  The headings can be listed in brackets behind the name. The
--     SELECT inside then needs no AS.
--     Expect: 2 rows, 2 columns (Chennai 4, Mumbai 3)
WITH city_sizes (city, student_count) AS (
    SELECT city, COUNT(*)
    FROM students
    GROUP BY city
)
SELECT city, student_count
FROM city_sizes
WHERE student_count >= 3
ORDER BY student_count DESC;

-- O3  MEANT TO FAIL. best reads city_marks, and city_marks is only
--     defined below it. A name can be read by what follows it,
--     and not by what stands above it.
--     Expect: ERROR: relation "city_marks" does not exist
WITH best AS (
    SELECT MAX(city_average) AS best_average
    FROM city_marks
),
city_marks AS (
    SELECT city, ROUND(AVG(marks), 2) AS city_average
    FROM students
    GROUP BY city
)
SELECT best_average FROM best;

-- O4  TRAP. This WITH defines a name that a table already bears,
--     and PostgreSQL reports no error. Inside the brackets,
--     students is still the table with its 12 rows. In the last
--     line the same word means the 4 rows defined above it. A
--     name of your own invention avoids the confusion.
--     Expect: 1 row, 1 column (4)
WITH students AS (
    SELECT * FROM students
    WHERE city = 'Chennai'
)
SELECT COUNT(*) AS how_many FROM students;

-- O5  A report in three named steps: the enrollments of each
--     course, the fee income they bring, and the total. The last
--     SELECT sets each income against the total.
--     Expect: 3 rows, 3 columns (Python 12001.00 and 48.0, Databases
--     9000.00 and 36.0, Statistics 3999.99 and 16.0)
WITH course_counts AS (
    SELECT course_id, COUNT(*) AS enrolled
    FROM enrollments
    GROUP BY course_id
),
income AS (
    SELECT c.course_name, n.enrolled * c.fee AS fee_income
    FROM courses AS c
    JOIN course_counts AS n ON c.course_id = n.course_id
),
total AS (
    SELECT SUM(fee_income) AS all_income
    FROM income
)
SELECT course_name, fee_income,
       ROUND(fee_income * 100 / all_income, 1) AS percent
FROM income
CROSS JOIN total
ORDER BY fee_income DESC;

-- O6  TRAP. C2 without NULLS LAST. In a descending order an empty
--     cell comes first, so the student without marks is number 1.
--     Expect: 12 rows, 3 columns (Kavya 1, Meena 2, Priya 3 ... Ravi
--     12)
SELECT student_name, marks,
       ROW_NUMBER() OVER (ORDER BY marks DESC) AS row_no
FROM students
ORDER BY row_no;

-- O7  A ranking of groups: the cities ranked by their number of
--     students. The counting is done first, and RANK then works
--     on the five counts.
--     Expect: 5 rows, 3 columns (Chennai 1, Mumbai 2, Bangalore 3,
--     Delhi 3, Pune 5)
SELECT city, COUNT(*) AS student_count,
       RANK() OVER (ORDER BY COUNT(*) DESC) AS size_rank
FROM students
GROUP BY city
ORDER BY size_rank, city;


-- =====================================================================
-- PRACTICE | Answers for the task list at the end of the notes
-- =====================================================================
-- Try each task yourself before you read its answer here.
-- Tasks 1, 2 and 14 need no query; their answers are in the notes.

-- P3  Expect: 5 rows, 4 columns (Rahul, John, Arjun, Deepa, Vikram)
WITH city_ages AS (
    SELECT city, ROUND(AVG(age), 2) AS average_age
    FROM students
    GROUP BY city
)
SELECT s.student_name, s.city, s.age, c.average_age
FROM students AS s
JOIN city_ages AS c ON s.city = c.city
WHERE s.age > c.average_age
ORDER BY s.student_id;

-- P4  Expect: 8 rows, 1 column (Meena, John, Arjun, Priya, Kavya,
--     Deepa, Vikram, Nisha)
WITH enrolled AS (
    SELECT student_id FROM enrollments
)
SELECT student_name FROM students
WHERE student_id NOT IN (SELECT student_id FROM enrolled)
ORDER BY student_id;

-- P5  Expect: 2 rows, 3 columns (Databases 4500.00 with 2, Python
--     6000.50 with 2)
WITH course_counts AS (
    SELECT course_id, COUNT(*) AS enrolled
    FROM enrollments
    GROUP BY course_id
),
fee_level AS (
    SELECT ROUND(AVG(fee), 2) AS average_fee
    FROM courses
)
SELECT c.course_name, c.fee, n.enrolled
FROM courses AS c
JOIN course_counts AS n ON c.course_id = n.course_id
CROSS JOIN fee_level AS f
WHERE c.fee > f.average_fee
ORDER BY c.course_id;

-- P6  Expect: 1 row, 2 columns (Bangalore 46.50)
WITH city_marks AS (
    SELECT city, ROUND(AVG(marks), 2) AS city_average
    FROM students
    GROUP BY city
),
lowest AS (
    SELECT MIN(city_average) AS lowest_average
    FROM city_marks
)
SELECT city, city_average
FROM city_marks
CROSS JOIN lowest
WHERE city_average = lowest_average;

-- P7  The name is read twice. Five lines beside five lines.
--     Expect: 1 row, 1 column (25)
WITH city_list AS (
    SELECT city FROM students GROUP BY city
)
SELECT COUNT(*) AS pairs
FROM city_list AS a
CROSS JOIN city_list AS b;

-- P8  Expect: 12 rows, 3 columns (Anu 1, Rahul 2, Meena 3 ... Nisha
--     12)
SELECT student_name, joined_on,
       ROW_NUMBER() OVER (ORDER BY joined_on) AS row_no
FROM students
ORDER BY row_no;

-- P9  Expect: 6 rows, 2 columns (Farhan 1, Geetha 2, Harish 3, Imran
--     4, Lakshmi 5, Usha 6)
SELECT trainer_name,
       ROW_NUMBER() OVER (ORDER BY trainer_name) AS row_no
FROM trainers
ORDER BY row_no;

-- P10 Expect: 3 rows, 2 columns (Nisha 2026-12-10, Vikram 2026-12-07,
--     Deepa 2026-12-03)
WITH ranked AS (
    SELECT student_name, joined_on,
           ROW_NUMBER() OVER (ORDER BY joined_on DESC) AS row_no
    FROM students
)
SELECT student_name, joined_on
FROM ranked
WHERE row_no <= 3
ORDER BY row_no;

-- P11 Expect: 1 row, 2 columns (Sara 74)
WITH ranked AS (
    SELECT student_name, marks,
           ROW_NUMBER() OVER (ORDER BY marks DESC NULLS LAST) AS row_no
    FROM students
)
SELECT student_name, marks
FROM ranked
WHERE row_no = 5;

-- P12 Expect: 12 rows, 3 columns (Nisha 1, Anu 2, Sara 2, Kavya 4,
--     Meena 4, Priya 4, Rahul 7, Ravi 7, Deepa 9, John 9, Arjun 11,
--     Vikram 12)
SELECT student_name, age,
       RANK() OVER (ORDER BY age) AS age_rank
FROM students
ORDER BY age_rank, student_name;

-- P13 Three ages, and four students who have them.
--     Expect: 4 rows, 3 columns (Vikram 24, Arjun 23, Deepa 22, John
--     22)
WITH ranked AS (
    SELECT student_name, age,
           DENSE_RANK() OVER (ORDER BY age DESC) AS dense_no
    FROM students
)
SELECT student_name, age, dense_no
FROM ranked
WHERE dense_no <= 3
ORDER BY dense_no, student_name;

-- P15 Expect: 5 rows, 3 columns (Chennai 1, Delhi 2, Mumbai 3,
--     Bangalore 4, Pune 5)
WITH city_marks AS (
    SELECT city, ROUND(AVG(marks), 2) AS city_average
    FROM students
    GROUP BY city
)
SELECT city, city_average,
       RANK() OVER (ORDER BY city_average DESC NULLS LAST) AS city_rank
FROM city_marks
ORDER BY city_rank;

