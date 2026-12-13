# Business Insights

These observations describe masked historical records from one public dataset, not a live support organization.

1. **Resolved volume:** 65,838 of 66,691 tickets meet the project rule for resolved (98.72%). The remaining 853 are unresolved; 265 are Pending and 191 Open, with the rest in other statuses.
2. **Reopen signal:** 2,123 tickets (3.18%) have a reopen indicator. The source does not consistently explain why each ticket reopened.
3. **Weekend demand:** 15,674 tickets (23.50%) were created on Saturday or Sunday UTC. This alone does not establish that weekend staffing is insufficient.
4. **Issue type mix:** `Ticket` is the largest standardized source issue type at 45,275 records. The project maps source `issue_type` to category; `issue_proj` is a separate masked project code.
5. **Illustrative SLA:** Assumed priority thresholds give an 81.03% breach rate among 31,873 eligible tickets. This is not official performance and should be replaced with a documented policy before operational decisions.
6. **Long average duration:** 18,482.55 elapsed hours is a high mean and is strongly affected by long durations. The median is 837.81 hours and the 90th percentile is 67,592.33 hours; use these together and confirm source date semantics before operational conclusions.

Monthly counts span April 2007 through March 2023. Volume patterns do not by themselves show a cause. Full counts are in `reports/analysis_summary.md`.

