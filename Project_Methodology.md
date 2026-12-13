# Project Methodology

1. Download Mendeley *Help Desk Tickets* v3 and preserve `issues.csv` and its history file unchanged under `data/raw/`.
2. Use Pandas to parse UTC dates, standardize priority/category/status, retain original columns and flag missing IDs, duplicate IDs, invalid dates, missing close times, negative duration, weekend creation and reopen events.
3. Calculate resolution only for a resolved status with a valid close time. Missing close times stay missing. Use elapsed wall-clock UTC hours.
4. Generate quality and KPI reports. Independently verify 20 original timestamp pairs with Python `datetime`; all 20 matched.
5. Prepare a 19-column staging CSV for Oracle. Schema and constraints were created in Oracle FreeSQL; data import and downstream SQL validation are pending.
6. Load the same cleaned CSV into Power BI Desktop. The saved PBIX contains selected visuals and KPI cards; required interactions and full validation are pending.

Assumptions: weekend means Saturday/Sunday in UTC; no business-hours calendar is available; SLA thresholds are classroom assumptions only. Category maps to source `issue_type`; `issue_proj` is a separate masked project code. See the report files for details.
