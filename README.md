# SQL Course (New Batch) — Notes and Practice Files

PostgreSQL 17 · pgAdmin 4 · database name: `sql_class`

Files are added class by class. **Classes 1 to 15 are here now.**

## Download everything

Click the green **Code** button at the top of this page, then **Download ZIP**. Unzip it. You get three folders:

| Folder | What is in it |
|---|---|
| `notes/` | The class notes as PDF, one per class. Start here. |
| `setup/` | SQL files that build the practice tables. Run the right one before you practise. |
| `snippets/` | The statements from class, in order. Each has the result to expect in a comment above it. |

## Notes

| File | Covers |
|---|---|
| `notes/SQL_NOTES_INTRODUCTION.pdf` | Class 1. Why a database and not a file; tables, rows, columns and the primary key; what SQL is and who uses it; installing PostgreSQL 17 and pgAdmin 4 screen by screen; connecting; creating the `sql_class` database; opening the Query Tool; what to do when the installation or the connection fails. 8 check-yourself questions with answers. |
| `notes/SQL_NOTES_BASIC_QUERIES_DDL.pdf` | Class 2. Running the setup file; `SELECT` (every column, chosen columns, what matters when you type); `AS`, `DISTINCT`, arithmetic in a column, joining text; `CREATE TABLE` and `INSERT`; `ALTER TABLE` (add, rename, drop a column); `TRUNCATE` and `DROP TABLE`; error messages and what they mean. 10 practice tasks with answers. |
| `notes/SQL_NOTES_DATA_TYPES.pdf` | Class 3. What a column's type is for; text (`VARCHAR`, `TEXT`, `CHAR`); whole numbers and exact decimals (`INT`, `NUMERIC`, `ROUND`); yes-or-no columns (`BOOLEAN`, `NOT`); dates (`DATE`, `TIMESTAMP`, `CURRENT_DATE`, adding and subtracting days); converting between types with `::` and `CAST`; a table for choosing a type; the errors each type gives. 15 practice tasks with answers. |
| `notes/SQL_NOTES_CONSTRAINTS_KEYS.pdf` | Class 4. Why types alone do not keep a table correct; `NOT NULL`; `UNIQUE`; `CHECK` and the comparison signs; `PRIMARY KEY`; `FOREIGN KEY` with `REFERENCES`, parent and child tables; adding a constraint with `ALTER TABLE … ADD`, or writing it inside `CREATE TABLE`; how to read the message each constraint gives. 15 practice tasks with answers. |
| `notes/SQL_NOTES_FILTERING_SORTING.pdf` | Class 5. Filtering rows with `WHERE`: comparison signs on text, numbers and dates; `AND`, `OR` and brackets; `IN`, `BETWEEN`, `LIKE`; missing values and `IS NULL`. Sorting with `ORDER BY`: `DESC`, a second sort column, `NULLS LAST`. Part of a result with `LIMIT` and `OFFSET`. The fixed sequence of the six parts of a `SELECT`. What to check when an answer is empty or has the wrong rows. 15 practice tasks with answers. |
| `notes/SQL_NOTES_AGGREGATES_GROUPING.pdf` | Class 6. Answers that are figures: counting rows, values and different values with `COUNT`; `SUM`, `MIN`, `MAX` and `AVG` (with `ROUND`); how these functions deal with a missing value. A figure for every group with `GROUP BY`. `WHERE` in front of the grouping and `ORDER BY` behind it. Conditions on groups with `HAVING`, and how `HAVING` differs from `WHERE`. The messages PostgreSQL gives when a grouped query is written wrongly. 15 practice tasks with answers. |
| `notes/SQL_NOTES_CONDITIONAL_LOGIC.pdf` | Class 7. One query with all seven parts of a `SELECT`, and the sequence in which PostgreSQL deals with them. Then columns that a query produces itself: arithmetic in the `SELECT` list (`+`, `-`, `*`, `/`, `%`); a label chosen with `CASE`, `WHEN`, `THEN`, `ELSE` and `END`; a replacement for a missing value with `COALESCE`; text that is joined, or changed with `UPPER`, `LOWER`, `LEFT` and `LENGTH`. What a missing value does to each kind of column. The messages PostgreSQL gives when such a column is written wrongly. 15 practice tasks with answers. |
| `notes/SQL_NOTES_JOINS_FOUNDATIONS.pdf` | Class 8. Why a name is stored in one table and referred to by number in another. `JOIN` and `ON`: joining two tables, choosing columns from both, qualified names and table aliases. What an inner join returns: repeated rows, missing rows, and what a join condition on the wrong columns does. Joining three tables. `WHERE`, `GROUP BY` and `ORDER BY` on joined rows. A first look at `LEFT JOIN` and at finding the rows that have no match. The messages PostgreSQL gives when a join is written wrongly. 15 practice tasks with answers. |
| `notes/SQL_NOTES_JOINS_ADVANCED.pdf` | Class 9. `LEFT JOIN` from its first statement: returning the rows that have no match, finding them with `IS NULL`, counts that include 0, and the place for a condition on the second table (`ON` or `WHERE`). `RIGHT JOIN` as its mirror image. `FULL JOIN`, shown on the new `trainers` table. A table joined to itself under two aliases. The messages PostgreSQL gives when an outer join or a self join is written wrongly. 15 practice tasks with answers. |
| `notes/SQL_NOTES_CROSS_JOIN_SET_OPERATIONS.pdf` | Class 10. `CROSS JOIN`: every row of one table combined with every row of another, and the size of such a result. A join that becomes a cross join through a slip in its condition. One result under another with `UNION ALL` and `UNION`, and what happens to duplicates. What two queries must have in common before their results can be combined. Common rows and remaining rows with `INTERSECT` and `EXCEPT`. The messages PostgreSQL gives when two results do not fit together. 15 practice tasks with answers. |
| `notes/SQL_NOTES_SUBQUERIES_PART_1.pdf` | Class 11. A query in brackets inside the `WHERE` of another query, and the three things it can supply. One value, behind a comparison sign: the students above the average, the student with the highest marks. A list, behind `IN`. `NOT IN`, and why a single NULL among the values of the subquery empties the result. `EXISTS` and `NOT EXISTS`, with a subquery that is evaluated for each row separately. The messages PostgreSQL gives when a subquery returns more than its place allows. 15 practice tasks with answers. |
| `notes/SQL_NOTES_SUBQUERIES_PART_2_CTES.pdf` | Class 12. When a subquery is enough and when a join is needed, and a subquery that contains a subquery. A subquery in the `SELECT` list: one value that is shown beside every row and can be used in a calculation. A subquery behind `FROM`: the result of a grouped query used as a table, for a figure that is computed from the figures of the groups. A first look at `WITH`, which writes such a subquery ahead of the statement and gives it a name. The messages PostgreSQL gives when an aggregate function stands where it is not accepted. 15 practice tasks with answers. |
| `notes/SQL_NOTES_CTES_RANKING.pdf` | Class 13. A CTE joined to a table, several CTEs in one `WITH`, and a CTE that reads another. Then the first window functions: `ROW_NUMBER` with an `OVER` clause, which states the position of every row in a sorted result; why such a number cannot be tested in `WHERE`, and how a CTE gets round that; `RANK` and `DENSE_RANK` for rows with equal values. The messages PostgreSQL gives when a `WITH` statement or a window function is written wrongly. 15 practice tasks with answers. |
| `notes/SQL_NOTES_WINDOW_FUNCTIONS_ANALYTICS.pdf` | Class 14. `PARTITION BY` in an `OVER` clause: a window function computed for each group of rows by itself, how that differs from `GROUP BY`, and how to fetch the first row of every group. `LAG` and `LEAD`, which supply the value of the preceding or the following row, and calculations with such values. `PARTITION BY` and `ORDER BY` in one `OVER` clause. The messages PostgreSQL gives when an `OVER` clause is written wrongly. 15 practice tasks with answers. |
| `notes/SQL_NOTES_TRANSACTIONS.pdf` | Class 15. The first statements since class 4 that alter the tables. `UPDATE` with `SET` and `WHERE`, and the row count it reports; `DELETE`, and why a row that other rows refer to cannot be deleted. Then transactions: `BEGIN` and `ROLLBACK` for changes that can be discarded, `BEGIN` and `COMMIT` for several statements that are stored together, and what PostgreSQL does when a statement inside a transaction is refused. The messages that an `UPDATE`, a `DELETE` or a transaction can give. 15 practice tasks with answers. |

