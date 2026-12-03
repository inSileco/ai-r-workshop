# Made-up spread that follows a logistic curve levelling off at 100
# watersheds, fastest in 2005, rising over 4 years. Counts are whole numbers,
# so the points are close to the curve but not on it.
spread <- dplyr::tibble(
  year = 1990:2020,
  watersheds = round(100 / (1 + exp((2005 - year) / 4)))
)

test_that("the model recovers the parameters of a logistic spread", {
  parameters <- fit_spread(spread)
  estimate <- stats::setNames(parameters$estimate, parameters$parameter)
  expect_equal(estimate[["asym"]], 100, tolerance = 0.02)
  expect_equal(estimate[["xmid"]], 2005, tolerance = 0.001)
  expect_equal(estimate[["scal"]], 4, tolerance = 0.05)
})
