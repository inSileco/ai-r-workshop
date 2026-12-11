#' Fit a logistic growth model to the spread
#'
#' Fits a logistic curve to the number of watersheds reached by the end of
#' each year, by nonlinear least squares ([stats::nls()]) with the
#' self-starting model [stats::SSlogis()], which finds its own starting
#' values. The curve is
#'
#' `watersheds = asym / (1 + exp((xmid - year) / scal))`
#'
#' where `asym` is the number of watersheds at which the spread levels off,
#' `xmid` the year the spread was fastest, and `scal` the number of years over
#' which the curve rises; the growth rate is `1 / scal`.
#'
#' Each year's count is the previous year's plus the watersheds first reached
#' that year, so successive years are not independent. The standard errors do
#' not account for it: they are smaller than they should be.
#'
#' @param spread A data frame with one row per year, in order, and the
#'   columns `year` and `watersheds`, as returned by [summarise_spread()].
#'
#' @return A data frame with one row per parameter (`asym`, `xmid`, `scal`)
#'   and the columns `parameter`, `estimate`, and `std_error`.
#'
#' @examples
#' \dontrun{
#' fit_spread(spread)
#' }
fit_spread <- function(spread) {
  model <- stats::nls(
    watersheds ~ stats::SSlogis(year, asym, xmid, scal),
    data = spread
  )
  estimates <- summary(model)$coefficients

  dplyr::tibble(
    parameter = rownames(estimates),
    estimate = estimates[, "Estimate"],
    std_error = estimates[, "Std. Error"]
  )
}
