-- =====================================================================
--  SQL CLASS 16  |  ACID Properties & Exception Handling
--  The statements from class, in order, each with what to expect.
--  Curriculum class 16: the four guarantees of a transaction, known
--  as ACID; SAVEPOINT, which undoes a part of a transaction; and a
--  block that deals with its own error in an EXCEPTION part.
-- =====================================================================
--  HOW TO USE THIS FILE
--  1. Run class16_setup.sql first, even if your tables look intact.
--  2. Open this file in the Query Tool (folder icon -> Open File).
--  3. Select ONE statement with the mouse and press F5.
--  4. Compare what you see with the "Expect" line above it.
--
--  THIS FILE CHANGES YOUR TABLES, as the file of class 15 did. Go
--  through a part from its first statement to its last, and run no
--  statement twice. The figures in the "Expect" lines are only
--  right the first time.
--
--  MOST ANSWERS ARE IN THE MESSAGES TAB AGAIN: a word such as
--  SAVEPOINT or COMMIT, or a line that begins with NOTICE.
--
--  PART B NEEDS A SECOND QUERY TOOL. The comments of Part B say
--  when to open it and what to run in it.
--
--  IN PARTS D AND E A STATEMENT IS A BLOCK. It begins with DO $$,
--  it ends with $$; and it has semicolons inside. Select it from
--  the word DO down to the last $$; before you press F5.
--
--  THREE STATEMENTS IN PARTS A TO E ARE MEANT TO FAIL: A4, C5 and
--  D2.
--
--  IF YOU ARE LOST: run the one word ROLLBACK; and then run
--  class16_setup.sql again. You are back at the start. If the
--  setup does not come to an end, a transaction is still open in
--  your second Query Tool: run ROLLBACK; there.
--
--  SHORT ON TIME? The core is Parts A to E. Part O is optional.
-- =====================================================================


-- =====================================================================
-- PART A | ACID, first half: all or nothing, and no broken rule
-- =====================================================================

-- A1  Start from what you know: one row, read with SELECT. Sara,
--     student 5, has one enrollment, for Statistics (course 3).
--     Expect: 1 row, 4 columns (4, 5, 3, 2026-12-05)
SELECT * FROM enrollments
WHERE student_id = 5;

-- A2  Sara wants Tableau in place of Statistics. Two statements
--     are needed for that, so a transaction is opened.
--     Expect: Messages: BEGIN
BEGIN;

-- A3  First her enrollment for Statistics is removed.
--     Expect: Messages: DELETE 1
DELETE FROM enrollments
WHERE enrollment_id = 4;

-- A4  MEANT TO FAIL. Then the new enrollment. Tableau is course 5,
--     and a 9 was typed. No course has that number, and the
--     foreign key of class 4 refuses the row.
--     Expect: ERROR: insert or update on table "enrollments"
--     violates foreign key constraint "enrollments_course_id_fkey"
INSERT INTO enrollments (enrollment_id, student_id, course_id, enrolled_on)
VALUES (6, 5, 9, '2026-12-29');

-- A5  COMMIT is tried all the same. PostgreSQL will not store one
--     half of a transaction. It ends the transaction, and its
--     answer is the word ROLLBACK.
--     Expect: Messages: ROLLBACK
COMMIT;

-- A6  The row of A1 is back, although A3 had removed it without
--     any error. A for Atomicity: every change of a transaction is
--     stored, or none of them. C for Consistency: a row that
--     breaks a rule of the tables is never stored.
--     Expect: 1 row, 4 columns (4, 5, 3, 2026-12-05)
SELECT * FROM enrollments
WHERE student_id = 5;


-- =====================================================================
-- PART B | ACID, second half: hidden until COMMIT, permanent after it
-- =====================================================================

-- B1  Start from what you know: the fee of Excel.
--     Expect: 1 row, 2 columns (Excel, 2500.00)
SELECT course_name, fee FROM courses
WHERE course_id = 4;

-- B2  Expect: Messages: BEGIN
BEGIN;

-- B3  From now on Excel is to cost 3000.
--     Expect: Messages: UPDATE 1
UPDATE courses SET fee = 3000
WHERE course_id = 4;

-- B4  The Query Tool that made the change can see it.
--     Expect: 1 row, 2 columns (Excel, 3000.00)
SELECT course_name, fee FROM courses
WHERE course_id = 4;

