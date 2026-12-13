# Manual Resolution-Time Check

I checked the elapsed time manually for 20 source ticket rows using:

`(resolved timestamp - created timestamp) in seconds ÷ 3,600 = resolution hours`

All 20 sample rows have a resolution timestamp later than their creation timestamp. The timestamp calculation is shown below; hours are rounded to four decimal places.

| Ticket ID | Created (UTC) | Resolved (UTC) | Elapsed seconds | Resolution hours |
|---|---|---|---:|---:|
| 11887 | 2016-01-06 08:23:43 | 2016-01-06 08:56:55 | 1,992 | 0.5533 |
| 11890 | 2016-01-11 10:06:19 | 2016-01-12 12:30:23 | 95,044 | 26.4011 |
| 11904 | 2016-01-21 07:28:20 | 2016-01-26 08:21:47 | 435,207 | 120.8908 |
| 11907 | 2016-01-26 07:44:54 | 2016-01-26 07:45:48 | 54 | 0.0150 |
| 11912 | 2016-02-01 13:45:47 | 2016-02-07 06:21:42 | 491,755 | 136.5986 |
| 11917 | 2016-02-02 08:14:46 | 2016-02-14 21:24:46 | 1,084,200 | 301.1667 |
| 11929 | 2016-02-11 08:59:12 | 2016-02-14 10:55:18 | 266,166 | 73.9350 |
| 11930 | 2016-02-11 12:53:42 | 2016-03-06 10:05:31 | 2,063,509 | 573.1969 |
| 11934 | 2016-02-16 08:41:58 | 2016-02-22 07:02:01 | 512,403 | 142.3342 |
| 11937 | 2016-02-22 08:20:40 | 2016-08-29 13:14:38 | 16,347,238 | 4,540.8994 |
| 11938 | 2016-02-23 08:49:49 | 2016-02-23 12:32:00 | 13,331 | 3.7031 |
| 11940 | 2016-02-25 07:35:31 | 2016-02-25 08:25:59 | 3,028 | 0.8411 |
| 11944 | 2016-03-01 07:54:33 | 2016-03-15 07:44:51 | 1,209,018 | 335.8383 |
| 11949 | 2016-03-03 15:09:03 | 2016-03-06 10:08:17 | 241,154 | 66.9872 |
| 11951 | 2016-03-06 10:39:09 | 2016-03-13 14:34:49 | 618,940 | 171.9278 |
| 11953 | 2016-03-07 15:54:31 | 2016-03-08 12:19:34 | 73,503 | 20.4175 |
| 11957 | 2016-03-09 09:32:35 | 2016-03-15 07:45:31 | 511,976 | 142.2156 |
| 11961 | 2016-03-09 11:39:44 | 2016-03-27 08:37:47 | 1,544,283 | 428.9675 |
| 11962 | 2016-03-09 11:39:56 | 2016-03-23 14:45:37 | 1,220,741 | 339.0947 |
| 11969 | 2016-03-15 08:03:16 | 2016-03-27 07:04:20 | 1,033,264 | 287.0178 |

The source also has a separate `wf_total_time` field. It matches the timestamp difference for 19 of these 20 rows. Ticket 11938 has a workflow value of 27 seconds while the two timestamps are 13,331 seconds apart. Because these fields do not agree for every ticket, this project calculates elapsed resolution time from the timestamps and keeps the source workflow field unchanged for audit.

This is a manual check of the public source preview, not a run of the project Python scripts. The scripts still need to be run against the downloaded original CSV files.