## Class by class

| Class | Topics | Setup file | Class file | Notes |
|---|---|---|---|---|
| 1 | What a database is; tables, rows and columns; what SQL is; installing PostgreSQL and pgAdmin; the `sql_class` database; opening the Query Tool | None. No SQL is typed in this class | None | `SQL_NOTES_INTRODUCTION.pdf` |
| 2 | `SELECT *`, chosen columns, `AS`, `DISTINCT`, arithmetic, joining text; `CREATE TABLE`, `INSERT`, `ALTER TABLE`, `TRUNCATE`, `DROP TABLE` | `setup/class2_setup.sql` | `snippets/class2_inclass_snippets.sql` | `SQL_NOTES_BASIC_QUERIES_DDL.pdf` |
| 3 | Data types: `VARCHAR`, `TEXT`, `INT`, `NUMERIC`, `BOOLEAN`, `DATE`, `TIMESTAMP`; `LENGTH`, `ROUND`, `NOT`, `CURRENT_DATE`, `NOW()`; casting with `::` and `CAST` | `setup/class3_setup.sql` | `snippets/class3_inclass_snippets.sql` | `SQL_NOTES_DATA_TYPES.pdf` |
| 4 | Constraints: `NOT NULL`, `UNIQUE`, `CHECK`, `PRIMARY KEY`, `FOREIGN KEY` (`REFERENCES`); `ALTER TABLE … ADD` | `setup/class4_setup.sql` | `snippets/class4_inclass_snippets.sql` | `SQL_NOTES_CONSTRAINTS_KEYS.pdf` |
| 5 | Filtering and sorting: `WHERE`, `AND`, `OR`, `IN`, `BETWEEN`, `LIKE`, `IS NULL`; `ORDER BY`, `DESC`, `NULLS LAST`; `LIMIT`, `OFFSET` | `setup/class5_setup.sql` | `snippets/class5_inclass_snippets.sql` | `SQL_NOTES_FILTERING_SORTING.pdf` |
| 6 | Aggregate functions and grouping: `COUNT`, `SUM`, `MIN`, `MAX`, `AVG`; `GROUP BY`; `WHERE` and `ORDER BY` in a grouped query; `HAVING` | `setup/class6_setup.sql` | `snippets/class6_inclass_snippets.sql` | `SQL_NOTES_AGGREGATES_GROUPING.pdf` |
| 7 | Conditional logic and derived columns: a `SELECT` with all seven parts; arithmetic columns and `%`; `CASE` with `WHEN`, `THEN`, `ELSE`, `END`; `COALESCE`; joining text, `UPPER`, `LOWER`, `LEFT` | `setup/class7_setup.sql` | `snippets/class7_inclass_snippets.sql` | `SQL_NOTES_CONDITIONAL_LOGIC.pdf` |
| 8 | Joins, part 1: `JOIN` and `ON` with two and with three tables; table aliases; `INNER JOIN`; joins with `WHERE`, `GROUP BY` and `ORDER BY`; a first look at `LEFT JOIN` | `setup/class8_setup.sql` | `snippets/class8_inclass_snippets.sql` | `SQL_NOTES_JOINS_FOUNDATIONS.pdf` |
| 9 | Joins, part 2: `LEFT JOIN` in full; `RIGHT JOIN`; `FULL JOIN`; a condition in `ON` or in `WHERE`; a table joined to itself | `setup/class9_setup.sql` | `snippets/class9_inclass_snippets.sql` | `SQL_NOTES_JOINS_ADVANCED.pdf` |
| 10 | Cross join and set operations: `CROSS JOIN`; `UNION ALL` and `UNION`; `INTERSECT`; `EXCEPT` | `setup/class10_setup.sql` | `snippets/class10_inclass_snippets.sql` | `SQL_NOTES_CROSS_JOIN_SET_OPERATIONS.pdf` |
| 11 | Subqueries, part 1: a subquery in `WHERE` behind a comparison sign; `IN` and `NOT IN` with a subquery; `EXISTS` and `NOT EXISTS` | `setup/class11_setup.sql` | `snippets/class11_inclass_snippets.sql` | `SQL_NOTES_SUBQUERIES_PART_1.pdf` |
| 12 | Subqueries, part 2: a subquery or a join; a subquery in the `SELECT` list; a subquery behind `FROM`; a first look at `WITH` | `setup/class12_setup.sql` | `snippets/class12_inclass_snippets.sql` | `SQL_NOTES_SUBQUERIES_PART_2_CTES.pdf` |
| 13 | CTEs continued, and ranking: a CTE in a join; several CTEs in one `WITH`; `ROW_NUMBER`, `RANK` and `DENSE_RANK` with `OVER (ORDER BY …)`; filtering on a window function through a CTE | `setup/class13_setup.sql` | `snippets/class13_inclass_snippets.sql` | `SQL_NOTES_CTES_RANKING.pdf` |
| 14 | Window functions, part 2: `PARTITION BY`; `LAG` and `LEAD`; `PARTITION BY` together with `ORDER BY` | `setup/class14_setup.sql` | `snippets/class14_inclass_snippets.sql` | `SQL_NOTES_WINDOW_FUNCTIONS_ANALYTICS.pdf` |
| 15 | Transactions and error control: `UPDATE` and `DELETE`; `BEGIN` with `ROLLBACK`; `BEGIN` with `COMMIT`; a statement that is refused inside a transaction | `setup/class15_setup.sql` | `snippets/class15_inclass_snippets.sql` | `SQL_NOTES_TRANSACTIONS.pdf` |

