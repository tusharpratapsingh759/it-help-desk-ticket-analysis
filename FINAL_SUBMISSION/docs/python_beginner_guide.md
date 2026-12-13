# Python Beginner Guide

The project uses four small Python scripts. They run in order and write files into `data/processed/` and `reports/`. The only external package is Pandas, which helps Python read and analyze spreadsheet-like tables.

## 1. `data_cleaning.py`

- `find_column(frame, options)`: looks for a source column by checking several possible names. This helps the script work if a dataset uses `id` instead of `ticket_id`.
- `read_csv_safely(path)`: checks that a file exists and reads it as a table. Ticket IDs are treated as text so their format is not changed.
- `clean_text(series)`: trims extra spaces and changes empty text into a missing value.
- `parse_datetime(series)`: converts source date text into UTC date/time values; invalid date strings become a missing parsed value and are kept in the original raw column.
- `standardize_status(value)`: maps different status spellings to the project's consistent values, such as Resolved, Pending, Open, or Reopened.
- `normalize_category(value)`: cleans category labels and keeps an Unknown label when a value is absent.
- `normalize_priority(value)`: maps priority labels to consistent names and uses Unknown if the source has no recognized label.
- `identify_reopened(history)`: reads the change-history file and returns the ticket IDs that have a reopen event.
- `main()`: connects the steps above: reads the source files, creates cleaned columns and quality flags, computes time/weekend/SLA fields, saves `cleaned_tickets.csv`, and writes the quality report.

## 2. `exploratory_data_analysis.py`

- `unique_ticket_rows(tickets)`: selects only nonmissing IDs and the first occurrence of a ticket ID for ticket-level KPIs. The full cleaned file still retains flagged duplicate rows.
- `percentage(part, whole)`: calculates a percentage and returns N/A if the denominator is zero.
- `markdown_table(series, count_name)`: formats grouped counts as a Markdown table without another package.
- `main()`: reads the cleaned table, calculates counts/averages and writes `reports/analysis_summary.md`.

## 3. `verify_resolution_times.py`

- `parse_source_datetime(value)`: converts one original source timestamp into a Python `datetime` value.
- `main()`: selects up to 20 resolvable original records, independently subtracts their original timestamps, compares the result with Pandas hours, and writes a table with Match/Mismatch status.

## 4. `prepare_oracle_import.py`

- `main()`: selects and arranges the exact 19 columns expected by `STG_TICKETS`, then saves `oracle_staging_import.csv` for the Oracle import wizard.

## Run commands

From VS Code's terminal in the project root:

```powershell
python data_cleaning.py
python exploratory_data_analysis.py
python verify_resolution_times.py
python prepare_oracle_import.py
```

The cleaner never edits the original files in `data/raw/`. Review the reports after each run. For this actual dataset, the 20 independent time checks matched; there were 0 missing IDs, 0 duplicate IDs, 853 missing close times, 0 invalid dates, 0 zero-duration rows and 0 negative durations.
