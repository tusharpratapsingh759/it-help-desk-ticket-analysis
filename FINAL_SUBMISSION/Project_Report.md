# Project Report — IT Help-Desk Ticket Analysis

## Introduction

Help desks receive requests about software, access, devices and services. Ticket analysis can summarize demand, resolution time, unresolved work and service patterns. This project uses Pandas, Oracle SQL and Power BI on a public masked ticket dataset.

## Objectives and tools

The goals are to clean records, measure volume and elapsed resolution, analyze priority/category/status, identify reopened and weekend tickets, demonstrate an assumed SLA calculation, design an Oracle model and build an interactive Power BI report. Technologies: Python, Pandas, Oracle SQL/PLSQL, Power BI Desktop, CSV, Git and VS Code.

## Dataset

Mendeley Data, *Help Desk Tickets* v3, Mohammad Abdellatif, DOI [10.17632/btm76zndnt.3](https://doi.org/10.17632/btm76zndnt.3), CC BY 4.0. It is masked historical data covering January 2007–March 2023. Original issue and history CSVs are stored in `data/raw/`.

## Method

Pandas parses timestamps as UTC, standardizes labels, preserves source values, flags quality issues and calculates elapsed hours. A record counts as resolved only if its status is Resolved and it has a valid close time. Missing close times are not filled in. Twenty original timestamp pairs were independently recalculated with Python `datetime`; all 20 matched.

## Results

There are 66,691 tickets; 65,838 resolved; 265 pending; 191 open; and 853 unresolved. Average elapsed resolution time is 18,482.55 hours; median is 837.81 hours, indicating a long-duration tail. Reopened: 2,123 (3.18%). Weekend-created: 15,674 (23.50%). With classroom-only targets, SLA breach is 81.03% of 31,873 eligible tickets. The dataset has no official SLA policy, so this is illustrative only.

## Oracle and Power BI

Oracle tables, constraints and four views were created in FreeSQL. Queries ran against empty tables. The source CSV was not imported, so no data-backed SQL results or Oracle reconciliation exist. The saved PBIX uses the same cleaned CSV and has three pages: an overview with six KPIs, category and date-trend charts; an SLA page with assumed breach metrics by priority/category; and a ticket-analysis page with reopened/unresolved, status, weekend and date trend visuals. Synced date, category, priority and status filters were tested across pages. Date drill-down, tabs and a standard tooltip were also checked. The Total, Resolved and Average Resolution cards show full values. The reopened card displays 2K for its underlying 2,123 measure. See `reports/cross_tool_reconciliation.md` for exact observed comparisons and the Oracle blocker.

## Conclusion

Python data preparation, the independent 20-ticket duration check, the saved three-page PBIX, the 10-slide presentation, and a 5:27 narrated MP4 walkthrough are prepared. Complete end-to-end validation still requires importing all rows into Oracle and reconciling its metrics. The MP4 is a narrated slide walkthrough, not a live software capture. See `FINAL_AUDIT_REPORT.md` for the requirement checklist.
