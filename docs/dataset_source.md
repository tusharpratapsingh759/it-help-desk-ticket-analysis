# Dataset Source and Attribution

**Dataset:** *Help Desk Tickets*, version 3  
**Author:** Mohammad Abdellatif  
**Repository:** Mendeley Data  
**DOI:** [10.17632/btm76zndnt.3](https://doi.org/10.17632/btm76zndnt.3)  
**License:** [Creative Commons Attribution 4.0 International](https://creativecommons.org/licenses/by/4.0/legalcode)

The publisher describes the records as masked help-desk data from an international software company. Ticket dates cover January 2007 to March 2023. This project downloaded the original `issues.csv` and `issues_change_history.csv`; the files and source archive are in `data/raw/` and were not edited.

**Attribution:** Abdellatif, Mohammad (2026), “Help Desk Tickets,” Mendeley Data, V3, DOI 10.17632/btm76zndnt.3. Licensed under CC BY 4.0.

## If you need to download the original again

1. Open the [dataset page](https://data.mendeley.com/datasets/btm76zndnt/3).
2. Choose **Download All** and save the ZIP.
3. Extract the archive and place `issues.csv` and `issues_change_history.csv` under this project's `data/raw/` folder.
4. Keep the source files unchanged. Run `python data_cleaning.py`.

The automatic archive request returned HTTP 403 during initial setup, so the dataset page is the reliable manual route. The source contains no official SLA policy or SLA outcome. Project SLA numbers are marked assumptions. Category is mapped from `issue_type`; `issue_proj` is kept as a separate masked project code.
