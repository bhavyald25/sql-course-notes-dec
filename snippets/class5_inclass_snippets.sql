-- =====================================================================
--  SQL CLASS 5  |  Data Filtering & Sorting
--  The statements from class, in order, each with what to expect.
--  Curriculum class 5: choosing rows with WHERE, putting them in
--  order with ORDER BY, and taking a part of the answer with LIMIT
--  and OFFSET.
-- =====================================================================
--  HOW TO USE THIS FILE
--  1. Run class5_setup.sql first (students: 12 rows, courses: 5 rows,
--     enrollments: 5 rows).
--  2. Open this file in the Query Tool (folder icon -> Open File).
--  3. Select ONE statement with the mouse and press F5.
--  4. Compare what you see with the "Expect" line above it.
--
--  NOTHING IN PARTS A TO F CHANGES A TABLE. Every statement is a
--  SELECT, so you can run them in any order and as often as you like.
--
--  THREE STATEMENTS ARE MARKED TRAP (A3, B3 and D3). A trap runs
--  without any error and still gives a wrong or empty answer. The
--  statement after it shows the correct way.
--
--  Longer statements are written on two or three lines. Select all
--  the lines of a statement, down to its semicolon, before F5.
--
--  SHORT ON TIME? The core is Parts A to F. Part O is optional. After
--  it come the answers to the practice tasks in the notes.
-- =====================================================================


-- =====================================================================
-- PART A | WHERE: asking for some of the rows
-- =====================================================================

-- A1  Data check: the students table of class 5. Twelve students now,
--     plus the columns marks (a score from 0 to 100) and joined_on
--     (a date). Find the one empty marks cell.
--     Expect: 12 rows, 6 columns
SELECT * FROM students;

-- A2  Start from what you know: A1 gave back every row. Add WHERE and
--     a test, and only the rows that pass the test come back.
--     Expect: 4 rows, 6 columns (Anu, Meena, Deepa, Vikram)
SELECT * FROM students WHERE city = 'Chennai';

-- A3  TRAP. The same request with a small c. No error appears, and no
--     row either: inside quotes, 'chennai' and 'Chennai' are two
--     different pieces of text.
--     Expect: 0 rows
SELECT * FROM students WHERE city = 'chennai';

-- A4  A test on a number column. The signs are the ones you met with
--     CHECK in class 4. Here: older than 21.
--     Expect: 4 rows, 2 columns (John 22, Arjun 23, Deepa 22, Vikram 24)
SELECT student_name, age FROM students WHERE age > 21;

-- A5  Upgrade: one more character, >= in place of >. The two students
--     who are exactly 21 join the list.
--     Expect: 6 rows, 2 columns (Rahul and Ravi are added)
SELECT student_name, age FROM students WHERE age >= 21;

-- A6  A test on a date column. A date goes in quotes, year first. For
--     dates, >= reads "on or after".
--     Expect: 3 rows, 2 columns (Deepa, Vikram, Nisha)
SELECT student_name, joined_on FROM students
WHERE joined_on >= '2026-12-01';

-- A7  TRY IT YOURSELF before reading the answer below. Which courses
--     have a fee under 5000? List each one's name and fee. The table
--     to read is courses.
--     Expect: 3 rows, 2 columns (Databases, Statistics, Excel)
SELECT course_name, fee FROM courses WHERE fee < 5000;


-- =====================================================================
-- PART B | Two tests in one WHERE: AND, OR
-- =====================================================================

-- B1  AND: a row must pass both tests. Chennai has four students, and
--     two of them are older than 20.
--     Expect: 2 rows, 3 columns (Deepa 22, Vikram 24)
SELECT student_name, city, age FROM students
WHERE city = 'Chennai' AND age > 20;

-- B2  OR: passing one of the tests is enough. Write the column name on
--     both sides of OR.
--     Expect: 7 rows, 3 columns (4 from Chennai, 3 from Mumbai)
SELECT student_name, city, age FROM students
WHERE city = 'Chennai' OR city = 'Mumbai';

