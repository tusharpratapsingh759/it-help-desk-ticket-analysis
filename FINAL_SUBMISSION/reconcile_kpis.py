"""Recalculate Python KPIs and compare the Oracle-loaded subset snapshot.

This beginner-friendly script does NOT connect to Oracle. It recomputes the
Python results and compares the first 52,500 source rows with read-only Oracle
results documented in reports/cross_tool_reconciliation.md.
"""
from __future__ import annotations

import hashlib
from pathlib import Path

import pandas as pd

ROOT = Path(__file__).resolve().parent
CSV_PATH = ROOT / "data" / "processed" / "cleaned_tickets.csv"
ORACLE_STAGED_ROWS = 52_500

# Snapshot of values returned by Oracle SELECT statements during the audit.
ORACLE_SUBSET = {
    "total": 52_500,
    "resolved": 52_477,
    "pending": 5,
    "open": 5,
    "unresolved": 23,
    "average_resolution_hours": 22_932.58901,
    "sla_eligible": 18_557,
    "sla_breaches": 15_046,
    "sla_breach_percentage": 81.07992,
    "reopened": 1_531,
    "weekend": 12_527,
    "missing_close": 23,
    "monthly_buckets": 192,
    "monthly_sha256": "0D39582CE81B270A281CA7B219E5B966EB1642823794186D5018FD95D3A55175",
    "priority_counts": {"Critical": 331, "High": 838, "Low": 236, "Medium": 17_175, "Unknown": 33_920},
    "category_counts": {"Assistance": 109, "Bug": 53, "Deployment": 76, "Epic": 396, "Hd Service": 1_300, "Project": 478, "Retrospective": 241, "Service": 4_050, "Sprint Summary": 208, "Story": 4_497, "Sub-Task": 433, "Subtask": 4_741, "Task": 1_415, "Ticket": 33_681, "Vacation": 822},
}


def as_true(values: pd.Series) -> pd.Series:
    """Convert common CSV true/false spellings into a True/False series."""
    if pd.api.types.is_bool_dtype(values):
        return values.fillna(False)
    return values.astype("string").str.strip().str.lower().isin({"true", "1", "yes", "y"})


def calculate_metrics(tickets: pd.DataFrame) -> dict:
    """Calculate ticket KPIs after excluding missing and duplicate IDs."""
    missing_id = as_true(tickets["is_missing_ticket_id"])
    duplicate_id = as_true(tickets["is_duplicate_ticket_id"])
    counted = tickets[tickets["ticket_id"].notna() & ~missing_id & ~duplicate_id].copy()
    counted["_duration"] = pd.to_numeric(counted["resolution_hours"], errors="coerce")

    resolved_mask = (
        counted["status"].eq("Resolved")
        & counted["resolved_at"].notna()
        & counted["_duration"].notna()
        & counted["_duration"].ge(0)
    )
    resolved = counted[resolved_mask]
    sla_flag = as_true(counted["sla_breached"])
    sla_eligible = counted["sla_breached"].notna()
    sla_count = int(sla_flag[sla_eligible].sum())
    sla_total = int(sla_eligible.sum())

    months = counted.groupby("created_month", dropna=True).size().sort_index()
    month_text = "|".join(f"{month}:{int(count)}" for month, count in months.items())
    month_hash = hashlib.sha256(month_text.encode("utf-8")).hexdigest().upper()

    return {
        "total": len(counted),
        "resolved": len(resolved),
        "pending": int(counted["status"].eq("Pending").sum()),
        "open": int(counted["status"].eq("Open").sum()),
        "unresolved": len(counted) - len(resolved),
        "average_resolution_hours": float(resolved["_duration"].mean()),
        "sla_eligible": sla_total,
        "sla_breaches": sla_count,
        "sla_breach_percentage": 100 * sla_count / sla_total if sla_total else 0.0,
        "reopened": int(as_true(counted["is_reopened"]).sum()),
        "weekend": int(as_true(counted["is_weekend_ticket"]).sum()),
        "missing_close": int(as_true(counted["is_missing_close_time"]).sum()),
        "missing_ids": int(missing_id.sum()),
        "duplicate_ids": int(duplicate_id.sum()),
        "invalid_created": int(as_true(counted["is_invalid_created_at"]).sum()),
        "invalid_resolved": int(as_true(counted["is_invalid_resolved_at"]).sum()),
        "negative_durations": int(as_true(counted["is_negative_resolution_time"]).sum()),
        "monthly_buckets": len(months),
        "monthly_sum": int(months.sum()),
        "monthly_sha256": month_hash,
        "priority_counts": {str(k): int(v) for k, v in counted.groupby("priority", dropna=False).size().items()},
        "category_counts": {str(k): int(v) for k, v in counted.groupby("category", dropna=False).size().items()},
    }


def main() -> None:
    """Read the CSV, print full results, and verify the shared Oracle subset."""
    if not CSV_PATH.exists():
        raise FileNotFoundError(f"Cleaned CSV not found: {CSV_PATH}")

    all_tickets = pd.read_csv(CSV_PATH, low_memory=False)
    subset = all_tickets[all_tickets["source_row_number"].le(ORACLE_STAGED_ROWS)]
    full = calculate_metrics(all_tickets)
    shared = calculate_metrics(subset)

    print("FULL CLEANED DATASET (Python)")
    for name in ("total", "resolved", "pending", "open", "unresolved", "average_resolution_hours", "sla_eligible", "sla_breaches", "sla_breach_percentage", "reopened", "weekend", "missing_close"):
        value = full[name]
        print(f"  {name}: {value:,.5f}" if isinstance(value, float) else f"  {name}: {value:,}")

    print(f"\nORACLE-SHARED SUBSET (source rows 1 through {ORACLE_STAGED_ROWS:,})")
    for name, oracle_value in ORACLE_SUBSET.items():
        python_value = shared[name]
        if name in {"monthly_sha256", "priority_counts", "category_counts"}:
            matches = python_value == oracle_value
        elif name in {"average_resolution_hours", "sla_breach_percentage"}:
            matches = abs(python_value - oracle_value) <= 0.00001
        else:
            matches = python_value == oracle_value
        print(f"  {name}: {'PASS' if matches else 'FAIL'}")
        if not matches:
            print(f"    Python: {python_value}\n    Oracle snapshot: {oracle_value}")
            raise AssertionError(f"Python and recorded Oracle values differ for {name}")

    for name in ("missing_ids", "duplicate_ids", "invalid_created", "invalid_resolved", "negative_durations"):
        if shared[name] != 0:
            raise AssertionError(f"Expected zero {name}; got {shared[name]}")
    if shared["monthly_sum"] != ORACLE_STAGED_ROWS:
        raise AssertionError("Monthly buckets do not sum to staged row count")

    print("\nPASS: Python metrics match the recorded Oracle staging snapshot.")
    print("NOTE: This script does not connect to Oracle. Full-data Oracle reconciliation remains incomplete.")


if __name__ == "__main__":
    main()