# Installation and Run Guide

No software was installed during this task. Python execution used an existing bundled runtime and Pandas. If your computer lacks Python, VS Code or Oracle SQL Developer, install only from official vendor sources after choosing to do so; this guide does not silently install anything.

## Run Python in VS Code

1. Open the project folder in VS Code.
2. Select **Terminal > New Terminal** and confirm it is in the folder containing `data_cleaning.py`.
3. Check `python --version` and `python -m pip --version`.
4. Install the listed dependency if needed: `python -m pip install -r requirements.txt`.
5. Run these commands in order:

```powershell
python data_cleaning.py
python exploratory_data_analysis.py
python verify_resolution_times.py
python prepare_oracle_import.py
```

6. Review `reports/data_quality_report.md`, `reports/analysis_summary.md`, and `reports/manual_resolution_verification.md`.

## Oracle

Tables and constraints already exist in the FreeSQL account used for this project. Do not recreate them there. For CSV import, use Oracle SQL Developer with an authorized connection. Right-click `STG_TICKETS`, choose **Import Data**, select `data/processed/oracle_staging_import.csv`, verify columns and preview, then finish. Run scripts 03 through 06. If you use a separate empty database, run scripts 01 and 02 once first. Full details: `sql/README.md`.

## Power BI

Open `power_bi/IT_Helpdesk_Ticket_Analysis.pbix` in Power BI Desktop. It uses the cleaned CSV. The build guide lists verified content and the remaining slicer/interaction steps.
