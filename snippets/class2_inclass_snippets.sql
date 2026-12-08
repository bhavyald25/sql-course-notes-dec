-- =====================================================================
--  SQL CLASS 2  |  Basic Queries & DDL Commands
--  Every statement we run in class, in order, with what to expect.
--  Curriculum class 2: read a table properly with SELECT, then build
--  and change your OWN table with CREATE, ALTER and DROP.
-- =====================================================================
--  HOW TO USE THIS FILE
--  1. Run class2_setup.sql first (it rebuilds the students table).
--  2. Open this file in the Query Tool (folder icon -> Open File).
--  3. Highlight ONE statement and press F5.
--  4. Compare what you see with the "Expect" line above it.
--  Run them in order: Part C makes the courses table that D and E use.
--
--  SHORT ON TIME? Core today = Parts A, B, C, D, E. Part O at the end
--  is optional (CREATE TABLE AS, the safe IF EXISTS forms, a first
--  UPDATE and DELETE); do it only if time allows.
-- =====================================================================


-- =====================================================================
-- PART A | Reading a table with SELECT (your first real queries)
-- =====================================================================

-- A1  The whole students table. SELECT starts a lookup, the star asks
--     for every column, and FROM names the table to look in.
--     Expect: 8 rows, 4 columns (student_id, student_name, city, age)
SELECT * FROM students;

-- A2  Two columns only: write their names where the star was.
--     Expect: 8 rows, 2 columns (student_name, city)
SELECT student_name, city FROM students;

-- A3  Capital and small letters make no difference to command words
--     or to names, so this is the SAME request as A2.
--     Expect: 8 rows, 2 columns (headings come back lower-case:
--     student_name, city)
select Student_Name, City from Students;


-- =====================================================================
-- PART B | Shaping what you read (still just SELECT)
-- =====================================================================

-- B1  AS puts your own heading on a column of the answer (an alias).
--     The stored column keeps its name.
--     Expect: 8 rows, 2 columns headed name, years
SELECT student_name AS name, age AS years FROM students;

-- B2  DISTINCT lists every different city a single time. Eight
--     students live in four cities between them.
--     Expect: 4 rows (Bangalore, Chennai, Delhi, Mumbai, in some order)
SELECT DISTINCT city FROM students;

-- B3  Arithmetic inside SELECT. Each row shows its age plus one in an
--     extra column, which AS calls next_year. Stored ages do not change.
--     Expect: 8 rows, 3 columns; next_year is age + 1 (Anu 19 -> 20)
SELECT student_name, age, age + 1 AS next_year FROM students;

-- B4  Two upright bars || join pieces of text end to end.
--     Expect: 8 rows, 1 column "who": "Anu from Chennai", "Rahul from
--     Mumbai", ...
SELECT student_name || ' from ' || city AS who FROM students;


-- =====================================================================
-- PART C | Make your OWN table (DDL: CREATE)
-- =====================================================================

-- C1  A new table needs a name and, for each column, a name and a
--     type. INT takes whole numbers; VARCHAR(50) takes text of at most
--     50 characters. Class 3 goes through the other types.
--     Expect: Messages: CREATE TABLE (no rows in Data Output)
CREATE TABLE courses (
    course_id   INT,
    course_name VARCHAR(50),
    credits     INT
);

-- C2  INSERT adds rows: the column list first, then one bracket of
--     values per row. Text is quoted; numbers are not.
--     Expect: Messages: INSERT 0 3
INSERT INTO courses (course_id, course_name, credits) VALUES
(1, 'Databases',  4),
(2, 'Python',     3),
(3, 'Statistics', 3);

-- C3  Look at what you made. The same SELECT works on any table.
--     Expect: 3 rows, 3 columns (course_id, course_name, credits)
SELECT * FROM courses;


-- =====================================================================
-- PART D | Change a table's shape (DDL: ALTER)
-- =====================================================================

-- D1  One more column for the table. Rows that are already there have
--     nothing to put in it.
--     Expect: Messages: ALTER TABLE
ALTER TABLE courses ADD COLUMN department VARCHAR(30);

-- D1b  See it: department is there, with null in all three rows.
--      Expect: 3 rows, 4 columns; department is blank (null) everywhere
SELECT * FROM courses;

-- D2  A new name for the credits column. Its numbers are not affected.
--     Expect: Messages: ALTER TABLE
ALTER TABLE courses RENAME COLUMN credits TO credit_hours;

-- D3  Take the department column out again. Whatever it held is
--     discarded.
--     Expect: Messages: ALTER TABLE
ALTER TABLE courses DROP COLUMN department;

-- D3b  Look again: department is gone, credits is now credit_hours.
--      Expect: 3 rows, 3 columns (course_id, course_name, credit_hours)
SELECT * FROM courses;


-- =====================================================================
-- PART E | Remove rows, and remove the table (DDL: TRUNCATE, DROP)
-- =====================================================================
-- Three commands remove things. They differ in how much they take:
--   DELETE   - some rows, the ones you pick (picking needs WHERE, class 5)
--   TRUNCATE - every row in one go; the table and its columns remain
--   DROP     - the table itself

-- E1  Clear out all three rows. The table is not removed.
--     Expect: Messages: TRUNCATE TABLE
TRUNCATE TABLE courses;

-- E1b  Check: three headings and nothing under them.
--      Expect: 0 rows, 3 columns
SELECT * FROM courses;

-- E2  Now delete the table itself.
--     Expect: Messages: DROP TABLE
DROP TABLE courses;

-- E3  Ask for the table once more. This statement is MEANT TO FAIL,
--     and the error shows that E2 worked.
--     Expect: ERROR: relation "courses" does not exist
SELECT * FROM courses;


-- =====================================================================
-- PART O | OPTIONAL — only if you have time
-- =====================================================================

-- O1  Make a table straight from a query's result with CREATE TABLE AS.
--     (WHERE picks rows; we do WHERE properly in class 5. Here it keeps
--     students aged 21 or more.)
--     Expect: Messages: SELECT 4  (Rahul, John, Arjun, Ravi)
CREATE TABLE seniors AS
SELECT * FROM students WHERE age >= 21;

-- O2  Read it.
--     Expect: 4 rows, 4 columns
SELECT * FROM seniors;

-- O3  The SAFE remover: DROP TABLE IF EXISTS never errors, even when the
--     table is already gone. Run it twice: the second run is still fine.
--     Expect: Messages: DROP TABLE  (and on a second run: NOTICE, OK)
DROP TABLE IF EXISTS seniors;

-- O4  The SAFE maker: CREATE TABLE IF NOT EXISTS skips the build if the
--     table is already there, instead of failing.
--     Expect: Messages: CREATE TABLE
CREATE TABLE IF NOT EXISTS notes (id INT, note VARCHAR(100));

-- O5  A first look at changing rows: UPDATE edits them and DELETE
--     removes them. Each needs WHERE to say which rows are meant
--     (class 5). Put one row in, change it, then remove it.
--     Expect: Messages: INSERT 0 1
INSERT INTO notes (id, note) VALUES (1, 'first note');

-- O6  Change that row's text.
--     Expect: Messages: UPDATE 1
UPDATE notes SET note = 'changed note' WHERE id = 1;

-- O7  Remove that row. The empty table stays.
--     Expect: Messages: DELETE 1
DELETE FROM notes WHERE id = 1;

-- O8  Tidy up the optional table.
--     Expect: Messages: DROP TABLE
DROP TABLE IF EXISTS notes;
