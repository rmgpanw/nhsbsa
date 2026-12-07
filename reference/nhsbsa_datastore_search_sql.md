# Query a resource with SQL

Wraps the CKAN `datastore_search_sql` action, which runs a read-only SQL
query against the datastore. The `sql` string is sent to the API
verbatim; paging is the caller's responsibility (via `LIMIT`/`OFFSET` in
the query).

## Usage

``` r
nhsbsa_datastore_search_sql(resource_id, sql, .return_raw = FALSE)
```

## Arguments

- resource_id:

  Character scalar. The resource the query targets. The NHSBSA datastore
  requires this alongside `sql`, and identifies a resource by its *name*
  (the `name` column of
  [`nhsbsa_list_resources()`](https://rmgpanw.github.io/nhsbsa/reference/nhsbsa_list_resources.md)),
  e.g. `"EPD_201401"`. Reference the same name in the query's `FROM`
  clause.

- sql:

  Character scalar. A single read-only SQL `SELECT` statement, e.g.
  `` 'SELECT * FROM `EPD_201401` LIMIT 10' ``.

- .return_raw:

  Logical. If `TRUE`, return the full parsed CKAN response envelope
  instead of the processed result. Defaults to `FALSE`.

## Value

A tibble with one row per record returned by the query. With
`.return_raw = TRUE`, the parsed response envelope as a list.

Results with more than 32,000 rows are not returned in the API response:
the portal saves them to temporary files and returns links instead. In
that case the files are downloaded and read, and every column is
returned as text, because the files carry no column types and long
identifiers (such as SNOMED CT codes) would change if read as numbers.

## See also

[`nhsbsa_datastore_search()`](https://rmgpanw.github.io/nhsbsa/reference/nhsbsa_datastore_search.md)
for a parameterised search.

## Examples

``` r
# Select specific columns
nhsbsa_datastore_search_sql(
  resource_id = "EPD_202401",
  sql = "SELECT YEAR_MONTH, PCO_CODE, ITEMS FROM `EPD_202401` LIMIT 10"
)
#> # A tibble: 10 × 3
#>    YEAR_MONTH PCO_CODE ITEMS
#>         <int> <chr>    <int>
#>  1     202401 -            2
#>  2     202401 -           45
#>  3     202401 -            6
#>  4     202401 -           45
#>  5     202401 -           10
#>  6     202401 -            1
#>  7     202401 -            2
#>  8     202401 -            1
#>  9     202401 -            1
#> 10     202401 -            1

# Filter by value with a WHERE clause (the reliable way to filter)
nhsbsa_datastore_search_sql(
  resource_id = "EPD_202401",
  sql = "SELECT PCO_CODE, BNF_CHEMICAL_SUBSTANCE, ITEMS
         FROM `EPD_202401`
         WHERE PCO_CODE = 'W2U3Z'
         LIMIT 10"
)
#> # A tibble: 10 × 3
#>    PCO_CODE BNF_CHEMICAL_SUBSTANCE ITEMS
#>    <chr>    <chr>                  <int>
#>  1 W2U3Z    0104020L0                  1
#>  2 W2U3Z    0205051M0                  2
#>  3 W2U3Z    1001030C0                  8
#>  4 W2U3Z    0704020AE                  1
#>  5 W2U3Z    0208020Y0                  2
#>  6 W2U3Z    1305020C0                  1
#>  7 W2U3Z    0401010Z0                  3
#>  8 W2U3Z    0208020V0                  1
#>  9 W2U3Z    0205051R0                 53
#> 10 W2U3Z    0401020K0                  1

# Aggregate server-side: total items prescribed per organisation
nhsbsa_datastore_search_sql(
  resource_id = "EPD_202401",
  sql = "SELECT PCO_CODE, SUM(ITEMS) AS items
         FROM `EPD_202401`
         GROUP BY PCO_CODE
         ORDER BY items DESC
         LIMIT 10"
)
#> # A tibble: 10 × 2
#>    PCO_CODE   items
#>    <chr>      <int>
#>  1 91Q00    3151968
#>  2 W2U3Z    3129964
#>  3 A3A8R    3124609
#>  4 D9Y0V    2697474
#>  5 15N00    2413359
#>  6 26A00    2276127
#>  7 D2P2L    2273324
#>  8 72Q00    2256407
#>  9 15E00    2248968
#> 10 36L00    2116336
```
