## Update

This is a patch release. `nhsbsa_datastore_search_sql()` now returns results
with more than 32,000 rows: the portal saves such results to temporary files
rather than returning them directly, and these files are now downloaded and
read. Previously an empty result was returned.

## R CMD check results

0 errors | 0 warnings | 0 notes

## Test environments

* local macOS, R 4.5.3
* GitHub Actions (Windows, macOS, Ubuntu): R release, devel and oldrel-1
* win-builder: R-devel

## Reverse dependencies

There are no reverse dependencies on CRAN.

## Notes on examples and tests

* Examples and tests do not access the internet during R CMD check; tests
  against the live API run only when `NHSBSA_LIVE_TESTS` is set.