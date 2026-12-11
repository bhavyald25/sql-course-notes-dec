-- =====================================================================
--  SQL CLASS 3  |  PostgreSQL Data Types
--  The statements from class, in order, each with what to expect.
--  Curriculum class 3: every column has a type. Today: text, numbers,
--  true/false, dates, and conversions between types.
-- =====================================================================
--  HOW TO USE THIS FILE
--  1. Run class3_setup.sql first (it rebuilds the students table).
--  2. Open this file in the Query Tool (folder icon -> Open File).
--  3. Select ONE statement with the mouse and press F5.
--  4. Compare what you see with the "Expect" line above it.
--  Go in order: A3 and A4 create the courses table that the rest of
--  the file reads.
--
--  SEVEN STATEMENTS IN PARTS A TO F ARE MEANT TO FAIL. Each one tries
--  to store or convert a wrong value, and PostgreSQL refuses it. They
--  are marked MEANT TO FAIL. Six of them are INSERTs with course_id 9,
--  so if a 9 ever shows up in the courses table, one of them went
--  through by mistake. A refused statement changes nothing.
--
--  SHORT ON TIME? The core is Parts A to F. Part O near the end is
--  optional. The answers to the practice tasks are at the very end.
-- =====================================================================


-- =====================================================================
-- PART A | Types you already know, and a table with three new ones
-- =====================================================================

-- A1  Data check: the students table from the setup file.
--     pgAdmin prints each column's type in small letters below its
--     heading in Data Output (integer, character varying).
--     Expect: 8 rows, 4 columns (student_id, student_name, city, age)
SELECT * FROM students;

-- A2  Start from what you know: + adds numbers, || joins text.
--     The digits are the same on both sides. The quotes make the
--     difference: 25 is a number, '25' is text.
--     Expect: 1 row, 2 columns: as_numbers = 26, as_text = 251
SELECT 25 + 1 AS as_numbers, '25' || '1' AS as_text;

-- A3  A courses table in which every column has a type that suits it.
--     INT and VARCHAR you have met. New today:
--       NUMERIC(8,2)  numbers with a decimal point, here for money
--       BOOLEAN       true or false
--       DATE          a calendar date
--     Expect: Messages: CREATE TABLE
CREATE TABLE courses (
    course_id   INT,
    course_name VARCHAR(20),
    seats       INT,
    fee         NUMERIC(8,2),
    is_online   BOOLEAN,
    starts_on   DATE
);

-- A4  Four courses. Look at how each kind of value is written: text
--     and dates inside single quotes, numbers and TRUE / FALSE bare.
--     Expect: Messages: INSERT 0 4
INSERT INTO courses (course_id, course_name, seats, fee, is_online, starts_on)
VALUES
(1, 'Databases',  25, 4500.00, TRUE,  '2027-01-11'),
(2, 'Python',     30, 6000.50, FALSE, '2027-01-18'),
(3, 'Statistics', 40, 3999.99, TRUE,  '2027-01-28'),
(4, 'Excel',      15, 2500.00, FALSE, '2027-02-22');

-- A5  Read it back. Look at the last two columns: the booleans appear
--     as true / false, and the dates as year-month-day.
--     Expect: 4 rows, 6 columns
SELECT * FROM courses;

-- A6  MEANT TO FAIL. seats is an INT column, and 'thirty' is a word.
--     The column list has two names, so the bracket has two values.
--     Expect: ERROR: invalid input syntax for type integer: "thirty"
INSERT INTO courses (course_id, seats) VALUES (9, 'thirty');


-- =====================================================================
-- PART B | Text columns
-- =====================================================================

-- B1  LENGTH counts the characters in a piece of text. The longest
--     name so far has 10; the column has room for 20.
--     Expect: 4 rows, 2 columns; letters shows 9, 6, 10, 5
SELECT course_name, LENGTH(course_name) AS letters FROM courses;

-- B2  MEANT TO FAIL. This name has 25 characters (spaces count too),
--     and VARCHAR(20) stops at 20. The whole row is refused; the name
--     is not cut short.
--     Expect: ERROR: value too long for type character varying(20)
INSERT INTO courses (course_id, course_name)
VALUES (9, 'Advanced Machine Learning');

-- B3  Number or text? 044 is the dialling code for Chennai. Typed as a
--     number it loses its leading zero. Typed as text it is kept
--     exactly. Codes, phone numbers and PIN codes are text.
--     Expect: 1 row, 2 columns: as_number = 44, as_text = 044
SELECT 044 AS as_number, '044' AS as_text;


-- =====================================================================
-- PART C | Number columns
-- =====================================================================

-- C1  Start from what you know: last class you wrote age + 1.
--     Division works too, but look at the odd numbers. Both sides are
--     whole numbers, so the answer is whole as well: 25 / 2 comes out
--     as 12, with no .5.
--     Expect: 4 rows, 3 columns; half shows 12, 15, 20, 7
SELECT course_name, seats, seats / 2 AS half FROM courses;