--     NOW A SECOND QUERY TOOL. Leave this tab as it is. Open
--     another Query Tool the way you opened this one: click
--     sql_class in the left panel, then Tools -> Query Tool. Copy
--     the statement of B1 into the new tab and run it there.
--     It shows Excel with 2500.00. To everybody else the fee is
--     the old one, because the change has not been committed.
--     I for Isolation: a transaction that is not finished is
--     hidden from all others. Then come back to this tab.

-- B5  Expect: Messages: COMMIT
COMMIT;

--     THE SECOND QUERY TOOL AGAIN. Run the same statement there
--     once more. This time it shows Excel with 3000.00.
--     D for Durability: what has been committed stays. Every
--     Query Tool finds it, and it will still be in the table
--     after pgAdmin and the computer have been switched off and
--     on again.


-- =====================================================================
-- PART C | SAVEPOINT: undoing a part of a transaction
-- =====================================================================

-- C1  Start from what you know: three courses and their seats.
--     Excel is to grow by 20 seats, which another course gives up.
--     Expect: 3 rows, 2 columns (Statistics 40, Excel 15,
--     Tableau 20)
SELECT course_name, seats FROM courses
WHERE course_id IN (3, 4, 5)
ORDER BY course_id;

-- C2  Expect: Messages: BEGIN
BEGIN;

-- C3  The first half: Excel receives 20 seats.
--     Expect: Messages: UPDATE 1
UPDATE courses SET seats = seats + 20
WHERE course_id = 4;

-- C4  SAVEPOINT puts a mark at this point of the transaction and
--     gives the mark a name. No row is changed by it.
--     Expect: Messages: SAVEPOINT
SAVEPOINT excel_done;

-- C5  MEANT TO FAIL. The second half: the 20 seats are asked of
--     Tableau. It owns exactly 20 and would be left with 0, which
--     the CHECK on seats does not allow.
--     Expect: ERROR: new row for relation "courses" violates check
--     constraint "courses_seats_check"
UPDATE courses SET seats = seats - 20
WHERE course_id = 5;

-- C6  In class 15 nothing but ROLLBACK was possible here, and C3
--     would have been lost with it. ROLLBACK TO SAVEPOINT undoes
--     only what came after the mark. The transaction is usable
--     again, and it is still open.
--     Expect: Messages: ROLLBACK
ROLLBACK TO SAVEPOINT excel_done;

-- C7  A second attempt at the second half: Statistics can spare
--     20 seats.
--     Expect: Messages: UPDATE 1
UPDATE courses SET seats = seats - 20
WHERE course_id = 3;

-- C8  Expect: Messages: COMMIT
COMMIT;

-- C9  C3 has survived the error, and C7 has completed the move.
--     Expect: 3 rows, 2 columns (Statistics 20, Excel 35,
--     Tableau 20)
SELECT course_name, seats FROM courses
WHERE course_id IN (3, 4, 5)
ORDER BY course_id;


-- =====================================================================
-- PART D | A block with an EXCEPTION part
-- =====================================================================

-- D1  DO runs a block: statements between the words BEGIN and END,
--     with two dollar signs in front of the block and two behind
--     it. This BEGIN opens no transaction. It only shows where
--     the block starts. RAISE NOTICE writes a line into the
--     Messages tab.
--     Expect: Messages: DO, and above it the line
--     NOTICE: This line comes from a block.
DO $$
BEGIN
    RAISE NOTICE 'This line comes from a block.';
END $$;

-- D2  MEANT TO FAIL. A block of two statements. The first asks
--     for a course with 0 seats and is refused. The block stops
--     at that point, and its second statement is never reached.
--     Expect: ERROR: new row for relation "courses" violates check
--     constraint "courses_seats_check"
DO $$
BEGIN
    UPDATE courses SET seats = 0 WHERE course_id = 5;
    RAISE NOTICE 'Tableau has no seats left.';
END $$;

-- D3  The block of D2 with an EXCEPTION part. WHEN names a kind
--     of error, and THEN is followed by what is done if that
--     error occurs. A broken CHECK is called check_violation.
--     This time no error is reported.
--     Expect: Messages: DO, and above it the line
--     NOTICE: Refused: a course needs at least one seat.
DO $$
BEGIN
    UPDATE courses SET seats = 0 WHERE course_id = 5;
    RAISE NOTICE 'Tableau has no seats left.';
EXCEPTION
    WHEN check_violation THEN
        RAISE NOTICE 'Refused: a course needs at least one seat.';
END $$;

-- D4  Tableau has its seats as before.
--     Expect: 1 row, 2 columns (Tableau 20)
SELECT course_name, seats FROM courses
WHERE course_id = 5;


-- =====================================================================
-- PART E | A move of seats inside a block
-- =====================================================================

