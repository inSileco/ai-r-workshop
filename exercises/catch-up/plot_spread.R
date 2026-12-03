#' Plot the spread and the fitted logistic curve
#'
#' Plots the number of watersheds reached by the end of each year as points,
#' and the logistic curve fitted by [fit_spread()] as a line.
#'
#' @param spread A data frame with the columns `year` and `watersheds`, as
#'   returned by [summarise_spread()].
#' @param parameters A data frame with the columns `parameter` and
#'   `estimate`, as returned by [fit_spread()].
#'
#' @return A ggplot object.
#'
#' @examples
#' \dontrun{
#' plot_spread(spread, parameters)
#' }
plot_spread <- function(spread, parameters) {
  estimate <- stats::setNames(parameters$estimate, parameters$parameter)
  curve <- dplyr::tibble(
    year = seq(min(spread$year), max(spread$year), length.out = 200),
    watersheds = estimate[["asym"]] /
      (1 + exp((estimate[["xmid"]] - year) / estimate[["scal"]]))
  )

  ggplot2::ggplot(spread, ggplot2::aes(year, watersheds)) +
    ggplot2::geom_line(data = curve, colour = "grey40", linewidth = 0.8) +
    ggplot2::geom_point(size = 2) +
    ggplot2::labs(
      x = "Year",
      y = "Watersheds reached"
    ) +
    ggplot2::theme_minimal(base_size = 12)
}
