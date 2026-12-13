# Oracle SQL Beginner Guide

## Why these tables are used

- `STG_TICKETS` is the landing table for the CSV import.
- `HELPDESK_TICKET` stores every source ticket row with its own generated database key.
- `DIM_PRIORITY`, `DIM_CATEGORY`, and `DIM_STATUS` store labels once and connect to tickets using foreign keys.
- `DIM_AGENT` stores optional masked assignee identifiers.

The relationship picture is `ER_Diagram.png`.

## Actual current status

The tables and constraints exist in the Oracle FreeSQL account used for this project. The four reporting views were created and verified through `USER_VIEWS`. The read-only analysis queries in SQL 04 ran against empty tables and returned zero rows or null aggregates; no SQL errors were visible. This checks that the queries can execute, but it does not validate the data or KPI results because no source rows are loaded.

A second run of `02_constraints.sql` produced duplicate-constraint errors, including ORA-02264, because those constraints already existed. Do not rerun scripts 01 or 02 in this schema.

## Import the CSV with Oracle SQL Developer

1. Connect to an Oracle schema you are allowed to use. Do not put passwords in files.
2. Find `STG_TICKETS`, right-click it, choose **Import Data**.
3. Select `data/processed/oracle_staging_import.csv` (19 columns, not the 58-column raw file).
4. Confirm comma delimiter, header row, and column preview/mapping.
5. Finish the import. Run `SELECT COUNT(*) FROM STG_TICKETS;` and confirm 66,691 rows.
6. Run `03_load_data.sql`, then `04_analysis_queries.sql`, `05_create_views.sql`, and `06_validation.sql` using **Run Script (F5)**.
7. Compare actual results with `reports/analysis_summary.md`. The queries/views currently run on empty tables, so do not treat zero values as project results.

If using a new empty schema, run 01 then 02 once before import. Never drop tables or rerun DDL in the existing FreeSQL schema. The exact empty-schema execution evidence is in `reports/oracle_empty_schema_execution.md`.

## SQL concepts

The scripts demonstrate table creation, insert/merge, filtering with `WHERE`, grouping and aggregates, sorting, `HAVING`, joins, `CASE`, date functions, subqueries, CTEs, window functions and views. The SLA rates use assumed classroom targets, not official company policy.
