# Viva Questions and Simple Answers

These beginner-friendly answers use the actual Python results and clearly label the incomplete Oracle/dashboard work and assumed SLA policy.

## Project and dataset

1. **What is your project about?**  
   It studies help-desk ticket volume, resolution time, priority, status, reopening, weekend creation, and SLA when a target is supplied.

2. **Why did you choose this project?**  
   Help desks receive many requests. Ticket analysis can show workload and data-quality problems.

3. **What is a ticket?**  
   A record of one support request or issue.

4. **What is the dataset source?**  
   Mendeley Data's *Help Desk Tickets*, version 3, by Mohammad Abdellatif.

5. **What does anonymized mean?**  
   Some identifying details were masked to protect the data provider.

6. **What is the dataset license?**  
   CC BY 4.0. Reuse requires attribution to the dataset creator and source.

7. **Did you analyze the real data?**  
   Yes. The real Mendeley ticket data was cleaned and analyzed: 66,691 rows were processed. The report records the actual results and limitations.

8. **Why is the project report marked incomplete?**  
   Because Oracle data loading and cross-tool reconciliation remain incomplete. A narrated slide walkthrough has been recorded, but it does not show live Power BI or SQL interactions.

## Python and data quality

9. **What is Pandas?**  
   A Python library for working with rows and columns of data.

10. **Why keep ticket IDs as text?**  
    IDs identify records. Reading them as numbers can remove leading zeroes or change their format.

11. **What is a missing value?**  
    A field with no value, such as a missing close time.

12. **How does the cleaner handle missing ticket IDs?**  
    It flags and keeps those rows. The KPI count excludes them.

13. **How does the cleaner handle duplicates?**  
    It flags later rows with a repeated ID and keeps them for review.

14. **What is an invalid timestamp?**  
    A nonblank date value that cannot be parsed as a date and time.

15. **How do you calculate resolution time?**  
    Subtract the creation timestamp from the resolution timestamp and convert the difference to hours.

16. **What happens to a negative resolution time?**  
    The row is flagged, and the invalid duration is excluded from the average.

17. **Is a zero resolution time invalid?**  
    No. Zero is valid if the timestamps are equal.

18. **How do you identify weekend tickets?**  
    Use the parsed UTC creation date. Saturday and Sunday count as weekend days.

19. **How do you identify reopened tickets?**  
    Look for a reopen event in the status history, a source reopen flag, or a reopened current status.

20. **What is a data-quality report?**  
    A record of missing, duplicate, invalid, or inconsistent data and the decisions made about it.

## SQL and database

21. **What is a primary key?**  
    A column or set of columns that uniquely identifies a database row.

22. **Why use a generated ticket key?**  
    Source ticket IDs may be missing or repeated. A generated key still identifies every row safely.

23. **What is a foreign key?**  
    A rule connecting a row to a valid row in another table.

24. **Why use lookup tables?**  
    They store labels such as priority once and link tickets to them with numeric keys.

25. **What is a staging table?**  
    A temporary landing table used to import the CSV before moving values into reporting tables.

26. **What does GROUP BY do?**  
    It groups rows by a field so SQL can calculate counts or averages for each group.

27. **What is a view?**  
    A saved SQL query that behaves like a table for reading and reporting.

28. **What is a CTE?**  
    A named temporary query result written with `WITH` to make a larger query easier to read.

29. **What is a window function?**  
    A calculation such as ranking that works across related rows without collapsing them into one row per group.

30. **Did you run the Oracle scripts?**  
    Oracle tables and constraints were created in FreeSQL, and views and queries ran on empty tables. The ticket CSV is not imported, so SQL metrics are still pending.

## Power BI and KPIs

31. **What is DAX?**  
    The formula language used in Power BI to calculate measures and columns.

32. **What is a slicer?**  
    An on-page filter that lets a report user choose values such as a date range or priority.

33. **What is drill-down?**  
    Moving from a summary level, such as year, to more detail, such as month.

34. **Why must the SLA percentage be labeled as assumed?**  
    The dataset does not supply official targets. The 81.03% result uses classroom assumptions and is not an official performance score.

35. **What is the average resolution time denominator?**  
    Tickets with eligible IDs and valid nonnegative resolution durations.

36. **How will you compare Python, SQL, and Power BI?**  
    Use the same ticket population and KPI definitions, then compare counts and averages after each tool produces results.

37. **Did you create a PBIX?**  
    Yes. The PBIX uses the cleaned CSV and has three pages with KPI cards, charts and synced slicers. I tested date, status, priority and category filters across pages, date drill-down, standard chart tooltips and report tabs. The reopened count card shows 2K though its measure is 2,123.

38. **What is one limitation?**  
    The Python results are real dataset calculations. Oracle data loading and reconciliation remain incomplete; the dashboard was tested but the reopened card uses compact rounding and no custom tooltip page exists.

39. **What would you do next?**  
    Import the staging CSV to Oracle, run scripts 03–06, finish remaining Power BI tooltip/format checks, and reconcile the three tools.

40. **What does the synthetic test prove?**  
    It proves that selected code paths handled the test cases as expected. It does not prove the real dataset is clean or show business outcomes.


41. **How many source rows were analyzed?**  
    66,691 ticket rows.

42. **How did you validate resolution time?**  
    I checked 20 original created/closed timestamp pairs using Python datetime subtraction. All 20 matched the Pandas calculation.

43. **What is your actual pending count?**  
    265 tickets have standardized status Pending. Unresolved is a broader group of 853 tickets.

44. **What is your main data-quality issue?**  
    853 tickets have no close timestamp, so they remain unresolved and are not assigned a resolution duration.

45. **Why is the average resolution time so high?**  
    It is elapsed wall-clock time over a long historical dataset; long-duration records influence the mean. It is not a typical business-hours estimate.


