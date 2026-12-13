# Cross-tool KPI reconciliation

**Updated:** 13 December 2026  
**Dataset:** Mendeley Data Help Desk Tickets, cleaned file: `data/processed/cleaned_tickets.csv`

## Result at a glance

- **Python and Power BI:** the previously inspected Power BI baseline uses the same complete cleaned CSV and its full-dataset KPIs match the Python summary.
- **Python and Oracle:** independently recalculated Python KPIs match read-only Oracle queries on the same staged source rows, 1–52,500. Counts, priority/category distributions, SLA, reopened/weekend counts, and monthly trend counts agree.
- **Full three-tool reconciliation: NOT COMPLETE.** Oracle FreeSQL has only 52,500 of 66,691 rows in `STG_TICKETS`; 14,191 rows are absent. `HELPDESK_TICKET` is still empty. The Power BI report was not refreshed during this reconciliation. Therefore full-data Python/Power BI results must not be presented as matching full-data Oracle results.

## Definitions used

- A counted ticket has a nonblank ID and is not flagged as a later duplicate. This dataset has zero missing IDs and zero duplicates, so all staged rows qualify.
- Resolved means standardized status `Resolved` **and** a nonblank resolution timestamp. Unresolved is total counted tickets minus resolved tickets.
- Average resolution time is the mean `resolution_hours` for resolved tickets with a nonnegative duration. Tickets without a close time are excluded.
- SLA eligibility requires a nonblank SLA result under the project's assumed targets (Critical/Urgent 4h, High 8h, Medium 24h, Low 72h). Unknown priority has no target and is excluded. These are classroom assumptions, not official service policy.
- SLA breach % = breached eligible tickets / all eligible tickets × 100. Compliance % = (eligible − breached) / eligible × 100.

## KPI comparison

| KPI | Python: all 66,691 | Power BI: all 66,691 (prior observation) | Python: source rows 1–52,500 | Oracle `STG_TICKETS`: source rows 1–52,500 |
|---|---:|---:|---:|---:|
| Total tickets | 66,691 | 66,691 | 52,500 | 52,500 |
| Resolved | 65,838 | 65,838 | 52,477 | 52,477 |
| Pending | 265 | 265 | 5 | 5 |
| Open | 191 | 191 | 5 | 5 |
| Unresolved | 853 | 853 | 23 | 23 |
| Average resolution hours | 18,482.54866 (18,482.55) | 18,482.55 | 22,932.58900594 | 22,932.58901 |
| SLA-eligible tickets | 31,873 | 31,873 | 18,557 | 18,557 |
| SLA breaches | 25,828 | 25,828 | 15,046 | 15,046 |
| SLA breach percentage | 81.03410% (81.03%) | 81.03% | 81.07992% | 81.07992% |
| SLA compliant tickets | 6,045 | 6,045 | 3,511 | 3,511 |
| SLA compliance percentage | 18.96590% (18.97%) | 18.97% | 18.92008% | 18.92008% |
| Reopened | 2,123 | 2,123 (card showed compact “2K”) | 1,531 | 1,531 |
| Weekend-created | 15,674 | 15,674 | 12,527 | 12,527 |

The Power BI values are from the earlier recorded Desktop inspection; I did not reopen or refresh the PBIX during this reconciliation. Oracle numbers are from executed, read-only queries against staging, not the empty reporting fact table.

## Distribution and monthly checks

Priority counts matched exactly on the 52,500-row subset:

| Priority | Python | Oracle |
|---|---:|---:|
| Critical | 331 | 331 |
| High | 838 | 838 |
| Low | 236 | 236 |
| Medium | 17,175 | 17,175 |
| Unknown | 33,920 | 33,920 |

All 15 category counts matched. Larger groups: Ticket 33,681; Service 4,050; Subtask 4,741; Story 4,497; Hd Service 1,300. The 192 monthly buckets (April 2007–March 2023) sum to 52,500. Python and Oracle produced the same SHA-256 fingerprint for the sorted `YYYY-MM:ticket_count` series: `0D39582CE81B270A281CA7B219E5B966EB1642823794186D5018FD95D3A55175`.

## Data-quality and SLA checks executed

| Check on the shared subset | Python | Oracle | Result |
|---|---:|---:|---|
| Missing ticket IDs | 0 | 0 | Match |
| Duplicate ticket IDs | 0 | 0 | Match |
| Invalid creation timestamps | 0 | 0 | Match |
| Invalid resolution timestamps | 0 | 0 | Match |
| Negative resolution durations | 0 | 0 | Match |
| Missing close timestamps | 23 | 23 | Match; unresolved, no duration invented |
| Reopened | 1,531 | 1,531 | Match |
| Weekend-created | 12,527 | 12,527 | Match |
| SLA flag vs `resolution_hours > sla_target_hours` | — | 0 mismatches / 18,557 eligible | Pass for loaded subset |
| SLA cases within 0.0001 hour of target | — | 0 | None observed |

The full Python dataset has 853 missing close times, 2,123 reopened, and 15,674 weekend-created. The prior independent 20-ticket duration check is documented in `reports/manual_resolution_verification.md` (20/20 matched); it was not rerun in this reconciliation.

## Precision note

Oracle staging stores `resolution_hours` as `NUMBER(12,4)` while Python retains more decimal places. The shared-subset mean differs by about `0.00000406` hour (about 0.015 seconds), which rounds to the same 2-decimal KPI. Imported timestamp strings retain whole seconds, while original source timestamps may include fractions; recomputing durations from imported timestamps can therefore differ slightly. SLA flags had zero mismatches against stored target/duration on loaded rows.

## What this does and does not validate

Oracle checks were read-only `SELECT` queries against `STG_TICKETS`. They validate the staged subset and imported flags, not the reporting ETL into `HELPDESK_TICKET`; that table has zero ticket rows, so reporting views still have no populated facts. SQL scripts `04_analysis_queries.sql`–`06_validation.sql` have not passed against a complete loaded fact table.

The Power BI PBIX is known from the prior inspection to use the same full cleaned CSV as Python. It was not freshly opened/refreshed for this report. No CSV/Oracle data sources were mixed.

## Remaining blocker

The Oracle `USERS` quota is 10,485,760 bytes and was full. It accepted 52,500 continuous unique rows, then returned `ORA-01536`; 14,191 remain unimported. A 13-column compact file is available, but trying it in this schema would require clearing/rebuilding `STG_TICKETS`, a permanent database deletion, and might still exceed quota after table/index overhead. No table was cleared or overwritten. Full reconciliation needs a schema with sufficient quota, or explicit authorization to attempt staging replacement after preserving the current rows.

**Reproduce the Python side:** from the project root run `python reconcile_kpis.py`. It recalculates full Python KPIs and checks the shared subset against a saved Oracle query snapshot; it does not connect to Oracle.

**Final status: subset reconciliation passed; full three-tool reconciliation remains incomplete.**