# Power BI Dashboard Build and Validation Guide

## Saved report

The actual report is `power_bi/IT_Helpdesk_Ticket_Analysis.pbix` (latest save: 13 December 2026, 04:09). A matching copy is in `FINAL_SUBMISSION/power_bi/`. It uses the cleaned CSV as the single source in one `Tickets` table; there are no relationships to configure and no Oracle data is mixed into the report.

## Pages and visuals

### Executive Overview

- KPI cards: total 66,691; resolved 65,838; pending 265; average resolution 18,482.55 elapsed hours; assumed SLA compliance 18.97%; assumed breach 81.03%.
- Ticket counts by category and ticket trend by year, with date hierarchy drill-down.
- Priority slicer.

### SLA Performance

- Assumed SLA breach percentage, breach counts by priority and category, and compliance trend by created date.

### Ticket Analysis

- Reopened (2,123) and unresolved (853) cards; year trend; tickets by status; weekend versus weekday tickets.
- Created-date, category, priority and status slicers.

Date, category, priority and status slicers are synced across report pages. Tabs at the bottom navigate the three report pages. The report contains standard chart hover tooltips, not a custom tooltip page.

## Model and KPI definitions

One cleaned CSV table (`Tickets`) means no relationships are needed. Resolved requires status `Resolved` with a valid close timestamp. Pending counts status `Pending`; unresolved means no valid resolution. Resolution time is elapsed UTC hours. The source contains no official SLA policy; the 4/8/24/72-hour targets are classroom assumptions. The 81.03% breach rate applies to 25,828 of 31,873 eligible tickets. See `DAX_Measures.dax` and root `KPI_Definitions.md` for definitions.

## Interactions actually tested

- Navigated all three tabs and inspected each page.
- Pending status filtering changed the Overview, then clearing restored baseline.
- High priority changed the SLA rate to 80.69%, then clearing restored baseline.
- Advanced category selection changed the Overview count to 109, then clearing restored baseline.
- Date range slicer changed the results on other pages; clearing it restored baseline and the slicer displayed “No filters applied.”
- Year trend was drilled down to a lower date level and back up.
- Hover tooltip on the trend showed 2020 and 5,470 tickets.
- The report was saved after these checks; latest save time shown in Desktop was 04:09 on 13 December 2026.

The Total Tickets, Resolved Tickets and Average Resolution Time cards display full numeric values. The multi-card for Reopened Ticket Count still displays `2K` due Power BI compact formatting; underlying measure and Python value are 2,123. Other optional enhancements not present are a custom tooltip page and separate navigation buttons (report tabs already work).

## Reopen and check on your computer

1. Open `FINAL_SUBMISSION/power_bi/IT_Helpdesk_Ticket_Analysis.pbix` in Power BI Desktop.
2. Confirm each page renders and there is no source-file warning. If Power BI asks to locate the CSV, browse to `FINAL_SUBMISSION/data/processed/cleaned_tickets.csv`.
3. Try each slicer, switch page tabs, and click the drill arrow on a date trend. Use the eraser icon on slicers to clear filters.
4. Compare the all-data counts with `reports/analysis_summary.md`.
5. Press Ctrl+S after any needed path repair.

## Python comparison values

- Total 66,691; resolved 65,838; pending 265; unresolved 853.
- Average elapsed resolution 18,482.55 hours.
- Reopened 2,123; weekend-created 15,674 (23.50%).
- Assumed SLA eligible 31,873; breaches 25,828; breach 81.03%; compliance 18.97%.

Oracle-to-Power-BI reconciliation remains unavailable until the Oracle CSV import and SQL validation scripts are run against the ticket rows.