-- E1  Start from what you know: two courses and their seats.
--     Expect: 2 rows, 2 columns (Databases 25, Python 30)
SELECT course_name, seats FROM courses
WHERE course_id IN (1, 2)
ORDER BY course_id;

-- E2  Python is to get 30 seats from Databases, which has 25. The
--     first UPDATE succeeds, the second breaks the CHECK, and the
--     EXCEPTION part takes over.
--     Expect: Messages: DO, and above it the line
--     NOTICE: The move was refused. Nothing was changed.
DO $$
BEGIN
    UPDATE courses SET seats = seats + 30 WHERE course_id = 2;
    UPDATE courses SET seats = seats - 30 WHERE course_id = 1;
    RAISE NOTICE 'Thirty seats were moved.';
EXCEPTION
    WHEN check_violation THEN
        RAISE NOTICE 'The move was refused. Nothing was changed.';
END $$;

-- E3  Python did not keep the 30 seats of the first UPDATE. Before
--     an EXCEPTION part is run, everything that its block had
--     changed is undone, as if a savepoint stood at the BEGIN.
--     Expect: 2 rows, 2 columns (Databases 25, Python 30)
SELECT course_name, seats FROM courses
WHERE course_id IN (1, 2)
ORDER BY course_id;

-- E4  TRY IT YOURSELF: the same block for 10 seats. Databases can
--     spare them, no error occurs, and the EXCEPTION part is not
--     used.
--     Expect: Messages: DO, and above it the line
--     NOTICE: Ten seats were moved.
DO $$
BEGIN
    UPDATE courses SET seats = seats + 10 WHERE course_id = 2;
    UPDATE courses SET seats = seats - 10 WHERE course_id = 1;
    RAISE NOTICE 'Ten seats were moved.';
EXCEPTION
    WHEN check_violation THEN
        RAISE NOTICE 'The move was refused. Nothing was changed.';
END $$;

-- E5  Expect: 2 rows, 2 columns (Databases 15, Python 40)
SELECT course_name, seats FROM courses
WHERE course_id IN (1, 2)
ORDER BY course_id;

-- E6  WHEN OTHERS stands for every kind of error, and SQLERRM
--     holds the text of the error that occurred. The percent
--     sign in the notice is replaced by that text. Anu has two
--     enrollments and cannot be deleted (class 15).
--     Expect: Messages: DO, and above it a line that begins
--     NOTICE: Not done: update or delete on table "students"
DO $$
BEGIN
    DELETE FROM students WHERE student_id = 1;
EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'Not done: %', SQLERRM;
END $$;


-- =====================================================================
-- PART O | OPTIONAL — only if you have time
-- =====================================================================

-- O1  A savepoint also helps after a slip that causes no error.
--     O1 to O8 belong together.
--     Expect: Messages: BEGIN
BEGIN;

-- O2  The paper of Rahul was marked again: 70 in place of 67.
--     Expect: Messages: UPDATE 1
UPDATE students SET marks = 70
WHERE student_id = 2;

-- O3  Expect: Messages: SAVEPOINT
SAVEPOINT rahul_done;

-- O4  TRAP. Ravi was to get 40 marks, and the WHERE is missing.
--     Expect: Messages: UPDATE 12
UPDATE students SET marks = 40;

-- O5  Expect: Messages: ROLLBACK
ROLLBACK TO SAVEPOINT rahul_done;

-- O6  The slip is undone, and the 70 of Rahul is still there.
--     Expect: 2 rows, 2 columns (Rahul 70, Ravi 35)
SELECT student_name, marks FROM students
WHERE student_id IN (2, 8)
ORDER BY student_id;

-- O7  A savepoint is no COMMIT. A plain ROLLBACK goes back to
--     BEGIN, past every savepoint.
--     Expect: Messages: ROLLBACK
ROLLBACK;

-- O8  Expect: 2 rows, 2 columns (Rahul 67, Ravi 35)
SELECT student_name, marks FROM students
WHERE student_id IN (2, 8)
ORDER BY student_id;

-- O9  MEANT TO FAIL. A savepoint needs a transaction around it.
--     Expect: ERROR: SAVEPOINT can only be used in transaction blocks
SAVEPOINT alone;

-- O10 An EXCEPTION part may hold several WHEN lines, and the one
--     that names the error is used. Branch number 1 exists
--     already, and a repeated number is a unique_violation.
--     Expect: Messages: DO, and above it the line
--     NOTICE: That number is taken.
DO $$
BEGIN
    INSERT INTO branches (branch_id, city) VALUES (1, 'Kochi');