-- C2  MEANT TO FAIL. The biggest number an INT can hold is
--     2147483647 (a little over 2 billion). A ten-digit mobile number
--     such as 9876543210 is bigger than that.
--     Expect: ERROR: integer out of range
INSERT INTO courses (course_id, seats) VALUES (9, 9876543210);

-- C3  fee is NUMERIC(8,2), so it keeps the paise exactly. Add 18% GST
--     by multiplying by 1.18. The answer comes with four decimals.
--     Expect: 4 rows, 3 columns; with_gst shows 5310.0000, 7080.5900,
--     4719.9882, 2950.0000
SELECT course_name, fee, fee * 1.18 AS with_gst FROM courses;

-- C4  Upgrade: ROUND(value, 2) keeps two decimals.
--     Expect: 4 rows, 3 columns; with_gst shows 5310.00, 7080.59,
--     4719.99, 2950.00
SELECT course_name, fee, ROUND(fee * 1.18, 2) AS with_gst FROM courses;

-- C5  MEANT TO FAIL. In NUMERIC(8,2) the 8 counts every digit and the
--     2 says how many sit after the point. So 6 are left in front, and
--     the largest fee is 999999.99. This value needs 7 in front.
--     Expect: ERROR: numeric field overflow
INSERT INTO courses (course_id, fee) VALUES (9, 1234567.89);


-- =====================================================================
-- PART D | Yes/no columns
-- =====================================================================

-- D1  A BOOLEAN column holds true or false, and NOT gives the opposite
--     value. Here the opposite of online means taught in a classroom.
--     Expect: 4 rows, 3 columns; in_classroom is the opposite of
--     is_online in every row
SELECT course_name, is_online, NOT is_online AS in_classroom FROM courses;

-- D2  MEANT TO FAIL. 'maybe' is neither true nor false.
--     Expect: ERROR: invalid input syntax for type boolean: "maybe"
INSERT INTO courses (course_id, is_online) VALUES (9, 'maybe');


-- =====================================================================
-- PART E | Date columns
-- =====================================================================

-- E1  A date plus a whole number moves that many days forward. Month
--     ends are handled for you: check the rows for Statistics and
--     Excel, which start late in January and late in February.
--     Expect: 4 rows, 3 columns; a_week_later shows 2027-01-18,
--     2027-01-25, 2027-02-04, 2027-03-01
SELECT course_name, starts_on, starts_on + 7 AS a_week_later FROM courses;

-- E2  Upgrade: one date minus another gives the number of days between
--     them. CURRENT_DATE is today's date, taken from your computer.
--     Expect: 4 rows, 3 columns. The numbers change every day.
--     On 10 Dec 2026 days_to_go shows 32, 39, 49, 74.
SELECT course_name, starts_on, starts_on - CURRENT_DATE AS days_to_go
FROM courses;

-- E3  MEANT TO FAIL. February has no 30th day, so this is not a date.
--     Expect: ERROR: date/time field value out of range: "2027-02-30"
INSERT INTO courses (course_id, starts_on) VALUES (9, '2027-02-30');

-- E4  DATE holds a day. TIMESTAMP holds a day and a time together.
--     NOW() gives this very moment as a timestamp.
--     Expect: 1 row, 2 columns: today's date, then the date with the
--     time (in India the time is followed by +05:30)
SELECT CURRENT_DATE AS today, NOW() AS right_now;


-- =====================================================================
-- PART F | Converting a value to another type (casting)
-- =====================================================================

-- F1  value::TYPE converts a value. '25' is text; '25'::INT is 25 as
--     a number, and now the + does arithmetic. Compare with A2.
--     Expect: 1 row: answer = 26
SELECT '25'::INT + 1 AS answer;

-- F2  The same conversion, spelled the long way. Other database
--     products write a cast as CAST(... AS ...) too; the :: form is
--     PostgreSQL's own shorthand.
--     Expect: 1 row: answer = 26
SELECT CAST('25' AS INT) + 1 AS answer;

-- F3  Upgrade: cast a column. This repairs the lost half from C1.
--     seats::NUMERIC is seats with a decimal point, so the division
--     keeps its decimals (PostgreSQL shows 16 of them).
--     Expect: 4 rows, 4 columns; whole_half shows 12, 15, 20, 7 and
--     exact_half shows 12.5, 15.0, 20.0, 7.5 followed by zeros
SELECT course_name, seats, seats / 2 AS whole_half,
       seats::NUMERIC / 2 AS exact_half
FROM courses;

-- F4  The other direction: a fee as whole rupees. Casting to INT
--     rounds to the nearest whole number; it does not chop.
--     Expect: 4 rows, 3 columns; whole_rupees shows 4500, 6001, 4000,
--     2500
SELECT course_name, fee, fee::INT AS whole_rupees FROM courses;

-- F5  Text to date. Two pieces of quoted text cannot be subtracted,
--     but two dates can. The answer is the gap in days between
--     10 Dec 2026 and 1 Jan 2027.
--     Expect: 1 row: days = 22
SELECT '2027-01-01'::DATE - '2026-12-10'::DATE AS days;

