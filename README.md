# IT Help-Desk Ticket Analysis

**Project 27 · II Year Data Analyst Project List**

This project analyzes a public masked help-desk dataset with Python/Pandas, Oracle SQL and Power BI. Python cleaning and EDA ran successfully on 66,691 source rows. Python and the previously inspected Power BI baseline agree on the complete cleaned CSV. Oracle tables, constraints and four views exist; 52,500 source rows are in staging. Python and Oracle were reconciled successfully on that same subset, including monthly buckets and SLA checks. The Oracle quota prevented loading the remaining 14,191 rows, and the reporting fact table remains empty, so full-data three-way reconciliation is still incomplete. The saved PBIX contains three dashboard pages; slicers, date drill-down, standard tooltip and tabs were tested in the earlier Desktop review. The final 10-slide presentation is in FINAL_SUBMISSION.

## Verified Python results

- 66,691 tickets; 65,838 resolved; 265 pending; 191 open; 853 unresolved.
- Mean elapsed resolution time: 18,482.55 UTC hours. This is wall-clock time, not business hours; long records affect the mean.
- Reopened: 2,123 (3.18%). Weekend created: 15,674 (23.50%).
- No missing ticket IDs, duplicate IDs, invalid created/close timestamps or negative durations in this dataset. 853 tickets have no close time and remain unresolved.
- 20 original timestamp pairs were independently checked; all 20 matched.

SLA is an assumption-based classroom demonstration: Critical/Urgent 4h, High 8h, Medium 24h, Low 72h. 25,828 of 31,873 eligible tickets exceed these targets (81.03%). The source has no official SLA policy; do not describe this as official performance.

## Dataset and attribution

Mendeley Data, *Help Desk Tickets*, version 3, Mohammad Abdellatif, DOI [10.17632/btm76zndnt.3](https://doi.org/10.17632/btm76zndnt.3), licensed [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Original files are in `data/raw/`. Full source notes: `docs/dataset_source.md`.

## Beginner code guide

See [docs/python_beginner_guide.md](docs/python_beginner_guide.md) for a plain-English explanation of every important Python function.

## Run the Python pipeline in VS Code

Open this folder in VS Code, open a terminal at the project root, then run:

```powershell
python -m pip install -r requirements.txt
python data_cleaning.py
python exploratory_data_analysis.py
python verify_resolution_times.py
python prepare_oracle_import.py
python reconcile_kpis.py
```

Pandas is the only external Python dependency. The scripts use project-relative paths and leave raw inputs unchanged. Outputs are in `data/processed/` and `reports/`. `reconcile_kpis.py` recomputes Python KPIs and compares the Oracle-loaded subset with a recorded SQL snapshot; it does not connect to Oracle.

## Folder guide

- `data/raw/`: original public ticket/history CSVs and source ZIP.
- `data/processed/`: cleaned ticket CSV, 19-column Oracle import CSV, and a verified 13-column compact Oracle import option (prepared to address FreeSQL storage limits).
- `reports/`: KPI summary, data-quality report and independent calculation table.
- `sql/`: Oracle DDL, constraints, load, query, view and validation scripts; ER image.
- `power_bi/`: PBIX, DAX reference, theme and beginner build/validation guide.
- `FINAL_SUBMISSION/`: assembled copies of final source and deliverables.
- `backups/`: safety snapshots from before documentation refresh.

## Oracle and Power BI status

Oracle schema, constraints and four views exist in FreeSQL. A live insert placed 52,500 contiguous unique rows (source rows 1–52,500) into `STG_TICKETS`. Python and Oracle staging KPIs match on that subset, including SLA rates and month-by-month counts. The full CSV has 66,691 rows; 14,191 remain unimported after ORA-01536 at the fully allocated 10,485,760-byte USERS quota. `HELPDESK_TICKET` remains empty, so full-dataset Oracle and three-way reconciliation are not complete. Finish on an authorized Oracle account with adequate quota and run scripts 03–06. See `reports/cross_tool_reconciliation.md` and `Database_Documentation.md` for scope and steps.

The PBIX uses the same cleaned CSV and contains three pages: an executive overview with six KPI cards and category/trend visuals; an SLA page with a breach card, priority/category charts and an assumed compliance trend; and a ticket analysis page with reopened/unresolved cards, status and weekend charts. Date, category, priority and status slicers are synced across pages. Status, category and priority cross-page filtering and date drill-down were tested. The date slicer was tested across pages and cleared; Total, Resolved and Average Resolution cards show full values. The Reopened multi-card still displays 2K while the measure is 2,123. Standard tooltip and tab navigation work; custom tooltip page and separate navigator buttons were not added. See `power_bi/dashboard_build_guide.md`.

A 10-slide presentation and a 5:27 narrated MP4 are in `FINAL_SUBMISSION/`. The MP4 predates the latest reconciliation; its narration source is corrected, but regenerate the video before submission. It is not a live Power BI screen recording. The project was published privately to GitHub on 13 December 2026. Python–Oracle subset reconciliation passed; full Oracle import and full three-way KPI reconciliation remain required. See `FINAL_AUDIT_REPORT.md` and `reports/cross_tool_reconciliation.md`. 





## Power BI dashboard screenshots

These are genuine screenshots captured from the saved Power BI Desktop report:

- [Executive Overview](reports/powerbi_executive_overview.jpg)
- [SLA Performance](reports/powerbi_sla_performance.jpg)
- [Ticket Analysis](reports/powerbi_ticket_analysis.jpg)




