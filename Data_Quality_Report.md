# Data Quality Report

The real Mendeley `issues.csv` run contains 66,691 rows and 58 source columns. Detailed field-by-field missing counts are in `reports/data_quality_report.md`.

| Check | Result | Treatment |
|---|---:|---|
| Missing ticket ID | 0 | Flag retained. |
| Duplicate ticket ID | 0 | Flag retained; no row deleted. |
| Missing created timestamp | 0 | Raw field retained. |
| Invalid created/resolved timestamp | 0 | Invalid text would remain in raw field and be flagged. |
| Missing close timestamp | 853 | Retained; no close value invented; not resolved. |
| Zero-hour duration | 0 | Rule keeps zero as valid; none appeared in eligible resolved rows. |
| Negative duration | 0 | Would be flagged and excluded from average. |
| Reopened | 2,123 (3.18%) | Source/history event flags. |
| Weekend created | 15,674 (23.50%) | Saturday/Sunday UTC. |
| Independent time checks | 20/20 matched | Original timestamps checked using standard-library `datetime`. |
| SLA source rule | None supplied | Project-only priority target assumptions; not official. |

Cleaning keeps source rows and raw fields, parses dates as UTC, flags data issues, and calculates duration only when timestamps are valid and ordered. Ticket KPI counting excludes blank IDs and later duplicate rows; this source had none. Resolution means elapsed UTC wall-clock hours, not business-hours time. `reports/manual_resolution_verification.md` contains the 20-ticket evidence.



