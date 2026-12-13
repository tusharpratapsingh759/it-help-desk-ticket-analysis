"""Clean the public Mendeley Help Desk Tickets dataset.

Run this script from the project folder with:
    python data_cleaning.py

The script never edits the source files. It saves a cleaned CSV and a quality
report under data/processed and reports, respectively.
"""

from __future__ import annotations

from pathlib import Path
import re
import sys

import pandas as pd


PROJECT_DIR = Path(__file__).resolve().parent
RAW_DIR = PROJECT_DIR / "data" / "raw"
PROCESSED_DIR = PROJECT_DIR / "data" / "processed"
REPORTS_DIR = PROJECT_DIR / "reports"
TICKET_FILE = RAW_DIR / "issues.csv"
HISTORY_FILE = RAW_DIR / "issues_change_history.csv"
OUTPUT_FILE = PROCESSED_DIR / "cleaned_tickets.csv"
QUALITY_FILE = REPORTS_DIR / "data_quality_report.md"

# College-project demonstration policy only; not an official company SLA.
ASSUMED_SLA_TARGET_HOURS = {
    "Critical": 4.0,
    "Urgent": 4.0,
    "High": 8.0,
    "Medium": 24.0,
    "Low": 72.0,
}


def find_column(frame: pd.DataFrame, options: list[str]) -> str | None:
    """Return the first matching column, ignoring case and punctuation."""
    normalized = {
        re.sub(r"[^a-z0-9]", "", str(column).lower()): column
        for column in frame.columns
    }
    for option in options:
        key = re.sub(r"[^a-z0-9]", "", option.lower())
        if key in normalized:
            return normalized[key]
    return None


def read_csv_safely(path: Path) -> pd.DataFrame:
    """Read a CSV while keeping IDs as text and accommodating common encodings."""
    if not path.exists():
        raise FileNotFoundError(
            f"Required file not found: {path}\n"
            "Download the Mendeley dataset and copy issues.csv and "
            "issues_change_history.csv into data/raw. See docs/dataset_source.md."
        )
    try:
        return pd.read_csv(path, dtype=str, keep_default_na=False, encoding="utf-8-sig")
    except UnicodeDecodeError:
        return pd.read_csv(path, dtype=str, keep_default_na=False, encoding="latin-1")


def clean_text(series: pd.Series) -> pd.Series:
    """Trim spaces and turn blank strings into missing values."""
    result = series.astype("string").str.strip()
    return result.mask(result.eq(""))


def parse_datetime(series: pd.Series) -> pd.Series:
    """Convert date text into real datetimes; unparseable text becomes missing."""
    return pd.to_datetime(clean_text(series), errors="coerce", format="mixed", utc=True)


def standardize_status(value: object) -> str:
    """Map common status spellings to a small, consistent set of labels."""
    if pd.isna(value) or not str(value).strip():
        return "Unknown"
    text = re.sub(r"[_-]+", " ", str(value).strip().lower())
    if "reopen" in text:
        return "Reopened"
    if any(word in text for word in ("resolved", "closed", "done", "complete")):
        return "Resolved"
    if any(word in text for word in ("pending", "hold", "wait")):
        return "Pending"
    if any(word in text for word in ("open", "progress", "new", "assigned")):
        return "Open"
    return text.title()


def normalize_category(value: object) -> str:
    """Trim and standardize category text without guessing a new category."""
    if pd.isna(value) or not str(value).strip():
        return "Unknown"
    return re.sub(r"\s+", " ", str(value).strip()).title()


def normalize_priority(value: object) -> str:
    """Standardize common priority labels while retaining unfamiliar values."""
    if pd.isna(value) or not str(value).strip():
        return "Unknown"
    text = re.sub(r"[_-]+", " ", str(value).strip().lower())
    mapping = {
        "blocker": "Critical", "critical": "Critical", "highest": "Critical",
        "urgent": "Urgent", "high": "High", "major": "High",
        "medium": "Medium", "normal": "Medium", "moderate": "Medium",
        "low": "Low", "minor": "Low", "lowest": "Low",
    }
    return mapping.get(text, text.title())