## Building the practice tables

Do this before you practise a class, and again whenever your tables are in a mess.

1. Install PostgreSQL 17 and pgAdmin 4, connect, and create the `sql_class` database. The class 1 notes take you through each step.
2. In pgAdmin's left panel select `sql_class`, then open **Tools → Query Tool**. The title of the tab must begin with `sql_class`.
3. In the Query Tool, use the folder icon (**Open File**) to open the setup file whose number matches the class, for example `setup/class15_setup.sql` for class 15. You can also open the file in Notepad, copy all of it, and paste it into the Query Tool.
4. Press **F5**. One small answer appears under Data Output. It counts the rows that were loaded, and the table below says what it should show.
5. Right-click **Tables** and choose **Refresh**. The tables that the setup built are listed.

| Setup file | Tables it builds | The answer under Data Output |
|---|---|---|
| `class2_setup.sql`, `class3_setup.sql` | `students` (8 rows) | `students_loaded` 8 |
| `class4_setup.sql` | `students` (8 rows), `courses` (4 rows, as at the end of class 3) | `students_loaded` 8, `courses_loaded` 4 |
| `class5_setup.sql`, `class6_setup.sql`, `class7_setup.sql`, `class8_setup.sql` | `students` (12 rows; the columns `marks` and `joined_on` are new in class 5), `courses` (5 rows), `enrollments` (5 rows) | `students_loaded` 12, `courses_loaded` 5, `enrollments_loaded` 5 |
| `class9_setup.sql` | The three tables of the line above, unchanged, and `trainers` (6 rows; new in class 9) | `students_loaded` 12, `courses_loaded` 5, `enrollments_loaded` 5, `trainers_loaded` 6 |
| `class10_setup.sql`, `class11_setup.sql`, `class12_setup.sql`, `class13_setup.sql`, `class14_setup.sql`, `class15_setup.sql` | The four tables of the line above, unchanged, and `branches` (4 rows; new in class 10) | `students_loaded` 12, `courses_loaded` 5, `enrollments_loaded` 5, `trainers_loaded` 6, `branches_loaded` 4 |

