# Final End-to-End Audit Report — IT Help-Desk Ticket Analysis

**Project 27 · II Year Data Analyst Project List**  
**Updated:** 13 December 2026  
**Project folder:** `it-help-desk-ticket-analysis`

## Executive result

The 66,691-row public dataset has a working Python cleaning/analysis pipeline and a saved three-page Power BI PBIX. Earlier validation records document a 20-ticket manual duration check (20/20 matched) and Power BI interaction checks. This reconciliation adds a verified comparison between Python and the **same 52,500-row subset** staged in Oracle: core metrics, all priority/category counts, SLA checks, and monthly buckets matched.

The project is **not fully end-to-end validated**. Oracle FreeSQL stopped at 52,500 of 66,691 rows because the 10 MiB USERS quota is full. The reporting fact table `HELPDESK_TICKET` has zero rows. The full Oracle load, reporting ETL/view validation, and full three-way Python–Oracle–Power BI reconciliation remain incomplete. Nothing was cleared or overwritten.

## Requirement checklist

| College requirement | Status | Evidence / remaining action |
|---|---|---|
| Public help-desk dataset and attribution | COMPLETE | Mendeley Data v3, DOI `10.17632/btm76zndnt.3`, CC BY 4.0. Raw files are in `data/raw/`. |
| Python datetime resolution calculation | COMPLETE | Cleaning calculates elapsed hours from parsed source timestamps; scripts previously ran successfully. |
| Verify at least 20 calculations | COMPLETE (PRIOR RUN) | `reports/manual_resolution_verification.md` records 20/20 independently recalculated pairs. |
| Missing close-time handling | COMPLETE | Full dataset has 853 missing close times; these are not counted resolved and no time is invented. |
| Reopened tickets | COMPLETE | Full dataset: 2,123 (3.18%) flagged. |
| Weekend tickets | COMPLETE | Full dataset: 15,674 (23.50%) created on a weekend. |
| Missing/duplicate IDs, invalid dates, negative duration | COMPLETE FOR OBSERVED DATA | Full dataset reports zero for each issue; checks and flags are retained. |
| Average resolution time | COMPLETE IN PYTHON / POWER BI | 18,482.55 elapsed hours; unresolved tickets excluded. |
| SLA calculation | COMPLETE AS ASSUMED EXAMPLE | Full Python/Power BI: 25,828 / 31,873 eligible = 81.03%. Source has no official SLA policy. |
| Priority and category analysis | COMPLETE IN PYTHON / POWER BI | Full-data summaries and visuals exist. |
| Oracle DDL, constraints, ER diagram, views | CREATED WITH LIMITATION | Objects exist in FreeSQL; populated fact-table validation remains pending. |
| Oracle import and SQL KPIs | PARTIALLY COMPLETE | 52,500 rows staged; Python/Oracle subset comparison passed. 14,191 rows missing and reporting fact table empty due to quota. |
| Power BI PBIX (3 pages) | COMPLETE WITH LIMITATIONS | Saved PBIX is in `power_bi/` and `FINAL_SUBMISSION/power_bi/`; it uses the cleaned CSV only. |
| Power BI slicers/drill/navigation | TESTED IN PRIOR DESKTOP REVIEW | Date/priority/category/status filters, drill, tooltip and report tabs were recorded as exercised. Reopened card displayed compact `2K` for 2,123. Not freshly retested today. |
| Cross-tool KPIs | PARTIAL | Python and Power BI full baselines match in prior review; Python and Oracle match on source rows 1–52,500. Full three-way comparison awaits complete Oracle load. |
| Documentation and GitHub preparation | COMPLETE AS LOCAL DRAFT | Docs and `.gitignore` exist; no GitHub push occurred. |
| Presentation and demo | PRESENT; VIDEO UPDATE REQUIRED | 10-slide deck exists. The 5:27 MP4 predates this reconciliation and has stale Oracle narration; its narration source is corrected, but regenerate/review the MP4 before submission. |

## KPI reconciliation executed in this audit

