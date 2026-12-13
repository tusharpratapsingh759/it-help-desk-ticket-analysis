"""Create a CSV whose columns match the Oracle STG_TICKETS table.

This creates an import-ready copy from the cleaned project dataset without
changing either the raw source or the cleaned analysis file.
"""

from pathlib import Path
import pandas as pd

ROOT = Path(__file__).resolve().parent
INPUT = ROOT / "data" / "processed" / "cleaned_tickets.csv"
OUTPUT = ROOT / "data" / "processed" / "oracle_staging_import.csv"


def main() -> None:
    tickets = pd.read_csv(INPUT, dtype={"ticket_id": "string"})
    columns = {
        "source_row_number": "source_row_number",
        "ticket_id": "ticket_id",
        "created_at": "created_at",
        "resolved_at": "resolved_at",
        "priority": "priority",
        "category": "category",
        "status": "status",
        "resolution_hours": "resolution_hours",
        "is_reopened": "is_reopened",
        "is_weekend_ticket": "is_weekend_ticket",
        "sla_breached": "sla_breached",
        "is_missing_ticket_id": "is_missing_ticket_id",
        "is_duplicate_ticket_id": "is_duplicate_ticket_id",
        "is_invalid_created_at": "is_invalid_created_at",
        "is_invalid_resolved_at": "is_invalid_resolved_at",
        "is_negative_resolution_time": "is_negative_resolution_time",
        "sla_target_hours": "sla_target_hours",
        "sla_policy": "sla_policy",
        "support_agent": "support_agent",
    }
    missing = sorted(set(columns.values()) - set(tickets.columns))
    if missing:
        raise ValueError(f"Cleaned data is missing required fields: {missing}")

    export = tickets[[*columns.values()]].copy()
    # FreeSQL's CSV importer expects simple text values for flags and timestamps.
    for flag in [c for c in export.columns if c.startswith("is_") or c == "sla_breached"]:
        export[flag] = export[flag].map(lambda value: "" if pd.isna(value) else str(value))
    for date_column in ("created_at", "resolved_at"):
        export[date_column] = export[date_column].map(
            lambda value: "" if pd.isna(value) else str(value).replace("+00:00", "Z")
        )
    OUTPUT.parent.mkdir(parents=True, exist_ok=True)
    export.to_csv(OUTPUT, index=False, na_rep="")
    print(f"Created {OUTPUT}")
    print(f"Rows: {len(export):,}; columns: {len(export.columns)}")
    print("Column order: " + ", ".join(export.columns))


if __name__ == "__main__":
    main()
