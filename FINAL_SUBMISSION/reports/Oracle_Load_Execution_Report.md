# Oracle Load and KPI Reconciliation Report

**Execution date:** 13 December 2026  
**Service:** Oracle FreeSQL 26ai, signed-in project schema  
**Source:** `data/processed/oracle_staging_import.csv`, generated from the cleaned public dataset

## What was executed

Project tables, constraints, and four reporting views exist in the schema. A live CSV import placed source rows 1–52,500 in `STG_TICKETS`. A query confirmed 52,500 rows, minimum source row 1, maximum 52,500, and 52,500 distinct source row numbers. A primary key on `source_row_number` prevents repeat batch rows.

Read-only Oracle `SELECT` queries were compared with a fresh Pandas calculation over the same first 52,500 rows of `cleaned_tickets.csv`:

| Metric | Python subset | Oracle staging | Result |
|---|---:|---:|---|
| Total | 52,500 | 52,500 | Match |
| Resolved | 52,477 | 52,477 | Match |
| Pending / Open | 5 / 5 | 5 / 5 | Match |
| Unresolved | 23 | 23 | Match |
| Average resolution hours | 22,932.58900594 | 22,932.58901 | Same at 2 decimals |
| SLA eligible / breached | 18,557 / 15,046 | 18,557 / 15,046 | Match |
| SLA breach percentage | 81.07991593% | 81.07992% | Match |
| Reopened / weekend | 1,531 / 12,527 | 1,531 / 12,527 | Match |

All priority groups and all 15 category groups matched. The 192 monthly ticket-count buckets also matched; Python and Oracle's sorted bucket-series fingerprint was `0D39582CE81B270A281CA7B219E5B966EB1642823794186D5018FD95D3A55175`.

On this subset both sides found zero missing IDs, duplicate IDs, invalid timestamps, or negative durations, and 23 tickets without close times. Oracle's SLA check found zero mismatches against `resolution_hours > sla_target_hours` among 18,557 eligible records, with no rows within 0.0001 hour of the target.

## Limit and actual error

The source CSV has 66,691 records, so 14,191 are not in Oracle. Further inserts returned `ORA-01536: space quota exceeded for tablespace 'USERS'`. The `USER_TS_QUOTAS` check showed 10,485,760 bytes maximum and all 10,485,760 bytes allocated. `HELPDESK_TICKET` remains empty; the partial staging data was not promoted. Do not treat these subset results as full-dataset SQL KPIs.

Saved reporting queries and views target `HELPDESK_TICKET`/the reporting model. They were previously tested on an empty fact table and have not been validated against fully loaded facts. The current reconciliation queries against staging were read-only. No table was truncated, overwritten, or dropped.

## How to finish the Oracle side

Use an authorized Oracle schema with enough tablespace for the import and reporting tables. Import all 66,691 rows into `STG_TICKETS`, verify row count and unique source row numbers, then run `03_load_data.sql`, `04_analysis_queries.sql`, `05_create_views.sql`, and `06_validation.sql` in the documented order. Compare full-data SQL values to Python and Power BI. Do not rerun table/constraint scripts against existing objects.

The compact import file has 66,691 rows and is 9.28 MiB, but the current quota is already full. Attempting it here would require clearing the current 52,500 staging rows first, which is a permanent database delete and has not been authorized. The safer route is a larger-quota schema.

See `reports/cross_tool_reconciliation.md` for definitions and complete results, and `Database_Documentation.md` for beginner setup steps.