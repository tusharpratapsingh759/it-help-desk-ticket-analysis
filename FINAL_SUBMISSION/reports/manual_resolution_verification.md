# Manual Resolution-Time Verification

This report selects the first 20 eligible real tickets from the downloaded Mendeley `issues.csv`. The independent result is calculated using Python's standard-library `datetime` subtraction from the original source timestamps, separately from the Pandas cleaner.

Formula: `(closed timestamp - created timestamp).total_seconds() / 3600`.

| Ticket ID | Status | Priority | Category / issue type | Created time (source UTC) | Closed time (source UTC) | Python result (hours) | Independent result (hours) | Match status |
|---|---|---|---|---|---|---:|---:|---|
| 11887.0 | done | Medium | Ticket | 2016-01-06 08:23:43+00:00 | 2016-01-06 08:56:55+00:00 | 0.55333333 | 0.55333333 | MATCH |
| 11890.0 | done | Medium | Ticket | 2016-01-11 10:06:19+00:00 | 2016-01-12 12:30:23+00:00 | 26.40111111 | 26.40111111 | MATCH |
| 11904.0 | done | Medium | Ticket | 2016-01-21 07:28:20+00:00 | 2016-01-26 08:21:47+00:00 | 120.89083333 | 120.89083333 | MATCH |
| 11907.0 | done | Medium | Vacation | 2016-01-26 07:44:54+00:00 | 2016-01-26 07:45:48+00:00 | 0.01500000 | 0.01500000 | MATCH |
| 11912.0 | done | Medium | Story | 2016-02-01 13:45:47+00:00 | 2016-02-07 06:21:42+00:00 | 136.59861111 | 136.59861111 | MATCH |
| 11917.0 | done | Medium | Story | 2016-02-02 08:14:46+00:00 | 2016-02-14 21:24:46+00:00 | 301.16666667 | 301.16666667 | MATCH |
| 11929.0 | done | Medium | Bug | 2016-02-11 08:59:12+00:00 | 2016-02-14 10:55:18+00:00 | 73.93500000 | 73.93500000 | MATCH |
| 11930.0 | done | Medium | Story | 2016-02-11 12:53:42+00:00 | 2016-03-06 10:05:31+00:00 | 573.19694444 | 573.19694444 | MATCH |
| 11934.0 | done | Medium | Ticket | 2016-02-16 08:41:58+00:00 | 2016-02-22 07:02:01+00:00 | 142.33416667 | 142.33416667 | MATCH |
| 11937.0 | done | Medium | Story | 2016-02-22 08:20:40+00:00 | 2016-08-29 13:14:38+00:00 | 4540.89944444 | 4540.89944444 | MATCH |
| 11938.0 | done | Medium | Story | 2016-02-23 08:49:49+00:00 | 2016-02-23 12:32:00+00:00 | 3.70305556 | 3.70305556 | MATCH |
| 11940.0 | done | Medium | Story | 2016-02-25 07:35:31+00:00 | 2016-02-25 08:25:59+00:00 | 0.84111111 | 0.84111111 | MATCH |
| 11944.0 | done | Medium | Story | 2016-03-01 07:54:33+00:00 | 2016-03-15 07:44:51+00:00 | 335.83833333 | 335.83833333 | MATCH |
| 11949.0 | done | Medium | Assistance | 2016-03-03 15:09:03+00:00 | 2016-03-06 10:08:17+00:00 | 66.98722222 | 66.98722222 | MATCH |
| 11951.0 | done | Medium | Story | 2016-03-06 10:39:09+00:00 | 2016-03-13 14:34:49+00:00 | 171.92777778 | 171.92777778 | MATCH |
| 11953.0 | done | Medium | Ticket | 2016-03-07 15:54:31+00:00 | 2016-03-08 12:19:34+00:00 | 20.41750000 | 20.41750000 | MATCH |
| 11957.0 | done | Medium | Story | 2016-03-09 09:32:35+00:00 | 2016-03-15 07:45:31+00:00 | 142.21555556 | 142.21555556 | MATCH |
| 11961.0 | done | Medium | Story | 2016-03-09 11:39:44+00:00 | 2016-03-27 08:37:47+00:00 | 428.96750000 | 428.96750000 | MATCH |
| 11962.0 | done | Medium | Story | 2016-03-09 11:39:56+00:00 | 2016-03-23 14:45:37+00:00 | 339.09472222 | 339.09472222 | MATCH |
| 11969.0 | done | Medium | Story | 2016-03-15 08:03:16+00:00 | 2016-03-27 07:04:20+00:00 | 287.01777778 | 287.01777778 | MATCH |

**Result: 20/20 matched; 0 mismatched.**
