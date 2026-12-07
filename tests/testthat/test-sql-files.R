# Large SQL results: over 32,000 rows the portal returns links to temporary
# result files (`gc_urls`) instead of rows. These tests mock the portal reply
# and the file download, so they run offline.

gc_reply <- function(urls) {
  body <- list(
    help = "https://opendata.nhsbsa.net/api/3/action/help_show?name=datastore_search_sql",
    success = TRUE,
    result = list(
      success = "true",
      records_truncated = "true",
      gc_urls = lapply(urls, function(u) list(url = u)),
      warning = paste(
        "Query exceeded the maximum inline result limit of 32000 rows;",
        "use gc_urls or reduce the result with filters"
      )
    )
  )
  function(req) {
    httr2::response(
      status_code = 200,
      headers = list("Content-Type" = "application/json"),
      body = charToRaw(jsonlite::toJSON(body, auto_unbox = TRUE))
    )
  }
}

# Write `df` as the gzipped CSV the portal would serve.
write_gz_csv <- function(df, dest) {
  con <- gzfile(dest, "w")
  on.exit(close(con))
  utils::write.csv(df, con, row.names = FALSE, na = "")
}

test_that("large results are read from the linked files", {
  url <- "https://storage.googleapis.com/dx-nhs-tmp/abc/`PCA_ICB_SNOMED_2025`-000000000000.csv.gz"
  httr2::local_mocked_responses(gc_reply(url))
  requested <- character()
  local_mocked_bindings(nhsbsa_download_file = function(url, dest, ...) {
    requested <<- c(requested, url)
    write_gz_csv(
      data.frame(
        SNOMED_CODE = c("42382311000001100", "320000009"),
        ITEMS = c(5283087, 12)
      ),
      dest
    )
    invisible(dest)
  })

  expect_message(
    out <- nhsbsa_datastore_search_sql(
      resource_id = "PCA_ICB_SNOMED_2025",
      sql = "SELECT SNOMED_CODE, SUM(ITEMS) AS ITEMS FROM `PCA_ICB_SNOMED_2025` GROUP BY SNOMED_CODE"
    ),
    class = "nhsbsa_sql_result_files"
  )

  expect_s3_class(out, "tbl_df")
  expect_identical(names(out), c("SNOMED_CODE", "ITEMS"))
  expect_identical(nrow(out), 2L)
  # Long codes survive unchanged because every column is read as text
  expect_identical(out$SNOMED_CODE, c("42382311000001100", "320000009"))
  expect_type(out$ITEMS, "character")
  # Backticks in the link are escaped before download
  expect_identical(
    requested,
    "https://storage.googleapis.com/dx-nhs-tmp/abc/%60PCA_ICB_SNOMED_2025%60-000000000000.csv.gz"
  )
})

test_that("a result split over several files is joined into one tibble", {
  urls <- sprintf(
    "https://storage.googleapis.com/dx-nhs-tmp/abc/`T`-%012d.csv.gz",
    0:1
  )
  httr2::local_mocked_responses(gc_reply(urls))
  local_mocked_bindings(nhsbsa_download_file = function(url, dest, ...) {
    part <- if (grepl("-000000000000.csv", url, fixed = TRUE)) 1:2 else 3
    write_gz_csv(
      data.frame(ID = as.character(part), NAME = c("a", "b", "c")[part]),
      dest
    )
    invisible(dest)
  })

  out <- suppressMessages(
    nhsbsa_datastore_search_sql(
      resource_id = "T",
      sql = "SELECT ID, NAME FROM `T`"
    )
  )
  expect_identical(out$ID, c("1", "2", "3"))
  expect_identical(out$NAME, c("a", "b", "c"))
})

test_that("empty cells in the files become NA", {
  httr2::local_mocked_responses(gc_reply(
    "https://storage.googleapis.com/x/`T`-000000000000.csv.gz"
  ))
  local_mocked_bindings(nhsbsa_download_file = function(url, dest, ...) {
    write_gz_csv(data.frame(ID = c("1", "2"), NAME = c("a", NA)), dest)
    invisible(dest)
  })

  out <- suppressMessages(
    nhsbsa_datastore_search_sql(
      resource_id = "T",
      sql = "SELECT ID, NAME FROM `T`"
    )
  )
  expect_identical(out$NAME, c("a", NA))
})

test_that("nhsbsa_escape_gc_url escapes backticks only", {
  expect_identical(
    nhsbsa_escape_gc_url(
      "https://storage.googleapis.com/a/`EPD_202401`-000000000000.csv.gz"
    ),
    "https://storage.googleapis.com/a/%60EPD_202401%60-000000000000.csv.gz"
  )
  expect_identical(
    nhsbsa_escape_gc_url("https://x.org/a.csv.gz"),
    "https://x.org/a.csv.gz"
  )
})
