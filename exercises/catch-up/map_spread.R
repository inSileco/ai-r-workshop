#' Map the spread over time
#'
#' Maps the occurrence records in one panel per year of `by_years`, over the
#' land and lakes of the region. Each panel shows every record up to the end
#' of that year: the records added since the previous panel in colour, the
#' earlier ones in grey, so the panels read as snapshots of the spread. The
#' land and lakes come from the `maps` package.
#'
#' @param occurrences A data frame of cleaned occurrence records, as returned
#'   by [clean_occurrences()], with the columns `year`, `latitude`, and
#'   `longitude`.
#' @param by_years The last year of each panel, in increasing order.
#'
#' @return A ggplot object.
#'
#' @examples
#' \dontrun{
#' map_spread(cleaned)
#' }
map_spread <- function(occurrences, by_years = c(1995, 2005, 2015, 2026)) {
  panels <- dplyr::tibble(
    by_year = by_years,
    from_year = dplyr::lag(by_years, default = -Inf) + 1,
    panel = paste("By", by_years)
  )
  snapshots <- occurrences |>
    dplyr::cross_join(panels) |>
    dplyr::filter(year <= by_year) |>
    dplyr::mutate(
      added = dplyr::if_else(year >= from_year, "Added in the period", "Earlier")
    ) |>
    dplyr::arrange(added)

  land <- ggplot2::map_data("world", region = c("Canada", "USA"))
  states <- ggplot2::map_data("state")
  lakes <- ggplot2::map_data("lakes")

  ggplot2::ggplot(mapping = ggplot2::aes(long, lat, group = group)) +
    ggplot2::geom_polygon(data = land, fill = "grey92", colour = "grey70", linewidth = 0.2) +
    ggplot2::geom_polygon(data = states, fill = NA, colour = "grey75", linewidth = 0.15) +
    ggplot2::geom_polygon(data = lakes, fill = "#cfe3f0", colour = "#9dbfd6", linewidth = 0.2) +
    ggplot2::geom_point(
      data = snapshots,
      ggplot2::aes(longitude, latitude, colour = added),
      inherit.aes = FALSE,
      size = 0.6
    ) +
    ggplot2::facet_wrap(ggplot2::vars(panel)) +
    ggplot2::scale_colour_manual(
      values = c("Added in the period" = "#d1495b", "Earlier" = "grey35"),
      guide = ggplot2::guide_legend(override.aes = list(size = 3))
    ) +
    ggplot2::coord_quickmap(
      xlim = range(occurrences$longitude) + c(-1, 1),
      ylim = range(occurrences$latitude) + c(-1, 1)
    ) +
    ggplot2::labs(x = NULL, y = NULL, colour = NULL) +
    ggplot2::theme_minimal(base_size = 12) +
    ggplot2::theme(
      legend.position = "bottom",
      panel.background = ggplot2::element_rect(fill = "white", colour = NA)
    )
}
