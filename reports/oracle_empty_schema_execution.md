# Oracle Empty-Schema Execution Record (historical)

This note records the initial schema-only test performed before the staging CSV import. It is retained to explain why the first run returned empty results; it is not the current Oracle data status.

## Initial test

The project's four views were created and confirmed in `USER_VIEWS`:

- `V_TICKET_DETAIL`
- `V_MONTHLY_TICKET_KPIS`
- `V_PRIORITY_KPIS`
- `V_UNRESOLVED_TICKETS`

At that earlier point, the analysis queries ran against an empty `HELPDESK_TICKET` table and returned no ticket KPI rows. The constraint script had also been run a second time and returned duplicate-constraint errors (including ORA-02264); the original constraints remained enabled.

## Updated current state (13 December 2026)

A later CSV import loaded source rows 1–52,500 into `STG_TICKETS`, not into `HELPDESK_TICKET`. Oracle queries against the stage were compared with Python on the identical subset and matched for counts, average resolution time to two decimals, SLA count/rate, priority/category groups, reopened/weekend counts, and monthly trend buckets. The fact table still contains zero rows, so saved reporting views and queries against that model have not been tested on populated facts.

The complete CSV contains 66,691 rows. The remaining 14,191 could not be loaded after the FreeSQL 10 MiB quota was exhausted (`ORA-01536`). Do not rerun DDL or claim full-dataset Oracle validation. For complete results, use a schema with adequate quota; see `Oracle_Load_Execution_Report.md` and `../Database_Documentation.md`.