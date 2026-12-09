# Five made-up records: a full date, a date with no day, a date with only a
# year, an excluded status, and a duplicate of the first record (same place,
# same date). Then the same records without their date column, which must
# stop the function.
occurrences <- dplyr::tibble(
  key = c("1", "2", "3", "4", "5"),
  date = c("2004-7-15", "2005-7", "2006", "2007-1-1", "2004-7-15"),
  state = "Michigan",
  status = c("established", NA, "established", "failed", "established"),
  recordType = "Literature",
  hybas_id = "7070000000",
  decimalLatitude = c(42, 43, 44, 45, 42),
  decimalLongitude = -86
)
cleaned <- suppressMessages(clean_occurrences(occurrences))

test_that("the date gives the year, and the month when it has one", {
  expect_equal(cleaned$year, c(2004L, 2005L, 2006L))
  expect_equal(cleaned$month, c(7L, 7L, NA))
})

test_that("excluded statuses are removed and missing statuses are kept", {
  expect_equal(cleaned$status, c("established", NA, "established"))
})

test_that("records at the same place on the same date are kept once", {
  expect_equal(cleaned$key, c("1", "2", "3"))
})

test_that("records without a date column stop the function", {
  no_date <- dplyr::select(occurrences, -date)
  expect_error(suppressMessages(clean_occurrences(no_date)), "date")
})