EXCEPTION
    WHEN check_violation THEN
        RAISE NOTICE 'A CHECK was broken.';
    WHEN unique_violation THEN
        RAISE NOTICE 'That number is taken.';
END $$;

-- O11 MEANT TO FAIL. RAISE EXCEPTION causes an error of your own,
--     for a rule that no constraint of the table looks after. The
--     UPDATE in the same block is undone together with it.
--     Expect: ERROR: Marks above 100 are not allowed.
DO $$
BEGIN
    UPDATE students SET marks = 105 WHERE student_id = 4;
    IF (SELECT MAX(marks) FROM students) > 100 THEN
        RAISE EXCEPTION 'Marks above 100 are not allowed.';
    END IF;
END $$;

-- O12 John has his 45 marks as before.
--     Expect: 1 row, 2 columns (John 45)
SELECT student_name, marks FROM students
WHERE student_id = 4;


-- =====================================================================
-- PRACTICE | Answers for the task list at the end of the notes
-- =====================================================================
-- Try each task yourself before you read its answer here.
-- Tasks 1, 2 and 14 need no query; their answers are in the notes.
-- An answer may consist of several statements. Run them one by one,
-- in the order given, and run each of them once.
-- The answers are right on tables that come straight from the
-- setup, and also on tables on which Parts A to E have been run.

-- P3  Expect: Messages: BEGIN
BEGIN;

--     Expect: Messages: INSERT 0 1
INSERT INTO enrollments (enrollment_id, student_id, course_id, enrolled_on)
VALUES (6, 3, 5, '2026-12-30');

--     MEANT TO FAIL. No course has the number 8.
--     Expect: ERROR: insert or update on table "enrollments"
--     violates foreign key constraint "enrollments_course_id_fkey"
INSERT INTO enrollments (enrollment_id, student_id, course_id, enrolled_on)
VALUES (7, 3, 8, '2026-12-30');

--     The transaction had failed, so the answer to COMMIT is the
--     word ROLLBACK.
--     Expect: Messages: ROLLBACK
COMMIT;

--     The first INSERT is gone as well.
--     Expect: 1 row, 1 column (0)
SELECT COUNT(*) AS enrollments_of_meena FROM enrollments
WHERE student_id = 3;

-- P4  This answer needs two Query Tools.
--     Expect: Messages: BEGIN
BEGIN;

--     Expect: Messages: UPDATE 4
UPDATE students SET city = 'Madurai'
WHERE city = 'Chennai';

--     Expect: 1 row, 1 column (4)
SELECT COUNT(*) AS students_in_madurai FROM students
WHERE city = 'Madurai';

--     IN A SECOND QUERY TOOL: run the SELECT above once more. Its
--     answer there is 0, because the UPDATE is not committed.
--     Then return to the first Query Tool.

--     Expect: Messages: ROLLBACK
ROLLBACK;

--     Expect: 1 row, 1 column (0)
SELECT COUNT(*) AS students_in_madurai FROM students
WHERE city = 'Madurai';

-- P5  Expect: Messages: BEGIN
BEGIN;

--     Expect: Messages: UPDATE 1
UPDATE students SET marks = 55
WHERE student_id = 12;

--     Expect: Messages: SAVEPOINT
SAVEPOINT nisha_done;

--     MEANT TO FAIL. Marks below 0 are not allowed.
--     Expect: ERROR: new row for relation "students" violates check
--     constraint "students_marks_check"
UPDATE students SET marks = -5
WHERE student_id = 8;

--     Expect: Messages: ROLLBACK
ROLLBACK TO SAVEPOINT nisha_done;

--     Expect: Messages: COMMIT
COMMIT;

--     Expect: 2 rows, 2 columns (Ravi 35, Nisha 55)
SELECT student_name, marks FROM students
WHERE student_id IN (8, 12)
ORDER BY student_id;

-- P6  Expect: Messages: BEGIN
BEGIN;

--     Expect: Messages: INSERT 0 1
INSERT INTO branches (branch_id, city)
VALUES (5, 'Kochi');

--     Expect: Messages: SAVEPOINT
SAVEPOINT kochi_added;

--     The slip: this DELETE has no WHERE. PostgreSQL accepts it.
--     Expect: Messages: DELETE 5
DELETE FROM branches;

--     Expect: Messages: ROLLBACK
ROLLBACK TO SAVEPOINT kochi_added;

--     Expect: 1 row, 1 column (5)
SELECT COUNT(*) AS all_branches FROM branches;

