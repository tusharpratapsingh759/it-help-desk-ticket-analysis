# Five-Minute Demo Video Narration

**Recorded video:** `FINAL_SUBMISSION/demo/IT_Helpdesk_Project_Walkthrough.mp4`  
**Actual duration:** 5 minutes 27 seconds  
**Voice:** Synthesized locally with Microsoft Zira (Windows text-to-speech), not the student’s recorded voice.  
**Format:** Narrated 10-slide presentation walkthrough; it does not show live Power BI clicks or SQL execution.

## Slide 1 - Opening

Hello. This is project twenty-seven, IT Help-Desk Ticket Analysis. I use a public, masked history of support tickets to study incoming demand, resolution, unresolved work, reopens, weekend arrivals, and a clearly labeled SLA scenario. I will explain the findings and show which parts still await validation.

## Slide 2 - Problem and objectives

The central question is where ticket work is concentrated and what the records say about completion. I compare volume over time and across priority, category, and status. I calculate elapsed resolution time and count unresolved, reopened, and weekend tickets. Python and Power BI use the same cleaned dataset so their main results can be compared.

## Slide 3 - Dataset and source

The source is Help Desk Tickets version 3 by Mohammad Abdellatif, published on Mendeley Data under the Creative Commons Attribution 4.0 license. It contains 66,691 masked ticket rows from April 2007 through March 2023; the first and last years are partial. Useful fields include issue identifiers, creation and resolution dates, priority, status, issue type, and change history.

## Slide 4 - Python cleaning and quality

Pandas parses creation and resolution times as UTC and standardizes ticket labels. The cleaner keeps records and reports quality flags instead of silently dropping rows. It does not invent close times. In this extract, 853 tickets have no close timestamp. There are no invalid timestamps, negative durations, duplicate IDs, or missing IDs. An independent check recalculated twenty timestamp pairs; all twenty matched.

## Slide 5 - Oracle status

Oracle contains a partial staging import: 52,500 of 66,691 rows. Read-only Oracle results matched Python on those same rows for counts, SLA, priority/category groups, reopened/weekend counts, and monthly trends. The 10 MiB quota blocked the remaining 14,191 rows, and the reporting fact table is still empty. This is a subset check, not a full Oracle reconciliation.

## Slide 6 - Ticket trends and priority

Ticket volume rose around 2015 and 2016. This chart groups by creation year. The 2007 and 2023 values cover partial years, so they are not full-year comparisons. Priority is Unknown for 33,965 tickets, about 50.9 percent of the dataset. That limits priority analysis. The report also provides date, category, priority, and status filters.

## Slide 7 - Resolution time

A resolved ticket needs status Resolved and a valid close time. This gives 65,838 resolved tickets and 853 unresolved. Mean elapsed resolution is 18,482.55 hours, versus a median of 837.81. The 90th percentile is 67,592.33 hours. This long tail pulls the mean upward, so the average alone does not describe a typical ticket.

## Slide 8 - Reopened and weekend tickets

The project identifies 2,123 reopened tickets, about 3.18 percent. Weekend creation accounts for 15,674 tickets, or 23.5 percent. These figures describe the records. They can help frame repeat-work and coverage questions, but they do not explain why tickets reopened or prove that weekend staffing caused any result.

## Slide 9 - Illustrative SLA results

The source has no official service-level agreement. For a classroom example only, targets are four hours for Critical or Urgent, eight for High, twenty-four for Medium, and seventy-two for Low priority. Of 31,873 eligible resolved tickets, 25,828 exceed those assumed targets. That is 81.03 percent; 18.97 percent are within target. These are not official company results.

## Slide 10 - Conclusion and remaining work

Python cleaning and analysis ran, and twenty resolution checks matched. The Power BI report has three pages and uses the cleaned CSV. Python and Power BI full-data baselines matched in the prior review; Python and Oracle match on the currently staged 52,500-row subset. Oracle still needs the remaining rows and a populated reporting table for full reconciliation. This file is a narrated presentation walkthrough, not a live recording of dashboard clicks. The main lesson is that clear definitions and data quality matter as much as the charts. Thank you.

## Recording note

The video presents the prepared project slides. It does not show live Power BI interactions or Oracle query execution. If the instructor asks for a live software demonstration, make a separate screen recording showing the actual report pages and clearly state that only the Oracle staging subset has been reconciled; full Oracle loading remains pending.