Every setup file first removes what earlier classes or earlier attempts left behind, so a class always begins from the same state. You can run a setup file any number of times.

## Working through a class file

1. Run the setup file for that class.
2. Open the class file with the same number from `snippets/` in the Query Tool.
3. Select one statement with the mouse, semicolon included, and press **F5**.
4. Compare the answer with the `Expect:` line above the statement.

Go through a file in order, because later statements use what earlier ones created.

- **Class 2.** Part C creates a `courses` table that Parts D and E then change and delete. The last statement of Part E is **meant to fail**: it asks for a table that was deleted one statement earlier.
- **Class 3.** Statements A3 and A4 create a new `courses` table, and everything after them reads it. Seven statements in Parts A to F are **meant to fail**. Each one offers PostgreSQL a value of the wrong type, and the error message is the point of the exercise.
- **Class 4.** In Part A, four wrong rows are accepted; that is the problem the class deals with. Part B starts again with a clean `courses` table, and constraints are added to it one at a time. Eleven statements in Parts A to F are **meant to fail**, each stopped by a constraint. Part F creates a third table, `enrollments`. At the bottom of the file, under the heading CATCH-UP, there are four statements for repairing the tables. They can be run at any point.
- **Class 5.** Every statement in Parts A to F is a `SELECT`, so no table is changed and the statements can be run in any order. None of them is meant to fail. Three are marked TRAP instead: they run without an error and give an answer that is empty or wrong, and the statement after each one shows the correct form.
- **Class 6.** Parts A to E consist of `SELECT` statements again, so no table is changed and the order is free. Many of the answers have a single row. The figure is the value in the grid, and "1 row" only tells you the size of the answer. An answer with one line per group may show its lines in another sequence than the `Expect:` line, unless the statement ends with an `ORDER BY`. Two statements are **meant to fail**, C1 and E1. The statement that follows each of them is the correct form.
- **Class 7.** Once more Parts A to F hold nothing but `SELECT` statements. The columns they add are found in the answers only, so the tables stay as the setup built them. If your tables from class 6 are intact, you can leave the setup out. Part A finishes class 6. B2 and D2 are **meant to fail**. C2 and E5 carry the mark TRAP: PostgreSQL accepts them, and their answer has a single line that ought to read differently. In all four cases the next statement is the repaired form.
- **Class 8.** Parts A to F are `SELECT` statements again, most of them on two or three tables at once, and no table is changed. B3 is **meant to fail**, and B4 is its correct form. C2 carries the mark TRAP: it is accepted, and four of its five lines show a name that does not belong there. C3 is the repaired form. An answer whose statement has no `ORDER BY` may list its lines in another sequence than the `Expect:` line.
- **Class 9.** Run the setup for this class even when your tables are intact. It adds a fourth table, `trainers`, which Parts D and E read. Parts A to E are `SELECT` statements and change nothing. Parts A and B take `LEFT JOIN` from its beginning, and A2 and A3 are statements F1 and F2 of the class 8 file once more. E2 is **meant to fail**, and E3 is its correct form. B1 and B3 carry the mark TRAP: each is accepted and answers another question than the one that was put. B2 and B4 are the repaired forms.
- **Class 10.** Run the setup for this class as well. It adds a fifth table, `branches`, which Parts A, C and E read. Nothing but `SELECT` statements again. In Parts C to E a statement is made of two `SELECT`s that are connected by `UNION` or a similar word. It has a single semicolon, at its end, and all of its lines have to be selected before F5. D1 and D3 are **meant to fail**, and D2 is the correct form of D1. B1 carries the mark TRAP: it is accepted and returns 60 lines where 5 were wanted. B2 is the repaired form. An answer whose statement has no `ORDER BY` may list its lines in another sequence than the `Expect:` line.
- **Class 11.** No table is added. The setup rebuilds the five tables of class 10, and if yours are intact you can do without it. Parts A to D are `SELECT` statements once more. Most of them contain a second `SELECT` in brackets, the subquery. Select such a statement completely, down to its one semicolon, before F5. A2 and B2 are **meant to fail**, and A3 and B3 are their correct forms. C2 carries the mark TRAP: PostgreSQL accepts it, and Tableau, which belongs in the result, is not returned. C3 is the repaired form, and D4 finds the same course in a second way.
- **Class 12.** No table is added, and the setup can be left out if your tables are intact. Parts A to D hold `SELECT` statements only. Part A finishes class 11. In Part C a statement has a second `SELECT` in brackets behind `FROM`, and the statement of Part D begins with the word `WITH`. Such a statement reaches from `WITH` to its one semicolon, and all of it has to be selected before F5. B1 and C2 are **meant to fail**, and B2 and C3 are their correct forms.
- **Class 13.** No table is added, and the setup can be left out if your tables are intact. Parts A and B carry on from class 12: apart from A2, each of their statements begins with `WITH`. Parts C to E write a number beside every line of a result. A2 and D1 are **meant to fail**. A2 has no repaired form: it shows that a name defined with `WITH` is gone once its statement has ended. D2 is the correct form of D1. In E1 two students of the same age get the numbers 3 and 4, and which of them gets the 3 may differ on your computer.
- **Class 14.** Again no new table, and again nothing is changed. Many statements have brackets behind `OVER` that run over two lines, so select each statement down to its semicolon. A2 is **meant to fail**, and A3 is its correct form. An empty cell in a column made with `LAG` or `LEAD` is expected wherever a line has no line before it or after it.
- **Class 15.** This is the first class file since class 4 that changes the tables. Run the setup for this class even when your tables are intact, and run every statement once only: a statement that is run twice changes the rows twice. A statement that changes rows shows no grid. Its answer is a word and a figure in the **Messages** tab, such as `UPDATE 1`, and its `Expect:` line begins with the word Messages. Select each statement down to its semicolon. If the line with `WHERE` is left out, every row of the table is changed. Parts C, D and E each contain a `BEGIN`, and each has to be gone through from its first statement to its last. B3, E5 and E6 are **meant to fail**. A4 and C3 carry the mark TRAP: both are accepted, A4 changes no row, and C3 changes all twelve. When you are lost, run the single word `ROLLBACK;` and then the setup.
- Statements that are meant to fail are marked MEANT TO FAIL in the files. From class 3 on, each class file also holds the answers to the practice tasks in the notes.
- **Part O**, where a file has one, is optional extra practice.

