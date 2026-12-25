-- =====================================================================
--  SQL CLASS 12  |  Subqueries - Part 2, and WITH
--  The statements from class, in order, each with what to expect.
--  Curriculum class 12: the SELECT in brackets of class 11 turns up
--  in two more places, in the SELECT list and behind FROM. Then it
--  is lifted out of the statement, written on top of it, and given
--  a name with the word WITH.
-- =====================================================================
--  HOW TO USE THIS FILE
--  1. Run class12_setup.sql first. It builds the five tables of class
--     11 again: students 12 rows, courses 5, enrollments 5, trainers
--     6, branches 4. If yours are intact, you can do without it.
--  2. Open this file in the Query Tool (folder icon -> Open File).
--  3. Select ONE statement with the mouse and press F5.
--  4. Compare what you see with the "Expect" line above it.
--
--  NOTHING IN THIS FILE CHANGES A TABLE. Every statement only reads,
--  so you can run them in any order and as often as you like.
--
--  TWO STATEMENTS IN PARTS A TO D ARE MEANT TO FAIL: B1 and C2.
--  After each of them comes the way that works.
--
--  A STATEMENT THAT BEGINS WITH THE WORD WITH IS ONE STATEMENT. It
--  runs from WITH down to the semicolon, and all of it has to be
--  selected before F5. The lower half alone asks for a name that
--  nobody has defined.
--
--  PART A finishes class 11. PART D is a first look at WITH, and
--  class 13 goes on with it.
--
--  SHORT ON TIME? The core is Parts A to D. Part O is optional. After
--  it come the answers to the practice tasks in the notes.
-- =====================================================================


-- =====================================================================
-- PART A | A subquery or a join? (the end of class 11)
-- =====================================================================

-- A1  Start from what you know: B4 of class 11, the students who
--     have an enrollment. Anu has two of them and is listed once.
--     Expect: 4 rows, 2 columns (1 Anu, 2 Rahul, 5 Sara, 8 Ravi)
SELECT student_id, student_name FROM students
WHERE student_id IN (SELECT student_id FROM enrollments)
ORDER BY student_id;

-- A2  The same question put to the join of class 8. A join has a
--     line for every enrollment, so Anu is in it twice.
--     Expect: 5 rows, 1 column (Anu, Anu, Rahul, Sara, Ravi)
SELECT s.student_name
FROM students AS s
JOIN enrollments AS e ON s.student_id = e.student_id
ORDER BY s.student_id;

-- A3  TRY IT YOURSELF: whose course is an online one? Wanted are
--     the names of those students. A subquery may hold a subquery
--     of its own. Begin with the brackets that hold no further
--     brackets: they give the online courses. One level up come
--     the numbers of the students enrolled in them, and the first
--     line turns those numbers into names.
--     Expect: 3 rows, 1 column (Anu, Sara, Ravi)
SELECT student_name FROM students
WHERE student_id IN (SELECT student_id FROM enrollments
                     WHERE course_id IN (SELECT course_id FROM courses
                                         WHERE is_online))
ORDER BY student_id;


-- =====================================================================
-- PART B | A subquery in the SELECT list
-- =====================================================================

-- B1  MEANT TO FAIL. Wanted: every student with the marks and, in a
--     third column, the average of all marks. AVG turns twelve
--     lines into one, and the two names in front of it ask for
--     twelve. Class 6 got this message for the column city.
--     Expect: ERROR: column "students.student_name" must appear in
--     the GROUP BY clause or be used in an aggregate function
SELECT student_name, marks, AVG(marks) FROM students;

-- B2  The way that works: the average comes from a SELECT of its
--     own, in brackets, written as the third entry of the list.
--     It returns one value, and that value is shown in every line.
--     Expect: 12 rows, 3 columns (66.45 beside every student)
SELECT student_name, marks,
       (SELECT ROUND(AVG(marks), 2) FROM students) AS class_average
FROM students
ORDER BY student_id;

-- B3  Upgrade: the value can go into a calculation. Marks minus
--     average shows how far above or below the average a student
--     lies. Kavya has no marks, so her difference is empty too.
--     Expect: 12 rows, 3 columns (Anu 15.55, Rahul 0.55, Meena 24.55,
--     John -21.45 ... Nisha -17.45)
SELECT student_name, marks,
       marks - (SELECT ROUND(AVG(marks), 2) FROM students) AS difference
