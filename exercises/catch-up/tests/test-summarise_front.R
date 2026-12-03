# The first record, in 2000, is the introduction point. A record 1 degree
# of latitude to the north comes in 2002: on a sphere of radius 6371 km,
# 6371 * pi / 180 = 111.19 km away. No record in 2001.
occurrences <- dplyr::tibble(
  year = c(2000L, 2002L),
  latitude = c(42, 43),
  longitude = c(-82, -82)
)
front <- suppressMessages(summarise_front(occurrences, probs = 1))

test_that("the front is the distance from the first records", {
  expect_equal(front$front, c(0, 0, 111.19), tolerance = 0.001)
})

test_that("every year has a row, and the change is missing the first year", {
  expect_equal(front$year, 2000:2002)
  expect_equal(front$change, c(NA, 0, 111.19), tolerance = 0.001)
})
