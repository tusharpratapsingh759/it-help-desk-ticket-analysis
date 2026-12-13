# Problem Statement

IT help desks receive service, access, hardware and software tickets. Managers need a consistent way to see ticket demand, time to resolution, outstanding work, reopen patterns and service-target results. This project cleans a masked public ticket dataset and measures these operations with Python/Pandas, Oracle SQL and Power BI.

## Objectives

1. Preserve and attribute the public dataset.
2. Calculate volume, resolution, unresolved, reopened, weekend and assumed SLA metrics.
3. Retain and report missing or invalid data instead of silently deleting it.
4. Prepare an Oracle relational model and a Power BI dashboard.
5. Reconcile tools only after the same data is available in each.

The source covers historical tickets and does not define official SLA policy. SLA outputs use clearly labeled classroom assumptions. Oracle data import/reconciliation and final Power BI interaction QA remain incomplete; see `FINAL_AUDIT_REPORT.md`.
