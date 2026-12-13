"""Independently verify 20 real ticket durations using Python's datetime module.

Run after data_cleaning.py. The independent calculation uses only the original
CSV timestamps and standard-library datetime arithmetic, not Pandas duration
values. Results are saved under reports/.
"""

from __future__ import annotations

import csv
from datetime import datetime
from pathlib import Path


ROOT = Path(__file__).resolve().parent
RAW_FILE = ROOT / "data" / "raw" / "issues.csv"
CLEAN_FILE = ROOT / "data" / "processed" / "cleaned_tickets.csv"
REPORT_FILE = ROOT / "reports" / "manual_resolution_verification.md"
LIMIT = 20


def parse_source_datetime(value: str) -> datetime:
    """Parse an ISO datetime from the source, including a Z/UTC suffix."""
    text = value.strip()
    if text.endswith("Z"):
        text = text[:-1] + "+00:00"
    result = datetime.fromisoformat(text)
    if result.tzinfo is None:
        raise ValueError("Source timestamp has no timezone information")
    return result


def main() -> int:
    """Compare 20 resolved source rows with the cleaned Pandas duration."""
    if not RAW_FILE.exists() or not CLEAN_FILE.exists():
        raise FileNotFoundError("Run data_cleaning.py and ensure the original CSV is present first.")

    with CLEAN_FILE.open(encoding="utf-8-sig", newline="") as stream:
        cleaned_by_id = {row["ticket_id"]: row for row in csv.DictReader(stream) if row.get("ticket_id")}

    checked: list[dict[str, str]] = []
    with RAW_FILE.open(encoding="utf-8-sig", newline="") as stream:
        for source in csv.DictReader(stream):
            ticket_id = (source.get("id") or "").strip()
            status = (source.get("issue_status") or "").strip()
            created = (source.get("issue_created") or "").strip()
            closed = (source.get("issue_resolution_date") or "").strip()
            if not ticket_id or status.lower() not in {"closed", "done", "resolved", "complete", "completed"} or not created or not closed:
                continue
            if ticket_id not in cleaned_by_id:
                continue
            try:
                created_dt = parse_source_datetime(created)
                closed_dt = parse_source_datetime(closed)
            except ValueError:
                continue
            seconds = (closed_dt - created_dt).total_seconds()
            if seconds < 0:
                continue
            independent_hours = seconds / 3600
            cleaned_hours = float(cleaned_by_id[ticket_id]["resolution_hours"])
            matches = abs(cleaned_hours - independent_hours) < 1e-9
            checked.append({
                "id": ticket_id,
                "status": status,
                "priority": source.get("issue_priority", ""),
                "category": source.get("issue_type", ""),
                "created": created,
                "closed": closed,
                "python": f"{cleaned_hours:.8f}",
                "independent": f"{independent_hours:.8f}",
                "match": "MATCH" if matches else "MISMATCH",
            })
            if len(checked) == LIMIT:
                break

    if len(checked) < LIMIT:
        raise RuntimeError(f"Only {len(checked)} eligible real tickets found; at least {LIMIT} are required.")

    matches = sum(row["match"] == "MATCH" for row in checked)
    lines = [
        "# Manual Resolution-Time Verification",
        "",
        "This report selects the first 20 eligible real tickets from the downloaded Mendeley `issues.csv`. The independent result is calculated using Python's standard-library `datetime` subtraction from the original source timestamps, separately from the Pandas cleaner.",
        "",
        "Formula: `(closed timestamp - created timestamp).total_seconds() / 3600`.",
        "",
        "| Ticket ID | Status | Priority | Category / issue type | Created time (source UTC) | Closed time (source UTC) | Python result (hours) | Independent result (hours) | Match status |",
        "|---|---|---|---|---|---|---:|---:|---|",
    ]
    for row in checked:
        lines.append(
            f"| {row['id']} | {row['status']} | {row['priority']} | {row['category']} | {row['created']} | {row['closed']} | {row['python']} | {row['independent']} | {row['match']} |"
        )
    lines.extend(["", f"**Result: {matches}/{LIMIT} matched; {LIMIT - matches} mismatched.**", ""])
    REPORT_FILE.parent.mkdir(parents=True, exist_ok=True)
    REPORT_FILE.write_text("\n".join(lines), encoding="utf-8")
    print(f"Verified {len(checked)} original tickets: {matches} matches, {len(checked)-matches} mismatches.")
    print(f"Saved: {REPORT_FILE}")
    return 0 if matches == LIMIT else 1


if __name__ == "__main__":
    raise SystemExit(main())