Python Pandas loaded `data/processed/cleaned_tickets.csv` and computed full-dataset values and the subset `source_row_number <= 52,500`. Read-only Oracle `SELECT` queries ran against `STG_TICKETS`. Results on identical subset rows:

| KPI | Python subset | Oracle stage | Outcome |
|---|---:|---:|---|
| Tickets | 52,500 | 52,500 | Match |
| Resolved / pending / open | 52,477 / 5 / 5 | 52,477 / 5 / 5 | Match |
| Unresolved | 23 | 23 | Match |
| Average resolution hours | 22,932.58900594 | 22,932.58901 | Same to 2 decimals |
| SLA eligible / breached | 18,557 / 15,046 | 18,557 / 15,046 | Match |
| SLA breach rate | 81.07991593% | 81.07992% | Match |
| Reopened / weekend | 1,531 / 12,527 | 1,531 / 12,527 | Match |

All priority groups and all category groups matched. The 192 monthly buckets sum to 52,500; sorted Python and Oracle month/count fingerprints matched. Oracle found zero SLA flag mismatches among 18,557 eligible staged rows. Full Python values are 66,691 total, 65,838 resolved, 853 unresolved, 18,482.55-hour mean, 2,123 reopened, 15,674 weekend, and 81.03% breach among 31,873 eligible.

Power BI values above come from the earlier Desktop inspection; the PBIX uses the same complete cleaned CSV but was not refreshed in this audit. `reports/cross_tool_reconciliation.md` gives full definitions, distributions, checks, and precision notes.

## Oracle blocker and interpretation

Oracle verified 52,500 unique, continuous staging rows (1–52,500). Further inserts returned `ORA-01536`. `USER_TS_QUOTAS` showed 10,485,760 of 10,485,760 bytes allocated. Missing source rows are 52,501–66,691. Read-only stage queries provided subset results, but `HELPDESK_TICKET` is empty; saved reporting queries/views have not been validated on loaded fact rows. A compact 13-column import exists but would require clearing current staging first and might still exceed quota with table/index overhead. No database rows were deleted.

Resolution values have small precision differences: Python retains more decimals, Oracle staging uses `NUMBER(12,4)`, and imported timestamps are whole-second strings while original timestamps may contain fractions. The subset average agrees at two decimals. SLA flags matched stored assumed targets/durations on all eligible staged rows.

## Python and Power BI evidence

Earlier run evidence records successful execution of `data_cleaning.py`, `exploratory_data_analysis.py`, `verify_resolution_times.py`, and `prepare_oracle_import.py`. In this reconciliation, `reconcile_kpis.py` was created and executed; full Python KPI calculation and comparisons to the recorded Oracle subset snapshot all passed. Python documents missing values, duplicates, invalid timestamps, weekend/reopened events, and assumed SLA targets. The manual 20-ticket duration check is recorded separately.

The PBIX uses the cleaned CSV as its only source and has Executive Overview, SLA Performance, and Ticket Analysis pages. Prior inspection recorded working date, priority, category, and status slicers, date drill, standard tooltip, and report tabs. The PBIX was not newly opened or refreshed during this KPI reconciliation; this report does not claim a fresh Power BI test.

## Remaining work

1. Use an authorized Oracle account/schema with enough quota for 66,691 records, staging overhead, and reporting tables.
2. Import the full CSV, verify 66,691 rows and distinct source row numbers, then run SQL scripts 03–06. Compare populated reporting-model output with Python and refresh/check Power BI.
3. If reusing current FreeSQL, preserve/export current staging and obtain explicit permission before clearing it. The 10 MiB quota is full, so even the compact CSV may fail.
4. Reopen the PBIX on the submission computer and verify that its source path resolves.
5. Push to GitHub only after the user reviews and authorizes publication.

## Final readiness

**Status: PARTIALLY READY.** Python and Power BI full-data deliverables have recorded validation. The Python–Oracle subset reconciliation passed. Full Oracle loading and populated-fact validation remain blocked by quota, so full three-tool reconciliation cannot honestly be marked complete. See `reports/cross_tool_reconciliation.md` and `reports/Oracle_Load_Execution_Report.md` for evidence.