FROM students
ORDER BY student_id;

-- B4  TRY IT YOURSELF: every course with its fee and, beside it,
--     the fee of the dearest course.
--     Expect: 5 rows, 3 columns (6000.50 beside every course)
SELECT course_name, fee,
       (SELECT MAX(fee) FROM courses) AS highest_fee
FROM courses
ORDER BY course_id;


-- =====================================================================
-- PART C | A subquery behind FROM
-- =====================================================================

-- C1  Start from what you know: the average marks of each city, as
--     in class 6. The answer is a small table of its own, with
--     five lines and two columns.
--     Expect: 5 rows, 2 columns (Bangalore 46.50, Chennai 78.75,
--     Delhi 66.50, Mumbai 63.33, Pune empty)
SELECT city, ROUND(AVG(marks), 2) AS city_average
FROM students
GROUP BY city
ORDER BY city;

-- C2  MEANT TO FAIL. Wanted: the highest of those five averages.
--     One of these functions cannot be written inside another.
--     Expect: ERROR: aggregate function calls cannot be nested
SELECT MAX(AVG(marks)) FROM students GROUP BY city;

-- C3  The way that works: the SELECT of C1 goes behind FROM, in
--     brackets, and is given a name there. The statement around
--     it reads the five lines like a table and takes the MAX of
--     one of their columns.
--     Expect: 1 row, 1 column (78.75)
SELECT MAX(city_average) AS best_average
FROM (SELECT city, ROUND(AVG(marks), 2) AS city_average
      FROM students
      GROUP BY city) AS city_marks;

-- C4  What a table allows is allowed here as well: a WHERE on the
--     new column, and a sort.
--     Expect: 3 rows, 2 columns (Chennai 78.75, Delhi 66.50, Mumbai
--     63.33)
SELECT city, city_average
FROM (SELECT city, ROUND(AVG(marks), 2) AS city_average
      FROM students
      GROUP BY city) AS city_marks
WHERE city_average > 60
ORDER BY city_average DESC;

-- C5  TRY IT YOURSELF: the average size of a city, counted in
--     students. The size of each city comes first, and the AVG
--     of the five sizes follows.
--     Expect: 1 row, 1 column (2.40)
SELECT ROUND(AVG(student_count), 2) AS students_per_city
FROM (SELECT city, COUNT(*) AS student_count
      FROM students
      GROUP BY city) AS city_sizes;


-- =====================================================================
-- PART D | WITH: the subquery gets a name (a first look)
-- =====================================================================

-- D1  C4 once more, written with WITH. The SELECT that stood behind
--     FROM now stands on top, under the name city_marks. The
--     statement below it reads that name like a table.
--     Expect: 3 rows, 2 columns (the answer of C4)
WITH city_marks AS (
    SELECT city, ROUND(AVG(marks), 2) AS city_average
    FROM students
    GROUP BY city
)
SELECT city, city_average
FROM city_marks
WHERE city_average > 60
ORDER BY city_average DESC;


-- =====================================================================
-- PART O | OPTIONAL — only if you have time
-- =====================================================================

-- O1  A subquery in the SELECT list may mention the row beside
--     which it stands, like the subquery of D2 in class 11. It is
--     then worked out afresh for every student: how many courses
--     has this one joined?
--     Expect: 12 rows, 2 columns (Anu 2; Rahul, Sara and Ravi 1; the
--     other eight 0)
SELECT s.student_name,
       (SELECT COUNT(*) FROM enrollments AS e
        WHERE e.student_id = s.student_id) AS courses_joined
FROM students AS s
ORDER BY s.student_id;

-- O2  The value from the subquery inside a longer calculation: the
--     marks as a percentage of the highest marks.
--     Expect: 12 rows, 3 columns (Anu 90.1, Rahul 73.6, Meena 100.0
--     ... Nisha 53.8)
SELECT student_name, marks,
       ROUND(marks * 100.0 / (SELECT MAX(marks) FROM students), 1)
           AS percent_of_top
FROM students
ORDER BY student_id;

-- O3  A subquery behind JOIN. A SELECT in brackets can be joined
--     like a table: every student beside the average of his or
--     her own city, and only the students who lie above it.
--     Expect: 7 rows, 4 columns (Anu, Rahul, Meena, Sara, Arjun,
--     Priya, Deepa)
SELECT s.student_name, s.city, s.marks, c.city_average
FROM students AS s
JOIN (SELECT city, ROUND(AVG(marks), 2) AS city_average
      FROM students
      GROUP BY city) AS c ON s.city = c.city
