-- =====================================================================
--  SQL CLASS 11  |  Subqueries - Part 1
--  The statements from class, in order, each with what to expect.
--  Curriculum class 11: a SELECT in brackets inside another SELECT.
--  Such a SELECT is called a subquery. It supplies what a WHERE
--  needs: one value for a comparison, a list for IN, or the yes or
--  no that EXISTS asks for.
-- =====================================================================
--  HOW TO USE THIS FILE
--  1. Run class11_setup.sql first. It builds the five tables of class
--     10 again: students 12 rows, courses 5, enrollments 5, trainers
--     6, branches 4. If yours are intact, you can do without it.
--  2. Open this file in the Query Tool (folder icon -> Open File).
--  3. Select ONE statement with the mouse and press F5.
--  4. Compare what you see with the "Expect" line above it.
--
--  NOTHING IN THIS FILE CHANGES A TABLE. Every statement is a SELECT,
--  so you can run them in any order and as often as you like.
--
--  TWO STATEMENTS IN PARTS A TO D ARE MEANT TO FAIL: A2 and B2. The
--  statement after each of them shows the way that works.
--
--  ONE STATEMENT IS MARKED TRAP: C2. It runs without any error and
--  returns no line at all, where one course was expected. C3 puts
--  it right.
--
--  A TIP: a subquery is a complete SELECT. To see what it returns,
--  select just the text between its brackets and press F5. This
--  works in Parts A to C. From D2 on, the subquery mentions the
--  statement around it and cannot run alone.
--
--  A statement has ONE semicolon, at its very end. None is written
--  inside the brackets.
--
--  SHORT ON TIME? The core is Parts A to D. Part O is optional. After
--  it come the answers to the practice tasks in the notes.
-- =====================================================================


-- =====================================================================
-- PART A | A subquery that returns one value
-- =====================================================================

-- A1  Start from what you know: the average of the marks (class 6).
--     Expect: 1 row, 1 column (66.45)
SELECT ROUND(AVG(marks), 2) AS average FROM students;

-- A2  MEANT TO FAIL. Wanted: the students whose marks lie above that
--     average. WHERE examines the rows one at a time, and a single
--     row has no average. Class 6 ended on this message.
--     Expect: ERROR: aggregate functions are not allowed in WHERE
SELECT student_name, marks FROM students
WHERE marks > AVG(marks);

-- A3  The way that works: the average is worked out by a SELECT of
--     its own, written in brackets at the place where the figure is
--     needed. PostgreSQL runs the SELECT in brackets first. Then it
--     compares the marks of each student with the figure that came
--     back.
--     Expect: 6 rows, 2 columns (Meena 91, Priya 88, Anu 82, Deepa
--     79, Sara 74, Rahul 67)
SELECT student_name, marks FROM students
WHERE marks > (SELECT AVG(marks) FROM students)
ORDER BY marks DESC;

-- A4  A subquery behind an equals sign: who holds the highest marks?
--     Class 6 had the figure 91 from MAX, but not the student it
--     belongs to.
--     Expect: 1 row, 2 columns (Meena, 91)
SELECT student_name, marks FROM students
WHERE marks = (SELECT MAX(marks) FROM students);

-- A5  TRY IT YOURSELF: the courses that cost more than the average
--     course does.
--     Expect: 3 rows, 2 columns (Python 6000.50, Tableau 5200.00,
--     Databases 4500.00)
SELECT course_name, fee FROM courses
WHERE fee > (SELECT AVG(fee) FROM courses)
ORDER BY fee DESC;


-- =====================================================================
-- PART B | IN: a list supplied by a subquery
-- =====================================================================

-- B1  Start from what you know: IN with a list typed by hand, as in
--     class 5. The four cities are the cities of the branches.
--     Expect: 9 rows, 2 columns (every student except Arjun, Ravi
--     and Kavya)
SELECT student_name, city FROM students
WHERE city IN ('Chennai', 'Mumbai', 'Delhi', 'Hyderabad')
ORDER BY student_id;

-- B2  MEANT TO FAIL. The cities are to come from the branches table,
--     and the comparison is written as in Part A. An equals sign
--     compares with one value. This subquery returns four.
--     Expect: ERROR: more than one row returned by a subquery used as
--     an expression
SELECT student_name, city FROM students
WHERE city = (SELECT city FROM branches);

-- B3  The way that works: IN takes a list, and the subquery writes
--     the list. When a branch is opened or closed, B1 has to be
--     typed again. This statement stays as it is.
--     Expect: 9 rows, 2 columns (the answer of B1)
SELECT student_name, city FROM students
WHERE city IN (SELECT city FROM branches)
ORDER BY student_id;

-- B4  A list of numbers: the students who have an enrollment. The
--     subquery returns five numbers. Anu's 1 is among them twice,
--     and Anu is in the answer once. IN only asks whether a number
--     is in the list.
--     Expect: 4 rows, 2 columns (1 Anu, 2 Rahul, 5 Sara, 8 Ravi)
SELECT student_id, student_name FROM students
WHERE student_id IN (SELECT student_id FROM enrollments)
ORDER BY student_id;

