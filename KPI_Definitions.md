# KPI Definitions

Ticket count measures use rows with a nonblank ticket ID and exclude later duplicates. Problem rows remain in the cleaned file and are reported.

| KPI | Rule | Actual result |
|---|---|---:|
| Total tickets | Eligible rows after ID/duplicate rule | 66,691 |
| Resolved | Status is `Resolved` and valid resolved timestamp exists | 65,838 |
| Pending | Status equals `Pending` | 265 |
| Open | Status equals `Open` | 191 |
| Unresolved | Total minus resolved; includes pending, open and other unfinished statuses | 853 (1.28%) |
| Resolution hours | (resolved timestamp − created timestamp) in elapsed UTC hours; average valid nonnegative durations of resolved tickets | 18,482.55 h |
| Reopened | A reopen history event/source flag or reopened current status | 2,123 (3.18% of total) |
| Weekend | Created on Saturday/Sunday UTC | 15,674 (23.50% of total) |
| SLA eligible | Known priority has an assumed target and a result can be evaluated | 31,873 |
| SLA breach | Resolved elapsed hours exceed assumed Critical/Urgent 4h, High 8h, Medium 24h, Low 72h target | 25,828 |
| SLA breach rate | 25,828 / 31,873 | 81.03% |
| SLA compliance | (31,873 − 25,828) / 31,873 | 18.97% |

The dataset supplies no official SLA target or result. These SLA rates are scenario calculations only, not company policy. Unknown priorities are excluded. Resolution uses wall-clock time, not business hours. A reopened ticket may also later be resolved.