WHERE s.marks > c.city_average
ORDER BY s.student_id;


-- =====================================================================
-- PRACTICE | Answers for the task list at the end of the notes
-- =====================================================================
-- Try each task yourself before you read its answer here.
-- Tasks 1, 2 and 14 need no query; their answers are in the notes.

-- P3  The brackets that hold no further brackets return one value,
--     the number of the course called Databases.
--     Expect: 2 rows, 1 column (Anu and Ravi)
SELECT student_name FROM students
WHERE student_id IN (SELECT student_id FROM enrollments
                     WHERE course_id = (SELECT course_id FROM courses
                                        WHERE course_name = 'Databases'))
ORDER BY student_id;

-- P4  Expect: 12 rows, 3 columns (20.75 beside every student)
SELECT student_name, age,
       (SELECT ROUND(AVG(age), 2) FROM students) AS average_age
FROM students
ORDER BY student_id;

-- P5  Expect: 5 rows, 3 columns (Databases 59.90, Python 1560.40,
--     Statistics -440.11, Excel -1940.10, Tableau 759.90)
SELECT course_name, fee,
       fee - (SELECT ROUND(AVG(fee), 2) FROM courses) AS difference
FROM courses
ORDER BY course_id;

-- P6  Expect: 11 rows, 3 columns (Meena 0, Priya 3, Anu 9 ... Ravi
--     56)
SELECT student_name, marks,
       (SELECT MAX(marks) FROM students) - marks AS behind_the_top
FROM students
WHERE marks IS NOT NULL
ORDER BY behind_the_top;

-- P7  The subquery returns one line for each city.
--     Expect: 1 row, 1 column (5)
SELECT COUNT(*) AS cities
FROM (SELECT city FROM students GROUP BY city) AS city_list;

-- P8  MIN passes over the empty average of Pune.
--     Expect: 1 row, 1 column (46.50)
SELECT MIN(city_average) AS lowest_average
FROM (SELECT city, ROUND(AVG(marks), 2) AS city_average
      FROM students
      GROUP BY city) AS city_marks;

-- P9  Expect: 2 rows, 2 columns (Chennai 4, Mumbai 3)
SELECT city, student_count
FROM (SELECT city, COUNT(*) AS student_count
      FROM students
      GROUP BY city) AS city_sizes
WHERE student_count >= 3
ORDER BY student_count DESC;

-- P10 Expect: 1 row, 1 column (2)
SELECT MAX(enrolled) AS most_enrollments
FROM (SELECT course_id, COUNT(*) AS enrolled
      FROM enrollments
      GROUP BY course_id) AS course_counts;

-- P11 Three of the five lines pass the test: Chennai, Delhi and
--     Mumbai.
--     Expect: 1 row, 1 column (3)
SELECT COUNT(*) AS cities_above_60
FROM (SELECT city, AVG(marks) AS city_average
      FROM students
      GROUP BY city) AS city_marks
WHERE city_average > 60;

-- P12 A subquery in the list and a subquery behind FROM in one
--     statement.
--     Expect: 5 rows, 3 columns (66.45 beside every city)
SELECT city, city_average,
       (SELECT ROUND(AVG(marks), 2) FROM students) AS class_average
FROM (SELECT city, ROUND(AVG(marks), 2) AS city_average
      FROM students
      GROUP BY city) AS city_marks
ORDER BY city;

-- P13 P9 with WITH.
--     Expect: 2 rows, 2 columns (Chennai 4, Mumbai 3)
WITH city_sizes AS (
    SELECT city, COUNT(*) AS student_count
    FROM students
    GROUP BY city
)
SELECT city, student_count
FROM city_sizes
WHERE student_count >= 3
ORDER BY student_count DESC;

-- P15 In Mumbai the two figures differ by exactly 25.
--     Expect: 2 rows, 2 columns (Chennai 28, Delhi 43)
WITH city_summary AS (
    SELECT city, MIN(marks) AS lowest, MAX(marks) AS highest
    FROM students
    GROUP BY city
)
SELECT city, highest - lowest AS spread
FROM city_summary
WHERE highest - lowest > 25
ORDER BY city;