def identify_reopened(history: pd.DataFrame | None) -> set[str]:
    """Find ticket IDs whose status history contains a reopened status/event."""
    if history is None or history.empty:
        return set()
    id_col = find_column(history, ["issue_id", "ticket_id", "issueid", "id", "issue_num"])
    if id_col is None:
        return set()
    status_cols = [
        find_column(history, [name])
        for name in ("status", "issue_status", "to_status", "new_status", "field_value", "value", "to_value", "change_to")
    ]
    status_cols = [column for column in status_cols if column]
    # History exports can store an event label separately from the new status.
    event_col = find_column(history, ["event", "change_type", "field", "field_name", "action"])
    if event_col:
        status_cols.append(event_col)
    if not status_cols:
        status_cols = list(history.columns)
    reopened_mask = pd.Series(False, index=history.index)
    for column in status_cols:
        reopened_mask |= history[column].astype(str).str.contains("reopen", case=False, na=False)
    ids = clean_text(history.loc[reopened_mask, id_col]).dropna().astype(str)
    return set(ids)


def main() -> int:
    """Clean source fields, add audit flags, and write a data-quality report."""
    PROCESSED_DIR.mkdir(parents=True, exist_ok=True)
    REPORTS_DIR.mkdir(parents=True, exist_ok=True)

    source = read_csv_safely(TICKET_FILE)
    history = read_csv_safely(HISTORY_FILE) if HISTORY_FILE.exists() else None
    original_columns = list(source.columns)

    # Mendeley issues.csv has both `id` and `issue_num`. `id` is the unique
    # ticket ID and matches `issueid` in the history file; issue_num repeats.
    id_col = find_column(source, ["ticket_id", "issue_id", "issueid", "id", "issue_num"])
    created_col = find_column(source, ["created_at", "created", "created_date", "issue_created", "start_time", "opened_at"])
    resolved_col = find_column(source, ["resolved_at", "resolution_date", "issue_resolution_date", "resolved_date", "closed_at"])
    priority_col = find_column(source, ["priority", "issue_priority"])
    # issue_type is the category-like source field. issue_proj is a project code.
    category_col = find_column(source, ["category", "issue_category", "issue_type", "issue_proj", "project", "queue"])
    status_col = find_column(source, ["status", "issue_status"])
    agent_col = find_column(source, ["support_agent", "assigned_agent", "assigned_to", "assignee_name", "assignee", "agent_name", "agent", "issue_assignee"])

    if id_col is None:
        raise ValueError(f"Could not identify a ticket ID column. Source columns: {original_columns}")
    if created_col is None:
        raise ValueError(f"Could not identify a created timestamp column. Source columns: {original_columns}")

    cleaned = source.copy()
    cleaned.insert(0, "source_row_number", range(1, len(source) + 1))
    cleaned["ticket_id"] = clean_text(source[id_col])
    cleaned["created_at_raw"] = clean_text(source[created_col])
    cleaned["created_at"] = parse_datetime(source[created_col])
    if resolved_col:
        cleaned["resolved_at_raw"] = clean_text(source[resolved_col])
        cleaned["resolved_at"] = parse_datetime(source[resolved_col])
    else:
        cleaned["resolved_at_raw"] = pd.NA
        cleaned["resolved_at"] = pd.NaT
    cleaned["priority"] = source[priority_col].map(normalize_priority) if priority_col else "Unknown"
    cleaned["category"] = source[category_col].map(normalize_category) if category_col else "Unknown"
    cleaned["status"] = source[status_col].map(standardize_status) if status_col else "Unknown"
    cleaned["support_agent"] = clean_text(source[agent_col]) if agent_col else pd.NA

    id_counts = cleaned["ticket_id"].value_counts(dropna=True)
    cleaned["is_missing_ticket_id"] = cleaned["ticket_id"].isna()
    cleaned["is_duplicate_ticket_id"] = cleaned["ticket_id"].notna() & cleaned["ticket_id"].duplicated(keep="first")
    cleaned["is_invalid_created_at"] = cleaned["created_at"].isna() & cleaned["created_at_raw"].notna()
    cleaned["is_missing_created_at"] = cleaned["created_at_raw"].isna()
    cleaned["is_missing_close_time"] = cleaned["resolved_at_raw"].isna()
    cleaned["is_invalid_resolved_at"] = cleaned["resolved_at"].isna() & cleaned["resolved_at_raw"].notna()
    cleaned["resolution_hours"] = (cleaned["resolved_at"] - cleaned["created_at"]).dt.total_seconds() / 3600
    cleaned["is_negative_resolution_time"] = cleaned["resolution_hours"] < 0
    cleaned.loc[cleaned["is_negative_resolution_time"], "resolution_hours"] = pd.NA

    created_valid = cleaned["created_at"].notna()
    cleaned["is_weekend_ticket"] = False
    cleaned.loc[created_valid, "is_weekend_ticket"] = cleaned.loc[created_valid, "created_at"].dt.dayofweek >= 5
    cleaned["created_month"] = cleaned["created_at"].dt.strftime("%Y-%m")

    reopened_ids = identify_reopened(history)
    reopened_col = find_column(source, ["reopened", "is_reopened", "reopen_count"])
    if reopened_col:
        if "count" in str(reopened_col).lower():
            source_reopened = pd.to_numeric(source[reopened_col], errors="coerce").fillna(0).gt(0)
        else:
            source_reopened = source[reopened_col].astype(str).str.strip().str.lower().isin(
                ["true", "yes", "1", "y", "reopened"]
            )
    else:
        source_reopened = pd.Series(False, index=source.index)
    cleaned["is_reopened"] = (
        cleaned["ticket_id"].astype("string").isin(reopened_ids)
        | source_reopened.reset_index(drop=True)
        | cleaned["status"].eq("Reopened")
    )

    # The source has no official SLA. To meet the college SLA exercise, use
    # explicitly assumed targets by priority. These are demo rules, not company
    # policy, and apply only to resolved rows with valid nonnegative durations.
    source_target_col = find_column(source, ["sla_target_hours", "sla_hours", "sla_target"])
    source_targets = pd.to_numeric(source[source_target_col], errors="coerce") if source_target_col else pd.Series(pd.NA, index=source.index, dtype="Float64")
    cleaned["sla_target_hours"] = source_targets.where(
        source_targets.notna(), cleaned["priority"].map(ASSUMED_SLA_TARGET_HOURS)
    )
    sla_col = find_column(source, ["sla_breached", "sla_breach", "sla_violation"])
    if sla_col:
        sla_values = source[sla_col].astype(str).str.strip().str.lower()
        source_sla = sla_values.map(
            {"yes": True, "true": True, "1": True, "breached": True,
             "no": False, "false": False, "0": False, "met": False}
        ).astype("boolean")
    else:
        source_sla = pd.Series(pd.NA, index=cleaned.index, dtype="boolean")
    eligible_assumed_sla = (
        cleaned["status"].eq("Resolved")
        & cleaned["resolved_at"].notna()
        & cleaned["resolution_hours"].ge(0)
        & cleaned["sla_target_hours"].notna()
    )
    assumption_breach = cleaned["resolution_hours"].gt(cleaned["sla_target_hours"]).astype("boolean")
    cleaned["sla_breached"] = source_sla.where(
        source_sla.notna(), assumption_breach.where(eligible_assumed_sla)
    )
    cleaned["sla_policy"] = pd.Series(pd.NA, index=cleaned.index, dtype="string")
    cleaned.loc[eligible_assumed_sla & source_sla.isna(), "sla_policy"] = "Assumed project target; not official"
    if sla_col:
        cleaned.loc[source_sla.notna(), "sla_policy"] = "Source-provided SLA outcome"

    # Keep all rows. Duplicate rows are explicitly marked instead of silently deleted.
    cleaned.to_csv(OUTPUT_FILE, index=False, date_format="%Y-%m-%dT%H:%M:%SZ")

    quality = [
        "# Data Quality Report",
        "",
        "This report is generated by `data_cleaning.py`. Problem rows are kept in the cleaned file and marked with flags.",
        "",
        f"- Source file: `{TICKET_FILE.name}`",
        f"- Source rows: {len(source):,}",
        f"- Columns in source: {len(original_columns)}",
        f"- Duplicate ticket ID rows after the first occurrence (flagged, not deleted): {int(cleaned['is_duplicate_ticket_id'].sum()):,}",
        f"- Rows with missing ticket ID (kept): {int(cleaned['is_missing_ticket_id'].sum()):,}",
        f"- Blank/missing created timestamps: {int(cleaned['is_missing_created_at'].sum()):,}",
        f"- Nonblank created timestamps that could not be parsed: {int(cleaned['is_invalid_created_at'].sum()):,}",
        f"- Tickets with no close/resolution timestamp: {int(cleaned['is_missing_close_time'].sum()):,}",
        f"- Nonblank close timestamps that could not be parsed: {int(cleaned['is_invalid_resolved_at'].sum()):,}",
        f"- Zero-hour resolution durations retained as valid: {int(cleaned['resolution_hours'].eq(0).sum()):,}",
        f"- Negative resolution durations (flagged; duration set missing): {int(cleaned['is_negative_resolution_time'].sum()):,}",
        f"- Tickets created on weekends: {int(cleaned['is_weekend_ticket'].sum()):,}",
        f"- Reopened tickets identified from history/source flags: {int(cleaned['is_reopened'].sum()):,}",
        f"- History file used: {'Yes' if history is not None else 'No'}",
        f"- SLA field present in source: {'Yes' if sla_col else 'No'}",
        f"- SLA-eligible tickets with a result (source result or assumed target): {int(cleaned['sla_breached'].notna().sum()):,}",
        f"- Tickets evaluated under assumed project SLA targets: {int(cleaned['sla_policy'].eq('Assumed project target; not official').sum()):,}",
        f"- SLA breaches under source/assumed rules: {int(cleaned['sla_breached'].fillna(False).sum()):,}",
        "",
        "## Cleaning decisions",
        "",
        "1. Ticket IDs are read as text so leading zeroes are not lost.",
        "2. Blank strings become missing values. Original source columns remain unchanged in the output.",
        "3. Timestamps are parsed as UTC. Unparseable text is flagged and retained in its `*_raw` field.",
        "4. Duplicate ticket IDs are flagged; no source row is deleted. Analyses use one row per known ID for ticket-level KPIs.",
        "5. Resolution time is calculated as resolved timestamp minus created timestamp. Zero is valid and retained; negative values are flagged and excluded from duration averages.",
        "6. Missing resolution time is retained and treated as unresolved only when the status is not resolved.",
        "7. Weekend means Saturday or Sunday in the source timestamp's UTC calendar.",
        "8. Priority, category, and status are standardized in separate columns; raw values stay available in source columns.",
        "9. Reopened tickets are found from a reopen event/status in history, a source reopen field, or a reopened current status.",
        "10. The source does not provide an official SLA target. For the college demonstration only, assumed targets are Critical/Urgent 4h, High 8h, Medium 24h, Low 72h; unknown priority is not eligible. These assumptions must be labeled and confirmed by faculty before being presented as company policy. Source-provided outcomes, if any, take precedence.",
        "",
        "## Missing values by source column",
        "",
        "| Source column | Blank or missing count |",
        "|---|---:|",
    ]
    for column in original_columns:
        missing_count = int(clean_text(source[column]).isna().sum())
        quality.append(f"| `{column}` | {missing_count:,} |")
    QUALITY_FILE.write_text("\n".join(quality) + "\n", encoding="utf-8")

    print(f"Cleaned {len(cleaned):,} rows -> {OUTPUT_FILE}")
    print(f"Quality report -> {QUALITY_FILE}")
    print(f"Ticket ID duplicate rows flagged: {int(cleaned['is_duplicate_ticket_id'].sum()):,}")
    print(f"Missing ticket IDs flagged: {int(cleaned['is_missing_ticket_id'].sum()):,}")
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except (FileNotFoundError, ValueError, pd.errors.ParserError) as error:
        print(f"ERROR: {error}", file=sys.stderr)
        raise SystemExit(1)


