# Oracle Compact Import Preparation

**Prepared:** 13 December 2026

A smaller, genuine Oracle staging CSV was generated from the project's cleaned dataset using PowerShell `Import-Csv`/`Export-Csv`. It is not synthetic and does not change the original or cleaned CSV.

| Check | Result |
|---|---:|
| Rows | 66,691 |
| Columns | 13 |
| Unique source row numbers | 66,691 |
| Source row range | 1–66,691 |
| File size | 9,731,220 bytes (9.28 MiB) |
| Approximate UTF-8 field payload, without CSV quoting/delimiters | 7,063,383 bytes (6.74 MiB) |

The compact fields preserve ticket ID, timestamps, priority, category, status, resolution hours, reopened/weekend/SLA flags, SLA target and support agent. The source cleaning report found zero missing IDs, duplicate IDs, invalid timestamps and negative durations; the complete cleaned and 19-column CSV files remain unchanged.

## Oracle storage observation

Oracle FreeSQL reported a 10,485,760-byte USERS quota, fully allocated. Its segment query showed `STG_TICKETS` uses 9,437,184 bytes and the source-row primary-key index uses 1,048,576 bytes. The currently staged source rows are 1–52,500. `HELPDESK_TICKET` remains empty.

## Possible next attempt

The compact import may allow the complete dataset to fit, but this has not been tested in Oracle. To make room, the current 52,500-row `STG_TICKETS` table must be cleared/rebuilt, then the compact load must be transferred in small batches to the reporting table and staging space reclaimed. Clearing that database staging copy is a permanent delete in FreeSQL. The local cleaned CSV is preserved, but I have not cleared the Oracle table without explicit confirmation. Even with the smaller schema, FreeSQL's quota may still be too small for a complete star schema and indexes.

If approved, the attempt must be stopped if Oracle reaches ORA-01536 again. The current staging data is project-generated; no source CSV or Power BI data will be removed. The alternative is using a supported Oracle host with adequate quota.