-- B3  TRAP. The idea: students from Chennai or Mumbai who are older
--     than 20. PostgreSQL works out AND before OR, so the age test is
--     applied to Mumbai only. Two Chennai students of 19 and 20 get in.
--     Expect: 5 rows, 3 columns
SELECT student_name, city, age FROM students
WHERE city = 'Chennai' OR city = 'Mumbai' AND age > 20;

-- B4  The cure is a pair of brackets. What stands inside brackets is
--     worked out first.
--     Expect: 3 rows, 3 columns (Rahul 21, Deepa 22, Vikram 24)
SELECT student_name, city, age FROM students
WHERE (city = 'Chennai' OR city = 'Mumbai') AND age > 20;


-- =====================================================================
-- PART C | Shorter ways to write a test: IN, BETWEEN, LIKE
-- =====================================================================

-- C1  IN: the value may be any one from a list. This is B2 again in
--     fewer words.
--     Expect: 7 rows, 2 columns
SELECT student_name, city FROM students
WHERE city IN ('Chennai', 'Mumbai');

-- C2  BETWEEN: from one value to another. Both end values count, so
--     an age of exactly 20 is inside the range, and so is 22.
--     Expect: 7 rows, 2 columns (three aged 20, two aged 21, two aged 22)
SELECT student_name, age FROM students WHERE age BETWEEN 20 AND 22;

-- C3  LIKE compares text with a pattern. The sign % stands for any
--     letters, or for none. Read 'A%' as: the name begins with A.
--     Expect: 2 rows, 1 column (Anu, Arjun)
SELECT student_name FROM students WHERE student_name LIKE 'A%';

-- C4  With % on both sides, the letters in the middle may sit anywhere
--     in the name.
--     Expect: 2 rows, 1 column (Meena, Deepa)
SELECT student_name FROM students WHERE student_name LIKE '%ee%';

-- C5  TRY IT YOURSELF: the names that end in the letter a.
--     Expect: 6 rows, 1 column (Meena, Sara, Priya, Kavya, Deepa, Nisha)
SELECT student_name FROM students WHERE student_name LIKE '%a';


-- =====================================================================
-- PART D | Empty cells: IS NULL
-- =====================================================================

-- D1  Who passed the entry test? The pass mark is 50.
--     Expect: 8 rows, 2 columns
SELECT student_name, marks FROM students WHERE marks >= 50;

-- D2  And who did not pass? Add this count to the one from D1:
--     8 + 3 = 11. The table has 12 students. One is on neither list.
--     Expect: 3 rows, 2 columns (John 45, Ravi 35, Nisha 49)
SELECT student_name, marks FROM students WHERE marks < 50;

-- D3  TRAP. Kavya's marks cell is empty (NULL). Looking for her with
--     the = sign finds nobody, and gives no error.
--     Expect: 0 rows
SELECT student_name, marks FROM students WHERE marks = NULL;

-- D4  An empty cell is found with the words IS NULL.
--     Expect: 1 row, 2 columns (Kavya)
SELECT student_name, marks FROM students WHERE marks IS NULL;

-- D5  TRY IT YOURSELF: list the students whose marks cell is filled.
--     Expect: 11 rows, 2 columns
SELECT student_name, marks FROM students WHERE marks IS NOT NULL;


-- =====================================================================
-- PART E | ORDER BY: the rows in the order you choose
-- =====================================================================

-- E1  ORDER BY goes at the end and names the column to sort on. Text
--     is sorted from A to Z.
--     Expect: 12 rows, 2 columns (Anu first, Vikram last)
SELECT student_name, city FROM students ORDER BY student_name;

-- E2  DESC after the column turns the order round: largest first.
--     Several students have the same age. Which of them comes first
--     is left open.
--     Expect: 12 rows, 2 columns (ages 24, 23, 22, 22, 21, 21, 20, 20,
--     20, 19, 19, 18)
SELECT student_name, age FROM students ORDER BY age DESC;

