"""Summarize the cleaned help-desk tickets for a beginner-friendly report."""

from __future__ import annotations

from pathlib import Path
import sys

import pandas as pd


PROJECT_DIR = Path(__file__).resolve().parent
CLEANED_FILE = PROJECT_DIR / "data" / "processed" / "cleaned_tickets.csv"
SUMMARY_FILE = PROJECT_DIR / "reports" / "analysis_summary.md"


def unique_ticket_rows(tickets: pd.DataFrame) -> pd.DataFrame:
    """Exclude records without an ID and later duplicate IDs from KPIs only."""
    valid_id = tickets["ticket_id"].notna()
    not_duplicate = ~tickets["is_duplicate_ticket_id"].astype(bool)
    return tickets.loc[valid_id & not_duplicate].copy()


def percentage(part: int, whole: int) -> str:
    """Format a ratio as a percentage; show N/A when no valid denominator exists."""
    return f"{part / whole * 100:.2f}%" if whole else "N/A"


def markdown_table(series: pd.Series, count_name: str = "Tickets") -> str:
    """Turn a category count into a small Markdown table without extra libraries."""
    if series.empty:
        return "No values available."
    lines = [f"| Group | {count_name} |", "|---|---:|"]
    for label, count in series.items():
        lines.append(f"| {label} | {int(count):,} |")
    return "\n".join(lines)


def main() -> int:
    """Calculate the requested ticket KPIs and save them as Markdown."""
    if not CLEANED_FILE.exists():
        print("ERROR: cleaned_tickets.csv is missing. Run data_cleaning.py first.", file=sys.stderr)
        return 1
    tickets = pd.read_csv(CLEANED_FILE, parse_dates=["created_at", "resolved_at"])
    kpi = unique_ticket_rows(tickets)

    total = len(kpi)
    is_resolved = kpi["status"].eq("Resolved") & kpi["resolved_at"].notna()
    resolved = int(is_resolved.sum())
    pending = int(kpi["status"].eq("Pending").sum())
    open_count = int(kpi["status"].eq("Open").sum())
    unresolved = int((~is_resolved).sum())
    valid_resolution_hours = kpi.loc[
        is_resolved & kpi["resolution_hours"].notna() & kpi["resolution_hours"].ge(0),
        "resolution_hours",
    ]
    avg_hours = valid_resolution_hours.mean()
    median_hours = valid_resolution_hours.median()
    p90_hours = valid_resolution_hours.quantile(0.90)
    reopened = int(kpi["is_reopened"].astype(bool).sum())
    weekend = int(kpi["is_weekend_ticket"].astype(bool).sum())
    sla_known = kpi["sla_breached"].notna().sum()
    sla_breaches = int(kpi["sla_breached"].fillna(False).astype(bool).sum())
    sla_rate = percentage(sla_breaches, int(sla_known)) if sla_known else "Unavailable (source has no official SLA field)"

    monthly = kpi.dropna(subset=["created_month"]).groupby("created_month").size().sort_index()
    priority_counts = kpi["priority"].fillna("Unknown").value_counts().sort_index()
    category_counts = kpi["category"].fillna("Unknown").value_counts().sort_index()
    unresolved_by_status = kpi.loc[~kpi["status"].eq("Resolved"), "status"].value_counts().sort_index()
    unresolved_missing_close = int((~is_resolved & kpi["is_missing_close_time"].astype(bool)).sum())
    unresolved_no_valid_duration = int((~is_resolved & kpi["resolution_hours"].isna()).sum())

    lines = [
        "# Analysis Summary",
        "",
        "## What these results mean",
        "",
        "This report summarizes the rows in the cleaned input file. Confirm its provenance before treating any metric as a real project result. The KPI counts use one row per nonblank ticket ID; later rows with the same ID and rows with missing IDs remain in `cleaned_tickets.csv` and are documented in the quality report, but are not counted as separate tickets.",
        "",
        "## Key results",
        "",
        f"- **Total tickets:** {total:,}",
        f"- **Resolved tickets:** {resolved:,} ({percentage(resolved, total)})",
        f"- **Pending tickets:** {pending:,}",
        f"- **Open tickets:** {open_count:,}",
        f"- **Unresolved tickets:** {unresolved:,} ({percentage(unresolved, total)})",
        f"- **Average resolution time:** {avg_hours:.2f} hours" if pd.notna(avg_hours) else "- **Average resolution time:** Not available (no valid nonnegative durations)",
        f"- **Median resolution time:** {median_hours:.2f} hours" if pd.notna(median_hours) else "- **Median resolution time:** Not available",
        f"- **90th percentile resolution time:** {p90_hours:.2f} hours" if pd.notna(p90_hours) else "- **90th percentile resolution time:** Not available",
        f"- **Reopened tickets:** {reopened:,} ({percentage(reopened, total)})",
        f"- **Weekend-created tickets:** {weekend:,} ({percentage(weekend, total)})",
        f"- **SLA breach percentage:** {sla_rate}",
        "",
        "> SLA assumption: the source does not define an official SLA. This project uses the clearly labeled demonstration targets in the data-quality report (Critical/Urgent 4h, High 8h, Medium 24h, Low 72h); unknown priorities are excluded. These assumptions are not company policy and require faculty confirmation.",
        "",
        "## Tickets by priority",
        "",
        markdown_table(priority_counts),
        "",
        "## Tickets by category",
        "",
        "The category chart uses source `issue_type` (standardized in the cleaned `category` field). `issue_proj` is a masked project code and is preserved separately; it is not treated as ticket category.",
        "",
        markdown_table(category_counts),
        "",
        "## Monthly ticket trend",
        "",
        markdown_table(monthly, "Tickets created"),
        "",
        "## Unresolved tickets",
        "",
        f"- Unresolved tickets with no close timestamp: {unresolved_missing_close:,}",
        f"- Unresolved tickets with no valid resolution duration: {unresolved_no_valid_duration:,}",
        "",
        markdown_table(unresolved_by_status),
        "",
        "## Interpretation notes",
        "",
        "- Resolution hours are elapsed wall-clock time between creation and resolution timestamps, not business-hours time.",
        "- Monthly trends use the creation timestamp in UTC.",
        "- A resolved ticket may still have a reopened event in its history; reopened is reported as a separate indicator.",
        "- Use `data_quality_report.md` to understand missing IDs, duplicates, invalid dates, and other data-quality issues.",
    ]
    SUMMARY_FILE.parent.mkdir(parents=True, exist_ok=True)
    SUMMARY_FILE.write_text("\n".join(lines) + "\n", encoding="utf-8")
    print("\n".join(lines))
    print(f"\nSaved summary -> {SUMMARY_FILE}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