-- B5  TRY IT YOURSELF: the students who have joined Python, which is
--     course 2. The subquery gets a WHERE of its own.
--     Expect: 2 rows, 1 column (Anu and Rahul)
SELECT student_name FROM students
WHERE student_id IN (SELECT student_id FROM enrollments
                     WHERE course_id = 2)
ORDER BY student_id;


-- =====================================================================
-- PART C | NOT IN, and an empty cell in the list
-- =====================================================================

-- C1  NOT IN returns the rows whose value is absent from the list:
--     the students without an enrollment. Class 10 could give their
--     numbers. Here the names come along.
--     Expect: 8 rows, 2 columns (3 Meena, 4 John, 6 Arjun, 7 Priya,
--     9 Kavya, 10 Deepa, 11 Vikram, 12 Nisha)
SELECT student_id, student_name FROM students
WHERE student_id NOT IN (SELECT student_id FROM enrollments)
ORDER BY student_id;

-- C2  TRAP. Wanted: the courses that have no trainer. There is one,
--     Tableau. The answer is empty. The list that comes from
--     trainers holds 1, 2, 3, 4 and two empty cells. What an empty
--     cell stands for is not known, so of no course can it be said
--     for certain that its number is missing from this list.
--     Expect: 0 rows, 1 column
SELECT course_name FROM courses
WHERE course_id NOT IN (SELECT course_id FROM trainers);

-- C3  Put right: the subquery keeps the empty cells out of its list.
--     Expect: 1 row, 1 column (Tableau)
SELECT course_name FROM courses
WHERE course_id NOT IN (SELECT course_id FROM trainers
                        WHERE course_id IS NOT NULL);


-- =====================================================================
-- PART D | EXISTS: is there at least one row?
-- =====================================================================

-- D1  EXISTS is true when its subquery returns one row or more. This
--     subquery returns the five rows of enrollments, whichever
--     student is being examined. So EXISTS is true twelve times.
--     Expect: 12 rows, 1 column
SELECT student_name FROM students
WHERE EXISTS (SELECT * FROM enrollments);

-- D2  Upgrade: the subquery now mentions s.student_id, the number of
--     the student in the statement around it. That makes it another
--     question for each student: has this one an enrollment?
--     Expect: 4 rows, 2 columns (1 Anu, 2 Rahul, 5 Sara, 8 Ravi)
SELECT s.student_id, s.student_name
FROM students AS s
WHERE EXISTS (SELECT * FROM enrollments AS e
              WHERE e.student_id = s.student_id)
ORDER BY s.student_id;

-- D3  NOT EXISTS: the students for whom the subquery comes back
--     without a row.
--     Expect: 8 rows, 2 columns (the eight students of C1)
SELECT s.student_id, s.student_name
FROM students AS s
WHERE NOT EXISTS (SELECT * FROM enrollments AS e
                  WHERE e.student_id = s.student_id)
ORDER BY s.student_id;

-- D4  The question of C2 once more, asked with NOT EXISTS. A row of
--     trainers with an empty course_id is a row that does not fit
--     any course, and nothing more. It spoils nothing here.
--     Expect: 1 row, 1 column (Tableau)
SELECT c.course_name
FROM courses AS c
WHERE NOT EXISTS (SELECT * FROM trainers AS t
                  WHERE t.course_id = c.course_id);


-- =====================================================================
-- PART O | OPTIONAL — only if you have time
-- =====================================================================

-- O1  A subquery may read another table than the statement around
--     it: the students who came to the institute before the first
--     enrollment was made.
--     Expect: 9 rows, 2 columns (Anu 2026-11-02 ... Kavya 2026-11-27)
SELECT student_name, joined_on FROM students
WHERE joined_on < (SELECT MIN(enrolled_on) FROM enrollments)
ORDER BY joined_on;

-- O2  The second highest marks: the highest among the marks that lie
--     below the highest. Class 5 reached this figure with LIMIT and
--     OFFSET.
--     Expect: 1 row, 1 column (88)
SELECT MAX(marks) AS second_highest FROM students
WHERE marks < (SELECT MAX(marks) FROM students);

-- O3  The trap of C2 in one line, without any table. 5 is not among
--     1, 2, 3 and 4. With a NULL added to the list, the answer is
--     no longer true. It is empty.
--     Expect: 1 row, 2 columns (true and an empty cell)
SELECT 5 NOT IN (1, 2, 3, 4) AS without_null,
       5 NOT IN (1, 2, 3, 4, NULL) AS with_null;

-- O4  NOT IN on text: the students who live in a city that has no
--     branch.
--     Expect: 3 rows, 2 columns (Arjun and Ravi in Bangalore, Kavya
--     in Pune)
SELECT student_name, city FROM students
WHERE city NOT IN (SELECT city FROM branches)
ORDER BY student_id;

