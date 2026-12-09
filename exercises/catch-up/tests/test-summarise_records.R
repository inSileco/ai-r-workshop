# Four made-up records: two alike in 2000, one with no status in 2000, and
# one of another record type in 2001.
occurrences <- dplyr::tibble(
  year = c(2000L, 2000L, 2000L, 2001L),
  status = c("established", "established", NA, NA),
  record_type = c("Literature", "Literature", "Literature", "Specimen")
)

test_that("records are counted by year, status, and record type", {
  records <- summarise_records(occurrences)
  expect_equal(records$year, c(2000L, 2000L, 2001L))
  expect_equal(records$status, c("established", NA, NA))
  expect_equal(records$records, c(2L, 1L, 1L))
})
