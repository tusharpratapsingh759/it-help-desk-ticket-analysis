# Final Audit Checklist — IT Help-Desk Ticket Analysis

| Requirement | Status | Evidence / next action |
|---|---|---|
| Public dataset and attribution | COMPLETE | Mendeley Data v3; DOI `10.17632/btm76zndnt.3`; CC BY 4.0; original source retained. |
| Python cleaning and EDA | COMPLETE | Scripts previously ran on 66,691 genuine source rows; no synthetic data is presented as real. |
| Data-quality edge cases | COMPLETE FOR THIS DATASET | Full dataset: zero missing/duplicate IDs, invalid timestamps, and negative durations; 853 missing closes, 2,123 reopened, 15,674 weekend-created. |
| 20 duration calculations | COMPLETE (PRIOR RUN) | `reports/manual_resolution_verification.md` records 20/20 manually checked; not rerun during this reconciliation. |
| Python KPIs | COMPLETE | Full-data measures are in `reports/analysis_summary.md`. |
| Oracle schema, constraints, views | CREATED; FACT LOAD INCOMPLETE | Objects exist in FreeSQL; `HELPDESK_TICKET` has zero rows. Do not rerun DDL. |
| Python–Oracle KPI reconciliation | PASS FOR SHARED SUBSET ONLY | Same source rows 1–52,500 matched on core KPIs, all priority/category counts, quality checks, SLA and 192 monthly buckets. |
| Full Oracle dataset | NEEDS DATABASE ACTION | 14,191 of 66,691 rows missing after `ORA-01536`; 10 MiB quota is full. Use a larger-quota schema. Clearing current staging requires explicit authorization. |
| Python–Power BI reconciliation | MATCHED IN PRIOR DESKTOP REVIEW | Both use the full cleaned CSV and recorded baselines match. PBIX was not refreshed in this reconciliation. |
| Full three-tool reconciliation | INCOMPLETE | Oracle has only the subset and reporting fact table is empty. Do not claim full three-way validation. |
| Power BI PBIX and interactions | COMPLETE WITH RECORDED LIMITATIONS | Three pages and tested slicers/drill/tooltip/navigation are documented; reopened card previously displayed compact `2K`. |
| Documentation and GitHub-ready files | COMPLETE AS LOCAL DRAFT | Attribution, instructions and `.gitignore` exist; no GitHub push was made. |
| Presentation and viva materials | COMPLETE | 10-slide deck and 45 beginner-friendly viva Q&A are included. |
| Narrated demo video | UPDATE REQUIRED BEFORE SUBMISSION | Existing 5:27 MP4 predates KPI reconciliation and contains stale Oracle narration. `FINAL_SUBMISSION/demo/narration.json` is corrected; regenerate/review MP4. |

**Overall readiness:** Python and Power BI full-data deliverables have recorded validation. Oracle subset reconciliation is now validated. The project remains **partially ready** until the full Oracle import and reporting fact-table validation are completed. See `reports/cross_tool_reconciliation.md` for exact values and limitations.