-- O5  MEANT TO FAIL. A subquery behind IN has to return one column.
--     The star returns all four columns of enrollments.
--     Expect: ERROR: subquery has too many columns
SELECT student_name FROM students
WHERE student_id IN (SELECT * FROM enrollments);

-- O6  An EXISTS that is false for everybody. Course 5 has no
--     enrollment, so the subquery returns no row, and no student is
--     returned either.
--     Expect: 0 rows, 1 column
SELECT student_name FROM students
WHERE EXISTS (SELECT * FROM enrollments WHERE course_id = 5);

-- O7  The same table inside and outside the brackets, under two
--     aliases as in the self join of class 9: the trainers who are
--     the mentor of at least one colleague.
--     Expect: 3 rows, 1 column (Lakshmi, Farhan, Geetha)
SELECT t.trainer_name
FROM trainers AS t
WHERE EXISTS (SELECT * FROM trainers AS junior
              WHERE junior.mentor_id = t.trainer_id)
ORDER BY t.trainer_id;


-- =====================================================================
-- PRACTICE | Answers for the task list at the end of the notes
-- =====================================================================
-- Try each task yourself before you read its answer here.
-- Tasks 1, 2 and 14 need no query; their answers are in the notes.

-- P3  Expect: 6 rows, 2 columns (Anu 19, Meena 20, Sara 19, Priya 20,
--     Kavya 20, Nisha 18)
SELECT student_name, age FROM students
WHERE age < (SELECT AVG(age) FROM students)
ORDER BY student_id;

-- P4  Expect: 1 row, 2 columns (Excel, 2500.00)
SELECT course_name, fee FROM courses
WHERE fee = (SELECT MIN(fee) FROM courses);

-- P5  The subquery returns one value because one student is called
--     Sara: her 74.
--     Expect: 6 rows, 2 columns (Rahul 67, Vikram 63, Arjun 58, Nisha
--     49, John 45, Ravi 35)
SELECT student_name, marks FROM students
WHERE marks < (SELECT marks FROM students WHERE student_name = 'Sara')
ORDER BY marks DESC;

-- P6  Expect: 3 rows, 2 columns (Statistics 2027-01-28, Excel
--     2027-02-22, Tableau 2027-03-01)
SELECT course_name, starts_on FROM courses
WHERE starts_on > (SELECT starts_on FROM courses
                   WHERE course_name = 'Python')
ORDER BY starts_on;

-- P7  With NOT IN the figure would be 3.
--     Expect: 1 row, 1 column (9)
SELECT COUNT(*) AS in_a_branch_city FROM students
WHERE city IN (SELECT city FROM branches);

-- P8  Expect: 3 rows, 1 column (Databases, Python, Statistics)
SELECT course_name FROM courses
WHERE course_id IN (SELECT course_id FROM enrollments)
ORDER BY course_id;

-- P9  IN leaves out Usha and Imran. Their course_id is empty, and
--     an empty cell is never found in a list.
--     Expect: 2 rows, 1 column (Lakshmi and Geetha)
SELECT trainer_name FROM trainers
WHERE course_id IN (SELECT course_id FROM courses
                    WHERE is_online)
ORDER BY trainer_id;

-- P10 Expect: 2 rows, 1 column (Excel and Tableau)
SELECT course_name FROM courses
WHERE course_id NOT IN (SELECT course_id FROM enrollments)
ORDER BY course_id;

-- P11 The statement in the task returns nothing, because the list
--     of mentor numbers holds an empty cell, that of Lakshmi. This
--     is the corrected form.
--     Expect: 3 rows, 1 column (Harish, Usha, Imran)
SELECT trainer_name FROM trainers
WHERE trainer_id NOT IN (SELECT mentor_id FROM trainers
                         WHERE mentor_id IS NOT NULL)
ORDER BY trainer_id;

-- P12 Expect: 4 rows, 1 column (Databases, Python, Statistics, Excel)
SELECT c.course_name
FROM courses AS c
WHERE EXISTS (SELECT * FROM trainers AS t
              WHERE t.course_id = c.course_id)
ORDER BY c.course_id;

-- P13 Expect: 4 rows, 2 columns (Meena 91, Priya 88, Deepa 79, Vikram
--     63)
SELECT s.student_name, s.marks
FROM students AS s
WHERE s.marks >= 60
  AND NOT EXISTS (SELECT * FROM enrollments AS e
                  WHERE e.student_id = s.student_id)
ORDER BY s.marks DESC;

-- P15 Two subqueries in one WHERE, tied together with AND.
--     Expect: 3 rows, 2 columns (Anu 82, Sara 74, Rahul 67)
SELECT student_name, marks FROM students
WHERE marks > (SELECT AVG(marks) FROM students)
  AND student_id IN (SELECT student_id FROM enrollments)
ORDER BY marks DESC;
