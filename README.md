# SQL Course (New Batch) — Notes and Practice Files

PostgreSQL 17 · pgAdmin 4 · database name: `sql_class`

Files are added class by class. **Classes 1 and 2 are here now.**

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

## Class by class

| Class | Topics | Setup file | Class file | Notes |
|---|---|---|---|---|
| 1 | What a database is; tables, rows and columns; what SQL is; installing PostgreSQL and pgAdmin; the `sql_class` database; opening the Query Tool | None. No SQL is typed in this class | None | `SQL_NOTES_INTRODUCTION.pdf` |
| 2 | `SELECT *`, chosen columns, `AS`, `DISTINCT`, arithmetic, joining text; `CREATE TABLE`, `INSERT`, `ALTER TABLE`, `TRUNCATE`, `DROP TABLE` | `setup/class2_setup.sql` | `snippets/class2_inclass_snippets.sql` | `SQL_NOTES_BASIC_QUERIES_DDL.pdf` |

## Building the practice table

Do this before class 2, and again whenever your tables are in a mess.

1. Install PostgreSQL 17 and pgAdmin 4, connect, and create the `sql_class` database. The class 1 notes take you through each step.
2. In pgAdmin's left panel select `sql_class`, then open **Tools → Query Tool**. The title of the tab must begin with `sql_class`.
3. In the Query Tool, use the folder icon (**Open File**) to open `setup/class2_setup.sql`. You can also open the file in Notepad, copy all of it, and paste it into the Query Tool.
4. Press **F5**. The Data Output tab should show `students_loaded` = 8.
5. Right-click **Tables** and choose **Refresh**. The `students` table is listed.

`class2_setup.sql` builds the small `students` table (8 rows). It also removes the `courses` table that you create during class 2. You can run it any number of times.

## Working through a class file

1. Run the setup file for that class.
2. Open `snippets/class2_inclass_snippets.sql` in the Query Tool.
3. Select one statement with the mouse, semicolon included, and press **F5**.
4. Compare the answer with the `Expect:` line above the statement.

Go through the file in order. In class 2, Part C creates the `courses` table that Parts D and E then change and delete. The last statement of Part E is **meant to fail**: it asks for a table that was deleted one statement earlier. Part O at the end of the file is optional extra practice.

## Three rules for pgAdmin

1. The title of the Query Tool tab must begin with **sql_class**. If it begins with `postgres`, the Query Tool is on the wrong database.
2. **F5 runs everything in the typing area**, unless part of it is selected. To run a single statement, select it first.
3. When several statements run together and one of them fails, PostgreSQL cancels them all. Nothing is left half done.

## If something looks wrong

| You see | Do this |
|---|---|
| Trouble while installing or connecting: a forgotten password, a port message, `Connection refused`, no server in the list | See section 7 of the class 1 notes |
| `relation "students" does not exist` | Make sure the tab title begins with `sql_class`. Run `setup/class2_setup.sql`, then refresh **Tables** |
| `relation "courses" already exists` | The table was created earlier. Carry on, or run the setup file and start Part C again |
| `relation "courses" does not exist` at the end of class 2 | Expected. The table was deleted one statement earlier, and this error is the proof |
| Another red error message in class 2 | See section 7 of the class 2 notes |
| Nothing seems to happen after F5 | Look at the **Data Output** tab. The Messages tab only reports the status |
| An answer differs from its `Expect:` line | Run the setup file to put the tables back, then run that part of the class file again from its first statement |
