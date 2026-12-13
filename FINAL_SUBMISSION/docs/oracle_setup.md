# Oracle setup guide for this project

Oracle Database and SQL command-line tools were not detected on this computer. These steps describe how to set up a local learning database; nothing has been installed or configured for you.

## 1. Install the local database

1. Open Oracle's [AI Database Free download page](https://www.oracle.com/database/free/).
2. Choose **Oracle AI Database Free for Windows** and download the current Windows x64 archive.
3. Extract the archive into a new folder and follow Oracle's Windows installation guide linked on the download page.
4. During setup, choose and save a password for Oracle's administrator accounts. Do not put the password in project files or send it in chat.
5. The current Oracle Free local connection uses host `localhost`, port `1521`, and the first pluggable database service name `FREEPDB1`. Oracle currently lists a 2 CPU, 2 GB RAM, 12 GB user-data limit for the Free edition. Check the download page before installing because file sizes and terms can change.

Official references: [Oracle AI Database Free](https://www.oracle.com/database/free/), [Windows downloads and connection examples](https://www.oracle.com/database/free/get-started/).

## 2. Install the SQL worksheet application

1. Open Oracle's [SQL Developer downloads](https://www.oracle.com/database/sqldeveloper/technologies/download/).
2. Download the Windows x64 archive that includes JDK 17.
3. Extract the ZIP, then run `sqldeveloper.exe` from the extracted folder.

The bundled JDK means a separate Java install should not be needed for that archive.

## 3. Create a project user/schema

1. In SQL Developer, create a connection using username `SYSTEM`, the administrator password you chose during database setup, host `localhost`, port `1521`, and service name `FREEPDB1`.
2. Test and connect. Open a SQL Worksheet for that connection.
3. Run the following statements after replacing the placeholder with a password you choose. Do not use angle brackets as part of the password and do not save a real password in this file.

```sql
CREATE USER HELPDESK IDENTIFIED BY "<choose-your-own-password>";
GRANT CREATE SESSION, CREATE TABLE, CREATE VIEW, CREATE SEQUENCE TO HELPDESK;
ALTER USER HELPDESK QUOTA UNLIMITED ON USERS;
```

4. Create a second SQL Developer connection with username `HELPDESK`, your chosen project-user password, host `localhost`, port `1521`, service name `FREEPDB1`.
5. Run the project scripts using this HELPDESK connection. This keeps project tables separate from Oracle's system schema.

## 4. Run the project scripts safely

Use the script order in [`../sql/README.md`](../sql/README.md). Run the create-table and constraints scripts only once. They do not drop tables. If a table already exists, pause and inspect it rather than dropping it. Import the cleaned CSV into `STG_TICKETS` before running the data-load script.

If your college provides an Oracle server, use the connection details supplied by your instructor instead of installing a local server. Never guess hostnames, usernames, passwords, or service names.