-- F6  MEANT TO FAIL. A cast works only when the text really is a
--     number. Words are not.
--     Expect: ERROR: invalid input syntax for type integer: "twenty five"
SELECT 'twenty five'::INT;


-- =====================================================================
-- PART O | OPTIONAL — only if you have time
-- =====================================================================

-- O1  Make room for the long name from B2. ALTER TABLE can also change
--     a column's type. Going from 20 to 50 characters is always safe.
--     Expect: Messages: ALTER TABLE
ALTER TABLE courses ALTER COLUMN course_name TYPE VARCHAR(50);

-- O2  The 25-character name fits now.
--     Expect: Messages: INSERT 0 1
INSERT INTO courses (course_id, course_name, seats, fee, is_online, starts_on)
VALUES (5, 'Advanced Machine Learning', 20, 7500.00, TRUE, '2027-03-01');

-- O3  Five courses.
--     Expect: 5 rows, 6 columns
SELECT * FROM courses;

-- O4  PostgreSQL understands several spellings of true and false.
--     Expect: 1 row, 4 columns: true, false, true, false
SELECT 'yes'::BOOLEAN AS a, 'no'::BOOLEAN AS b,
       '1'::BOOLEAN AS c, '0'::BOOLEAN AS d;

-- O5  Why money is NUMERIC. NUMERIC is exact. FLOAT is a faster type
--     that keeps numbers only approximately, which is fine for
--     measurements and wrong for money.
--     Expect: 1 row, 2 columns: exact_sum = 0.3,
--     float_sum = 0.30000000000000004
SELECT 0.1 + 0.2 AS exact_sum, 0.1::FLOAT + 0.2::FLOAT AS float_sum;

-- O6  TIMESTAMP is a date and a time together; TIME is a time alone.
--     Expect: 1 row, 2 columns: 2027-01-11 18:30:00 and 18:30:00
SELECT '2027-01-11 18:30'::TIMESTAMP AS first_class,
       '18:30'::TIME AS class_time;

-- O7  Ask PostgreSQL what type a value has.
--     Expect: 1 row, 4 columns: integer, numeric, date,
--     timestamp with time zone
SELECT pg_typeof(7 / 2) AS a, pg_typeof(7::NUMERIC / 2) AS b,
       pg_typeof(CURRENT_DATE) AS c, pg_typeof(NOW()) AS d;


-- =====================================================================
-- PRACTICE | Answers for the task list at the end of the notes
-- =====================================================================
-- Try each task yourself before you read its answer here.
-- Tasks 1 and 4 need no query; their answers are in the notes.

-- P2  Both numbers are whole, so the .5 is dropped.
--     Expect: 1 row: answer = 2
SELECT 10 / 4 AS answer;

-- P3  Expect: 1 row, 2 columns: joined = 104, added = 14
SELECT '10' || '4' AS joined, 10 + 4 AS added;

-- P5  Expect: 8 rows, 3 columns; half_age shows 9, 10, 10, 11, 9, 11,
--     10, 10
SELECT student_name, age, age / 2 AS half_age FROM students;

-- P6  Expect: 8 rows, 3 columns; half_age shows 9.5, 10.5, 10.0, 11.0,
--     9.5, 11.5, 10.0, 10.5
SELECT student_name, age, ROUND(age::NUMERIC / 2, 1) AS half_age
FROM students;

-- P7  Expect: Messages: CREATE TABLE
CREATE TABLE books (
    book_id      INT,
    title        VARCHAR(40),
    price        NUMERIC(6,2),
    in_stock     BOOLEAN,
    published_on DATE
);

-- P8  Expect: Messages: INSERT 0 3
INSERT INTO books (book_id, title, price, in_stock, published_on) VALUES
(1, 'SQL for Beginners', 349.00, TRUE,  '2024-03-15'),
(2, 'Python Made Easy',  499.50, TRUE,  '2025-07-01'),
(3, 'Excel Shortcuts',   199.99, FALSE, '2023-11-20');

-- P9  Expect: 3 rows, 3 columns; sale_price shows 314.10, 449.55,
--     179.99
SELECT title, price, ROUND(price * 0.90, 2) AS sale_price FROM books;

-- P10 Expect: 3 rows, 3 columns; a_month_later shows 2024-04-14,
--     2025-07-31, 2023-12-20
SELECT title, published_on, published_on + 30 AS a_month_later FROM books;

-- P11 Expect: 3 rows, 3 columns; whole_rupees shows 349, 500, 200
SELECT title, price, price::INT AS whole_rupees FROM books;

-- P12 MEANT TO FAIL. NUMERIC(6,2) stops at 9999.99.
--     Expect: ERROR: numeric field overflow
INSERT INTO books (book_id, price) VALUES (9, 12345.67);

-- P13 MEANT TO FAIL. There is no month 13.
--     Expect: ERROR: date/time field value out of range: "2025-13-01"
INSERT INTO books (book_id, published_on) VALUES (9, '2025-13-01');

-- P14 Expect: 1 row: days = 164
SELECT '2027-01-26'::DATE - '2026-08-15'::DATE AS days;

-- P15 Expect: Messages: DROP TABLE
DROP TABLE books;
