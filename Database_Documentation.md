# Database Documentation

## Relational model

`STG_TICKETS` is the CSV landing table. `HELPDESK_TICKET` is the intended ticket fact table with generated `ticket_sk` primary key. Lookup tables `DIM_PRIORITY`, `DIM_CATEGORY`, and `DIM_STATUS` normalize labels; optional `DIM_AGENT` stores an assignee if present. The ticket table's foreign keys link to the lookups. See `sql/ER_Diagram.png`.

## SQL files and normal run order

On a new, empty Oracle schema, run `sql/01_create_tables.sql` and `sql/02_constraints.sql` once. Import the cleaned Oracle staging CSV into `STG_TICKETS`, verify source row numbers, then run `03_load_data.sql`, `04_analysis_queries.sql`, `05_create_views.sql`, and `06_validation.sql`. Do not rerun create/constraint scripts against existing objects. Never put credentials in repository files.

## Actual Oracle execution status (13 December 2026)

The project tables, constraints, and four reporting views were created in the signed-in Oracle FreeSQL 26ai schema. The CSV import loaded 52,500 rows (`source_row_number` 1–52,500; all distinct) into `STG_TICKETS`. The full cleaned dataset has 66,691 rows, leaving 14,191 unimported. Further inserts returned `ORA-01536`. `USER_TS_QUOTAS` showed the `USERS` quota fully allocated at 10,485,760 bytes. `HELPDESK_TICKET` remains empty because the partial staging load was not promoted.

Read-only SQL queries against `STG_TICKETS` were reconciled to Python over those exact same source rows. Total/resolved/pending/open/unresolved counts, average resolution to 2 decimal places, SLA eligible/breached counts and rate, reopened/weekend counts, every priority/category group, and all 192 monthly buckets matched. The SLA flag check had zero mismatches on 18,557 eligible staged rows. See `reports/cross_tool_reconciliation.md` for full values.

**Scope limitation:** this proves Python–Oracle agreement only for source rows 1–52,500. It does not validate full-data Oracle KPIs or the reporting ETL/views: 14,191 rows are missing and `HELPDESK_TICKET` has no ticket rows. Python and the previously inspected Power BI baseline match on the complete 66,691-row CSV, but full three-tool reconciliation cannot pass until Oracle also has all rows. The PBIX was not refreshed for this reconciliation.

The prior 20-ticket manual duration check is recorded in `reports/manual_resolution_verification.md`; it was not repeated now. SLA targets are assumed classroom targets, not official service policy. Imported timestamps retain whole seconds, while some original timestamps include fractional seconds; average values agree when rounded to two decimals.

## Completing the full Oracle load

Use an authorized Oracle schema with enough quota for all 66,691 rows, table/index overhead, and reporting tables. Import `data/processed/oracle_staging_import.csv` into `STG_TICKETS`, verify 66,691 rows and unique source row numbers, then run scripts 03–06. Reconcile the SQL results with Python's `reports/analysis_summary.md` and the Power BI report.

The compact 13-column CSV is 9.28 MiB, but the current quota is full and table/index overhead also consumes space. Using it in this schema first requires clearing the existing 52,500 staged rows. That permanent change has not been made. Do not clear or overwrite the stage without explicit confirmation and a preservation plan. A larger-quota Oracle schema is recommended.

## Local installation check

The computer check found Windows 10 Home Single Language, 15.6 GB RAM, about 119.4 GB free disk, and a non-administrator signed-in account. No local Oracle Database/client, Docker, Podman, or WSL was found. Use an authorized college or cloud Oracle schema. See `reports/Oracle_Environment_Check.md` for the recorded environment check and vendor requirements.

## Beginner instructions

1. Open SQL Developer or the Oracle FreeSQL worksheet and connect to your authorized schema.
2. If it is a new empty schema, create tables and constraints once using scripts 01 and 02.
3. Import the CSV into `STG_TICKETS`; map all 19 CSV columns to their corresponding staging columns.
4. Check staging count and distinct `source_row_number` count.
5. Run scripts 03–06 in order and compare outputs with the Python report.
6. If a quota error appears, stop; do not repeatedly retry or delete rows. Ask the database administrator for more quota or another schema.