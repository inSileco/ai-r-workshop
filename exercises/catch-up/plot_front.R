#' Plot the distance of the invasion front over time
#'
#' @param front A data frame with the columns `year` and `front`, as returned
#'   by [summarise_front()].
#'
#' @return A ggplot: the distance of the front each year, as points joined by
#'   a line.
#'
#' @examples
#' \dontrun{
#' plot_front(front)
#' }
plot_front <- function(front) {
  ggplot2::ggplot(front, ggplot2::aes(year, front)) +
    ggplot2::geom_line(linewidth = 0.8) +
    ggplot2::geom_point(size = 1.5) +
    ggplot2::labs(
      x = "Year",
      y = "Distance of the front from\nthe introduction point (km)"
    ) +
    ggplot2::theme_minimal(base_size = 12)
}
