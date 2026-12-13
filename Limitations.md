# Limitations

- The data is masked historical data from one help-desk workflow; findings may not generalize.
- No official SLA thresholds, breach outcomes or business-hours calendar are provided. SLA percentages are illustrative assumptions.
- Resolution time is elapsed UTC wall-clock time; the mean (18,482.55h) is far above the median (837.81h), showing a long-duration tail.
- Category uses `issue_type`; `issue_proj` is a separate masked project code. Agent values are masked assignee identifiers.
- Oracle schema, constraints and four views exist, but no source ticket rows have been imported. SQL KPIs and SQL-to-Python comparisons are not validated on data.
- Power BI has three saved pages using only the cleaned CSV. Synced date/category/priority/status slicers, cross-page filtering, date drill-down, standard chart tooltip and tabs were tested. Total, resolved and average-resolution card labels show full values; the reopened-ticket card shows `2K` although its measure is 2,123. There is no custom tooltip page or separate page-navigation button.
- Genuine dashboard screenshots are in `reports/`; they were captured before the final card-format change. The actual PBIX is the current report. A narrated presentation MP4 is included in `FINAL_SUBMISSION/demo/`; it is not a live dashboard recording.
- Git is local and uncommitted; no GitHub push was made.