-- E3  Upgrade: a second column, after a comma, settles the equal
--     ages. Among students of one age the names now run from A to Z.
--     DESC applies to age alone.
--     Expect: 12 rows, 2 columns (Vikram, Arjun, Deepa, John, Rahul,
--     Ravi, Kavya, Meena, Priya, Anu, Sara, Nisha)
SELECT student_name, age FROM students ORDER BY age DESC, student_name;

-- E4  Best marks first. Look at the top line of the answer before you
--     look at anything else.
--     Expect: 12 rows, 2 columns (Kavya, with no marks, comes first)
SELECT student_name, marks FROM students ORDER BY marks DESC;

-- E5  In a sort, PostgreSQL counts an empty cell as larger than any
--     number. NULLS LAST sends the empty cells to the bottom.
--     Expect: 12 rows, 2 columns (Meena 91 first, Kavya last)
SELECT student_name, marks FROM students ORDER BY marks DESC NULLS LAST;

-- E6  WHERE and ORDER BY in one statement. WHERE is written first.
--     Expect: 4 rows, 2 columns (Meena 91, Anu 82, Deepa 79, Vikram 63)
SELECT student_name, marks FROM students
WHERE city = 'Chennai'
ORDER BY marks DESC;


-- =====================================================================
-- PART F | LIMIT and OFFSET: a part of the answer
-- =====================================================================

-- F1  LIMIT 5 stops the answer after five rows. With no ORDER BY in
--     the statement there is no saying which five you will get.
--     Expect: 5 rows, 6 columns
SELECT * FROM students LIMIT 5;

-- F2  Sort first, then cut: the three best marks.
--     Expect: 3 rows, 2 columns (Meena 91, Priya 88, Anu 82)
SELECT student_name, marks FROM students
ORDER BY marks DESC NULLS LAST
LIMIT 3;

-- F3  With OFFSET 3 the answer starts at the fourth row of the sorted
--     list. LIMIT 3 takes that row and two more: places 4, 5 and 6.
--     Expect: 3 rows, 2 columns (Deepa 79, Sara 74, Rahul 67)
SELECT student_name, marks FROM students
ORDER BY marks DESC NULLS LAST
LIMIT 3 OFFSET 3;

-- F4  A favourite interview question: the second highest marks. Pass
--     over one row, take one row.
--     Expect: 1 row, 2 columns (Priya 88)
SELECT student_name, marks FROM students
ORDER BY marks DESC NULLS LAST
LIMIT 1 OFFSET 1;

-- F5  TRY IT YOURSELF: among the students who live in Chennai, who
--     has the highest marks and who comes next? You will need WHERE,
--     ORDER BY and LIMIT, written in that order.
--     Expect: 2 rows, 2 columns (Meena 91, Anu 82)
SELECT student_name, marks FROM students
WHERE city = 'Chennai'
ORDER BY marks DESC
LIMIT 2;


-- =====================================================================
-- PART O | OPTIONAL — only if you have time
-- =====================================================================

-- O1  <> means "not equal to": every student who is not from Chennai.
--     Expect: 8 rows, 2 columns
SELECT student_name, city FROM students WHERE city <> 'Chennai';

-- O2  NOT turns a test round. NOT IN keeps the rows whose value is
--     missing from the list.
--     Expect: 5 rows, 2 columns (Delhi 2, Bangalore 2, Pune 1)
SELECT student_name, city FROM students
WHERE city NOT IN ('Chennai', 'Mumbai');

-- O3  NOT BETWEEN keeps what lies outside the range.
--     Expect: 5 rows, 2 columns (ages 19, 19, 23, 24, 18)
SELECT student_name, age FROM students WHERE age NOT BETWEEN 20 AND 22;

