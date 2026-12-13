# Oracle Environment Check and Blockers

**Checked:** 13 December 2026

## What is available on this computer

- Windows 10 Home Single Language, 64-bit.
- About 15.6 GB RAM and 119.4 GB free on C:.
- The signed-in Windows account is not a member of the local Administrators group.
- WSL reports that the Windows Subsystem for Linux is not installed.
- Docker, Podman, Oracle SQL Developer, SQL*Plus, SQL*Loader, SQLcl, Java, and Oracle Windows services were not found in the checks performed.
- The open Oracle browser session is Oracle FreeSQL 26ai. Its USERS tablespace quota is 10,485,760 bytes, fully used. It contains 52,500 unique, continuous staging rows out of 66,691; `HELPDESK_TICKET` remains empty.

## Why a local Oracle install cannot proceed here

Oracle's official Windows requirements list Windows 10 Pro, Pro for Workstations, Enterprise, or Education; Windows Home is explicitly unsupported. Oracle also requires the installing Windows account to be a direct member of the Administrators group. See the [Oracle AI Database 26ai Free Windows requirements](https://docs.oracle.com/en/database/oracle/oracle-database/26/xeinw/requirements.html) and [Oracle Database XE 21c Windows installation checks](https://docs.oracle.com/en/database/oracle/oracle-database/21/xeinw/installing-oracle-database-xe.html).

The computer has sufficient RAM and free disk space, but the Windows edition and current account permissions do not meet Oracle's supported installation conditions. I did not install software or attempt to bypass these controls. Installing Docker/WSL would also require administrator-level Windows feature changes and would not remove Oracle FreeSQL's remote quota.

## What is needed to finish

Use an Oracle database on a supported Windows/Linux host with enough storage, such as a college lab computer or a properly provisioned Oracle account. On that database, import `data/processed/oracle_staging_import.csv` (66,691 rows) into `STG_TICKETS`, then run SQL scripts 03–06 and compare their results to Python/Power BI. The current project scripts and source CSV are preserved. Do not claim SQL reconciliation until the complete import is verified.
