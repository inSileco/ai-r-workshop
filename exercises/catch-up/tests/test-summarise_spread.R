# Watershed A is first reached in 2000, B in 2002, and C in 2005. A is
# recorded again in 2002 and 2003, which must not count as new watersheds.
occurrences <- dplyr::tibble(
  hybas_id = c("A", "A", "A", "B", "C"),
  year = c(2000L, 2002L, 2003L, 2002L, 2005L)
)

test_that("each watershed counts once, in the year it was first reached", {
  spread <- suppressMessages(summarise_spread(occurrences))
  expect_equal(spread$year, 2000:2005)
  expect_equal(spread$new_watersheds, c(1, 0, 1, 0, 0, 1))
  expect_equal(spread$watersheds, c(1, 1, 2, 2, 2, 3))
})

test_that("records with no watershed are not used", {
  with_missing <- dplyr::bind_rows(
    occurrences,
    dplyr::tibble(hybas_id = NA, year = 1990L)
  )
  expect_equal(
    suppressMessages(summarise_spread(with_missing)),
    suppressMessages(summarise_spread(occurrences))
  )
})