-- O4  In a LIKE pattern the underscore _ stands for exactly one
--     letter. '_a%' reads: any one letter, then an a, then anything.
--     Expect: 4 rows, 1 column (Rahul, Sara, Ravi, Kavya)
SELECT student_name FROM students WHERE student_name LIKE '_a%';

-- O5  A pattern written 'a%', all in small letters, matches no name
--     here, since LIKE is exact about capitals. ILIKE is PostgreSQL's
--     LIKE that pays no attention to capitals.
--     Expect: 2 rows, 1 column (Anu, Arjun)
SELECT student_name FROM students WHERE student_name ILIKE 'a%';

-- O6  You can sort on a value that is worked out. LENGTH comes from
--     class 3. Longest names first, and A to Z among equal lengths.
--     Expect: 12 rows, 2 columns (Vikram 6 first, Anu 3 last)
SELECT student_name, LENGTH(student_name) AS letters FROM students
ORDER BY letters DESC, student_name;

-- O7  An OFFSET that goes past the last row is no error. The answer
--     is simply empty.
--     Expect: 0 rows
SELECT student_id, student_name FROM students
ORDER BY student_id
LIMIT 5 OFFSET 15;


-- =====================================================================
-- PRACTICE | Answers for the task list at the end of the notes
-- =====================================================================
-- Try each task yourself before you read its answer here.
-- Tasks 1 and 10 need no query; their answers are in the notes.

-- P2  Expect: 2 rows, 6 columns (John, Priya)
SELECT * FROM students WHERE city = 'Delhi';

-- P3  Expect: 3 rows, 2 columns (Anu 19, Sara 19, Nisha 18)
SELECT student_name, age FROM students WHERE age < 20;

-- P4  Expect: 4 rows, 2 columns (Anu, Rahul, Meena, John)
SELECT student_name, joined_on FROM students
WHERE joined_on < '2026-11-10';

-- P5  Written with OR.
--     Expect: 3 rows, 2 columns (Arjun, Ravi, Kavya)
SELECT student_name, city FROM students
WHERE city = 'Bangalore' OR city = 'Pune';

-- P5b Written with IN. The same three rows.
--     Expect: 3 rows, 2 columns
SELECT student_name, city FROM students
WHERE city IN ('Bangalore', 'Pune');

-- P6  Expect: 2 rows, 2 columns (Rahul 67, Sara 74)
SELECT student_name, marks FROM students
WHERE city = 'Mumbai' AND marks >= 60;

-- P7  Expect: 3 rows, 2 columns (John 45, Arjun 58, Nisha 49)
SELECT student_name, marks FROM students WHERE marks BETWEEN 40 AND 60;

-- P8  Expect: 2 rows, 1 column (Rahul, Ravi)
SELECT student_name FROM students WHERE student_name LIKE 'R%';

-- P9  Ten rows, not eleven. Meena has 91, so she is out. Kavya has no
--     marks, and an empty cell passes no test with <> either.
--     Expect: 10 rows, 2 columns
SELECT student_name, marks FROM students WHERE marks <> 91;

-- P11 Expect: 5 rows, 1 column (Bangalore, Chennai, Delhi, Mumbai, Pune)
SELECT DISTINCT city FROM students ORDER BY city;

-- P12 Expect: 5 rows, 2 columns (Excel 2500.00 first, Python 6000.50
--     last)
SELECT course_name, fee FROM courses ORDER BY fee;

-- P13 Expect: 3 rows, 2 columns (Databases, Statistics, Tableau)
SELECT course_name, starts_on FROM courses
WHERE is_online = TRUE
ORDER BY starts_on;

-- P14 Expect: 3 rows, 2 columns (Vikram 24, Arjun 23, Deepa 22)
SELECT student_name, age FROM students
ORDER BY age DESC, student_name
LIMIT 3;

-- P15 Page 3 holds what is left after two pages of five.
--     Expect: 2 rows, 2 columns (Vikram, Nisha)
SELECT student_id, student_name FROM students
ORDER BY student_id
LIMIT 5 OFFSET 10;
