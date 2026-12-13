# Analysis Summary

## What these results mean

This report summarizes the rows in the cleaned input file. Confirm its provenance before treating any metric as a real project result. The KPI counts use one row per nonblank ticket ID; later rows with the same ID and rows with missing IDs remain in `cleaned_tickets.csv` and are documented in the quality report, but are not counted as separate tickets.

## Key results

- **Total tickets:** 66,691
- **Resolved tickets:** 65,838 (98.72%)
- **Pending tickets:** 265
- **Open tickets:** 191
- **Unresolved tickets:** 853 (1.28%)
- **Average resolution time:** 18482.55 hours
- **Median resolution time:** 837.81 hours
- **90th percentile resolution time:** 67592.33 hours
- **Reopened tickets:** 2,123 (3.18%)
- **Weekend-created tickets:** 15,674 (23.50%)
- **SLA breach percentage:** 81.03%

> SLA assumption: the source does not define an official SLA. This project uses the clearly labeled demonstration targets in the data-quality report (Critical/Urgent 4h, High 8h, Medium 24h, Low 72h); unknown priorities are excluded. These assumptions are not company policy and require faculty confirmation.

## Tickets by priority

| Group | Tickets |
|---|---:|
| Critical | 2,740 |
| High | 4,554 |
| Low | 644 |
| Medium | 24,788 |
| Unknown | 33,965 |

## Tickets by category

The category chart uses source `issue_type` (standardized in the cleaned `category` field). `issue_proj` is a masked project code and is preserved separately; it is not treated as ticket category.

| Group | Tickets |
|---|---:|
| Assistance | 109 |
| Bug | 53 |
| Deployment | 350 |
| Epic | 403 |
| Hd Service | 1,686 |
| Project | 842 |
| Retrospective | 241 |
| Service | 5,300 |
| Sprint Summary | 208 |
| Story | 4,538 |
| Sub-Task | 544 |
| Subtask | 4,746 |
| Task | 1,540 |
| Ticket | 45,275 |
| Vacation | 856 |

## Monthly ticket trend