## Three rules for pgAdmin

1. The title of the Query Tool tab must begin with **sql_class**. If it begins with `postgres`, the Query Tool is on the wrong database.
2. **F5 runs everything in the typing area**, unless part of it is selected. To run a single statement, select it first.
3. When several statements run together and one of them fails, PostgreSQL cancels them all. Nothing is left half done.

## If something looks wrong

| You see | Do this |
|---|---|
| Trouble while installing or connecting: a forgotten password, a port message, `Connection refused`, no server in the list | See section 7 of the class 1 notes |
| `relation "students" does not exist` | Make sure the tab title begins with `sql_class`. Run the setup file for the class, then refresh **Tables** |
| `relation "courses" already exists` | The table was created earlier. Carry on, or run the setup file and create it again |
| `relation "courses" does not exist` at the end of class 2 | Expected. The table was deleted one statement earlier, and this error is the proof |
| `relation "courses" does not exist` in class 3 | The table has not been created since the setup file was last run. Run statements A3 and A4 of the class 3 file |
| A red error on a statement marked MEANT TO FAIL | Expected. The class 3 notes (section 9), the class 4 notes (section 9), the notes of classes 6, 9, 10, 13 and 15 (section 8), the notes of classes 7 and 8 (section 9) and the notes of classes 11, 12 and 14 (section 7) list these messages |
| A course with `course_id` 9 | A statement that should have failed was typed differently and was accepted. Class 3: run `setup/class3_setup.sql`, then A3 and A4 again. Class 4: run the CATCH-UP block at the end of the class 4 file |
| In class 3, `days_to_go` differs from the notes | Expected. It counts from today's date, so it changes every day |
| In class 4, a statement that adds a constraint answers `could not create unique index` or `is violated by some row` | The table holds rows that break the constraint. Run the CATCH-UP block at the end of the class 4 file |
| In class 4, creating `enrollments` answers `there is no unique constraint matching given keys` | `courses` has no primary key yet. Run statement E1 of the class 4 file, then F1 again |
| In class 5, a query returns no rows, and no error either | Usually a quoted value that differs from the stored one in spelling or capitals, or `= NULL` where `IS NULL` is needed. Section 9 of the class 5 notes has the full list |
| In class 5, a query with a `WHERE` returns all 12 students | Only its first line was selected. Select every line of the statement, down to the semicolon |
| In class 5, the setup answer shows 8 and 4 | That is the class 4 setup. Run `setup/class5_setup.sql` |
| In class 6, the answer seems to be 1 | "1 row" is the size of the answer. The figure you asked for is the value shown under **Data Output** |
| In class 6, the lines of a grouped answer come in another sequence than in the notes | Expected whenever the statement has no `ORDER BY`. Compare the figures |
| In class 7, a cell of a new column is `[null]`, or a complete line of joined text is missing | One of the values that the column is made from is missing in that row. Sections 3 and 6 of the class 7 notes explain it, and section 5 has the remedy |
| In class 7, `syntax error at end of input` | The selection stopped too early, and a `CASE` was sent without its `END`. Select every line of the statement, down to the semicolon |
| In class 7, a new column is headed `?column?`, `case` or `coalesce` | The column was given no name. Write `AS` and a name behind it |
| In class 8, `column reference "student_id" is ambiguous` on a statement that is not marked MEANT TO FAIL | Two of the joined tables have a column of that name. Write the table or its alias in front of it: `s.student_id` |
| In class 8, a join answers with 5 rows and 4 columns, or with `column "student_name" does not exist` | Only the first line of the statement was selected. Select every line, down to the semicolon |
| In class 8, a student is listed twice, or a student or a course is not listed at all | Expected. An inner join returns one line for every match. Anu has two enrollments, and eight students and two courses have none |
| In class 9, `relation "trainers" does not exist`, or the setup answer has three figures | The setup of an earlier class was run. Run `setup/class9_setup.sql`. Its answer has four figures, and the last one is 6 |
| In class 9, a `LEFT JOIN` returns only rows that have a match | Either the table whose rows should all appear is named second, or a `WHERE` tests a column of the second table. Sections 2 and 3 of the class 9 notes deal with both |
| In class 9, a count shows 1 where 0 was expected | `COUNT(*)` also counts the row that a `LEFT JOIN` adds for a row without a match. Put a column of the second table between the brackets |
| In class 9, `table name … specified more than once` or `column reference … is ambiguous` when a table is joined to itself | The two uses of the table need two different aliases, and every column needs one of them in front |
| In class 10, `relation "branches" does not exist`, or the setup answer has four figures | The setup of an earlier class was run. Run `setup/class10_setup.sql`. Its answer has five figures, and the last one is 4 |
| In class 10, a join answers with many times the lines it should, for instance 60 where 5 were meant | Its join condition is true for every pair of rows, usually because the same alias stands on both sides. Section 3 of the class 10 notes shows the case |
| In class 10, a statement with `UNION ALL` answers with the lines of its first `SELECT` alone | The selection ended above `UNION ALL`. Select every line of the statement, down to the semicolon |
| In class 10, `syntax error at or near "UNION"` | A semicolon or an `ORDER BY` stands in front of the word `UNION`. Each of them is written once, after the last `SELECT` |
| In class 11, a statement with `NOT IN` returns no lines, and no error either | A NULL is among the values that the subquery returns. Add `IS NOT NULL` to the subquery, or write the condition with `NOT EXISTS`. Section 4 of the class 11 notes explains it |
| In class 11, `more than one row returned by a subquery used as an expression` on a statement that is not marked MEANT TO FAIL | The subquery stands behind `=`, `>` or `<` and returns several rows. Use `IN` where an equals sign stands, or give the subquery a `WHERE` that leaves one row |
| In class 11, `syntax error at or near "SELECT"` or `syntax error at or near ";"` | The brackets round a subquery are missing or not closed, or the selection ended above the closing bracket. Select every line of the statement, down to the semicolon |
| In class 11, `missing FROM-clause entry for table "s"` | Only the subquery of an `EXISTS` statement was selected. It uses the alias `s` of the query around it and cannot run alone. Select the complete statement |
| In class 11, a statement with `EXISTS` other than D1 returns all 12 students | The condition inside the subquery does not refer to the query around it, or its columns have no alias in front. Write it as `e.student_id = s.student_id` |
| In class 12, `must appear in the GROUP BY clause or be used in an aggregate function` on a statement that is not marked MEANT TO FAIL | An aggregate function stands in the column list beside ordinary columns. Put it into a subquery of its own, in brackets |
| In class 12, `aggregate function calls cannot be nested` on a statement that is not marked MEANT TO FAIL | One aggregate function is written inside another. Put the grouped query behind `FROM`, in brackets, and apply the second function to its result |
| In class 12, `column "city_average" does not exist` | The column was given no name inside the brackets. Write `AS city_average` there |
| In class 12, `relation "city_marks" does not exist` or `syntax error at end of input` | Only a part of a statement that begins with `WITH` was selected. Select it from `WITH` down to the semicolon |
| In class 13, `window functions are not allowed in WHERE` on a statement that is not marked MEANT TO FAIL | A condition tests `ROW_NUMBER`, `RANK` or `DENSE_RANK` directly. Put the numbering into a `WITH` part, and test its column in the statement below |
| In class 13, `window function row_number requires an OVER clause` | The word `OVER` and its brackets are missing behind the function |
| In class 13, the student without marks has the number 1 | The brackets behind `OVER` sort in descending order without `NULLS LAST` |
| In class 14, `syntax error at or near "ORDER"` or `at or near "PARTITION"` | Inside the brackets behind `OVER`, `PARTITION BY` comes first and `ORDER BY` second, and no comma stands between them |
| In class 14, the numbers inside a city do not begin at 1, or a line is compared with a line of another city | `PARTITION BY` is missing in the brackets behind `OVER` |
| In class 14, the first or the last cell of a column made with `LAG` or `LEAD` is empty | Expected. The first line has no line before it, and the last has none after it |
| In class 15, `current transaction is aborted, commands ignored until end of transaction block` on a statement other than E6 | A statement failed after a `BEGIN`, and that transaction is still open. Run `ROLLBACK;`, then go through the part again from its first statement |
| In class 15, the Messages tab shows `UPDATE 12` where `UPDATE 1` was expected | The line with `WHERE` was not selected, and every row was changed. Run `ROLLBACK;` and then `setup/class15_setup.sql` |
| In class 15, a fee or a number of seats differs from its `Expect:` line | A statement was run twice. Run `ROLLBACK;` and the setup, then go through the part again |
| In class 15, `UPDATE 0` or `DELETE 0` on a statement other than A4 | The condition behind `WHERE` fits no row. Compare the number or the spelling with the table |
| In class 15, the line `WARNING: there is no transaction in progress` | `COMMIT` or `ROLLBACK` was run while no transaction was open. Expected in D7. Elsewhere it does no harm, and nothing has to be done |
| Another red error message | See section 7 of the notes for class 2, 11, 12 or 14, section 9 of the notes for class 3, 4, 5, 7 or 8, or section 8 of the notes for class 6, 9, 10, 13 or 15 |
| Nothing seems to happen after F5 | Look at the **Data Output** tab. The Messages tab only reports the status. Class 15 is the exception: a statement that changes rows shows no grid, and its answer is in the Messages tab |
| An answer differs from its `Expect:` line | Run the setup file to put the tables back, then run that part of the class file again from its first statement |