--     Expect: Messages: COMMIT
COMMIT;

-- P7  Expect: Messages: BEGIN
BEGIN;

--     Expect: Messages: UPDATE 1
UPDATE courses SET fee = 5500
WHERE course_id = 5;

--     Expect: Messages: SAVEPOINT
SAVEPOINT first_rise;

--     Expect: Messages: UPDATE 1
UPDATE courses SET fee = 6000
WHERE course_id = 5;

--     Expect: Messages: SAVEPOINT
SAVEPOINT second_rise;

--     Expect: Messages: UPDATE 1
UPDATE courses SET fee = 9999
WHERE course_id = 5;

--     Back to the first of the two savepoints, past the second.
--     Expect: Messages: ROLLBACK
ROLLBACK TO SAVEPOINT first_rise;

--     Expect: 1 row, 2 columns (Tableau 5500.00)
SELECT course_name, fee FROM courses
WHERE course_id = 5;

--     Expect: Messages: ROLLBACK
ROLLBACK;

--     Expect: 1 row, 2 columns (Tableau 5200.00)
SELECT course_name, fee FROM courses
WHERE course_id = 5;

-- P8  Expect: Messages: BEGIN
BEGIN;

--     MEANT TO FAIL. No savepoint of that name was set.
--     Expect: ERROR: savepoint "halfway" does not exist
ROLLBACK TO SAVEPOINT halfway;

--     Expect: Messages: ROLLBACK
COMMIT;

-- P9  Expect: Messages: DO, and above it the line
--     NOTICE: Marks cannot be negative.
DO $$
BEGIN
    UPDATE students SET marks = -1 WHERE student_id = 9;
EXCEPTION
    WHEN check_violation THEN
        RAISE NOTICE 'Marks cannot be negative.';
END $$;

--     Expect: 1 row, 2 columns (Kavya, and no marks)
SELECT student_name, marks FROM students
WHERE student_id = 9;

-- P10 Twenty-five seats are more than Tableau owns.
--     Expect: Messages: DO, and above it the line
--     NOTICE: Refused. No seat was moved.
DO $$
BEGIN
    UPDATE courses SET seats = seats + 25 WHERE course_id = 3;
    UPDATE courses SET seats = seats - 25 WHERE course_id = 5;
    RAISE NOTICE 'Twenty-five seats were moved.';
EXCEPTION
    WHEN check_violation THEN
        RAISE NOTICE 'Refused. No seat was moved.';
END $$;

--     Expect: 1 row, 1 column (130)
SELECT SUM(seats) AS all_seats FROM courses;

-- P11 Expect: Messages: DO, and above it the line
--     NOTICE: Fifteen seats were moved.
DO $$
BEGIN
    UPDATE courses SET seats = seats + 15 WHERE course_id = 3;
    UPDATE courses SET seats = seats - 15 WHERE course_id = 5;
    RAISE NOTICE 'Fifteen seats were moved.';
EXCEPTION
    WHEN check_violation THEN
        RAISE NOTICE 'Refused. No seat was moved.';
END $$;

--     Expect: 1 row, 2 columns (Tableau 5)
SELECT course_name, seats FROM courses
WHERE course_id = 5;

--     Expect: 1 row, 1 column (130)
SELECT SUM(seats) AS all_seats FROM courses;

-- P12 Expect: Messages: DO, and above it the line
--     NOTICE: There is no student with the number 20.
DO $$
BEGIN
    INSERT INTO enrollments
        (enrollment_id, student_id, course_id, enrolled_on)
    VALUES (6, 20, 1, '2026-12-30');
EXCEPTION
    WHEN foreign_key_violation THEN
        RAISE NOTICE 'There is no student with the number 20.';
END $$;

-- P13 MEANT TO FAIL. The entry is for a CHECK, and the refusal
--     comes from a foreign key. Nothing catches it.
--     Expect: ERROR: insert or update on table "enrollments"
--     violates foreign key constraint "enrollments_student_id_fkey"
DO $$
BEGIN
    INSERT INTO enrollments
        (enrollment_id, student_id, course_id, enrolled_on)
    VALUES (6, 20, 1, '2026-12-30');
EXCEPTION
    WHEN check_violation THEN
        RAISE NOTICE 'There is no student with the number 20.';
END $$;

-- P15 Expect: Messages: DO, and above it a line that begins
--     NOTICE: Lakshmi stays: update or delete on table "trainers"
DO $$
BEGIN
    DELETE FROM trainers WHERE trainer_id = 1;
EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'Lakshmi stays: %', SQLERRM;
END $$;