| Group | Tickets created |
|---|---:|
| 2007-04 | 39 |
| 2007-05 | 54 |
| 2007-06 | 33 |
| 2007-07 | 70 |
| 2007-08 | 55 |
| 2007-09 | 42 |
| 2007-10 | 45 |
| 2007-11 | 61 |
| 2007-12 | 58 |
| 2008-01 | 52 |
| 2008-02 | 58 |
| 2008-03 | 129 |
| 2008-04 | 140 |
| 2008-05 | 77 |
| 2008-06 | 103 |
| 2008-07 | 126 |
| 2008-08 | 86 |
| 2008-09 | 68 |
| 2008-10 | 97 |
| 2008-11 | 98 |
| 2008-12 | 69 |
| 2009-01 | 99 |
| 2009-02 | 108 |
| 2009-03 | 132 |
| 2009-04 | 112 |
| 2009-05 | 141 |
| 2009-06 | 254 |
| 2009-07 | 174 |
| 2009-08 | 243 |
| 2009-09 | 192 |
| 2009-10 | 174 |
| 2009-11 | 213 |
| 2009-12 | 315 |
| 2010-01 | 253 |
| 2010-02 | 251 |
| 2010-03 | 289 |
| 2010-04 | 225 |
| 2010-05 | 276 |
| 2010-06 | 291 |
| 2010-07 | 252 |
| 2010-08 | 237 |
| 2010-09 | 211 |
| 2010-10 | 372 |
| 2010-11 | 238 |
| 2010-12 | 238 |
| 2011-01 | 308 |
| 2011-02 | 159 |
| 2011-03 | 229 |
| 2011-04 | 423 |
| 2011-05 | 353 |
| 2011-06 | 232 |
| 2011-07 | 233 |
| 2011-08 | 164 |
| 2011-09 | 208 |
| 2011-10 | 231 |
| 2011-11 | 199 |
| 2011-12 | 227 |
| 2012-01 | 217 |
| 2012-02 | 265 |
| 2012-03 | 312 |
| 2012-04 | 290 |
| 2012-05 | 348 |
| 2012-06 | 226 |
| 2012-07 | 308 |
| 2012-08 | 182 |
| 2012-09 | 260 |
| 2012-10 | 239 |
| 2012-11 | 219 |
| 2012-12 | 205 |
| 2013-01 | 174 |
| 2013-02 | 207 |
| 2013-03 | 196 |
| 2013-04 | 225 |
| 2013-05 | 200 |
| 2013-06 | 194 |
| 2013-07 | 175 |
| 2013-08 | 155 |
| 2013-09 | 269 |
| 2013-10 | 179 |
| 2013-11 | 188 |
| 2013-12 | 280 |
| 2014-01 | 219 |
| 2014-02 | 228 |
| 2014-03 | 296 |
| 2014-04 | 258 |
| 2014-05 | 243 |
| 2014-06 | 235 |
| 2014-07 | 170 |
| 2014-08 | 250 |
| 2014-09 | 253 |
| 2014-10 | 218 |
| 2014-11 | 246 |
| 2014-12 | 229 |
| 2015-01 | 187 |
| 2015-02 | 235 |
| 2015-03 | 234 |
| 2015-04 | 245 |
| 2015-05 | 282 |
| 2015-06 | 358 |
| 2015-07 | 367 |
| 2015-08 | 770 |
| 2015-09 | 664 |
| 2015-10 | 686 |
| 2015-11 | 775 |
| 2015-12 | 740 |
| 2016-01 | 866 |
| 2016-02 | 723 |
| 2016-03 | 813 |
| 2016-04 | 571 |
| 2016-05 | 510 |
| 2016-06 | 407 |
| 2016-07 | 351 |
| 2016-08 | 389 |
| 2016-09 | 358 |
| 2016-10 | 992 |
| 2016-11 | 547 |
| 2016-12 | 526 |
| 2017-01 | 527 |
| 2017-02 | 468 |
| 2017-03 | 519 |
| 2017-04 | 509 |
| 2017-05 | 506 |
| 2017-06 | 324 |
| 2017-07 | 445 |
| 2017-08 | 384 |
| 2017-09 | 309 |
| 2017-10 | 467 |
| 2017-11 | 550 |
| 2017-12 | 516 |
| 2018-01 | 560 |
| 2018-02 | 502 |
| 2018-03 | 559 |
| 2018-04 | 500 |
| 2018-05 | 433 |
| 2018-06 | 366 |
| 2018-07 | 512 |
| 2018-08 | 374 |
| 2018-09 | 377 |
| 2018-10 | 510 |
| 2018-11 | 537 |
| 2018-12 | 482 |
| 2019-01 | 584 |
| 2019-02 | 507 |
| 2019-03 | 497 |
| 2019-04 | 417 |
| 2019-05 | 358 |
| 2019-06 | 340 |
| 2019-07 | 468 |
| 2019-08 | 309 |
| 2019-09 | 455 |
| 2019-10 | 405 |
| 2019-11 | 391 |
| 2019-12 | 353 |
| 2020-01 | 360 |
| 2020-02 | 318 |
| 2020-03 | 457 |
| 2020-04 | 403 |
| 2020-05 | 322 |
| 2020-06 | 471 |
| 2020-07 | 500 |
| 2020-08 | 432 |
| 2020-09 | 586 |
| 2020-10 | 545 |
| 2020-11 | 522 |
| 2020-12 | 554 |
| 2021-01 | 561 |
| 2021-02 | 583 |
| 2021-03 | 506 |
| 2021-04 | 385 |
| 2021-05 | 419 |
| 2021-06 | 499 |
| 2021-07 | 370 |
| 2021-08 | 483 |
| 2021-09 | 524 |
| 2021-10 | 411 |
| 2021-11 | 464 |
| 2021-12 | 629 |
| 2022-01 | 545 |
| 2022-02 | 540 |
| 2022-03 | 510 |
| 2022-04 | 470 |
| 2022-05 | 434 |
| 2022-06 | 556 |
| 2022-07 | 461 |
| 2022-08 | 579 |
| 2022-09 | 573 |
| 2022-10 | 612 |
| 2022-11 | 633 |
| 2022-12 | 629 |
| 2023-01 | 749 |
| 2023-02 | 663 |
| 2023-03 | 343 |

## Unresolved tickets

- Unresolved tickets with no close timestamp: 853
- Unresolved tickets with no valid resolution duration: 853

| Group | Tickets |
|---|---:|
| Approved | 2 |
| Cancelled | 1 |
| In Review | 2 |
| Open | 191 |
| Pending | 265 |
| Reopened | 1 |
| To Do | 3 |
| Under Review | 5 |
| Validation | 86 |

## Interpretation notes

- Resolution hours are elapsed wall-clock time between creation and resolution timestamps, not business-hours time.
- Monthly trends use the creation timestamp in UTC.
- A resolved ticket may still have a reopened event in its history; reopened is reported as a separate indicator.
- Use `data_quality_report.md` to understand missing IDs, duplicates, invalid dates, and other data-quality issues.
