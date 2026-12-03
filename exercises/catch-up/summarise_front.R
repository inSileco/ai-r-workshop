#' Summarise the distance of the invasion front each year
#'
#' Measures how far from its introduction point the species had been
#' recorded by the end of each year. The introduction point is the mean
#' position of the records of the first year. The distance of each record
#' from that point is the great-circle distance, by the haversine formula.
#' The front, each year, is the `probs` quantile of the distances of all the
#' records up to that year: a high quantile rather than the farthest record,
#' so that one odd record does not move the front on its own. Because it is
#' a quantile, the front can move back a little in a year with many new
#' records near the introduction point.
#'
#' Distances are straight lines, while the species moves along waterways and
#' with ships: they underestimate the distance travelled.
#'
#' @param occurrences A data frame of cleaned occurrence records, as returned
#'   by [clean_occurrences()], with the columns `year`, `latitude`, and
#'   `longitude`.
#' @param probs The quantile of the distances taken as the front, between 0
#'   and 1.
#' @param radius The radius of the Earth, in km.
#'
#' @return A data frame with one row per year, from the first record to the
#'   last, and the columns `year`, `front` (the distance of the front from
#'   the introduction point, km), and `change` (how far the front moved since
#'   the previous year, km; missing for the first year).
#'
#' @examples
#' \dontrun{
#' summarise_front(cleaned)
#' }
summarise_front <- function(occurrences, probs = 0.95, radius = 6371) {
  first <- occurrences[occurrences$year == min(occurrences$year), ]
  origin_lat <- mean(first$latitude)
  origin_lon <- mean(first$longitude)
  message(
    "Introduction point: ", round(origin_lat, 3), ", ", round(origin_lon, 3),
    ", the mean of the ", nrow(first), " records of ", min(occurrences$year)
  )

  to_rad <- pi / 180
  a <- sin((occurrences$latitude - origin_lat) * to_rad / 2)^2 +
    cos(origin_lat * to_rad) * cos(occurrences$latitude * to_rad) *
      sin((occurrences$longitude - origin_lon) * to_rad / 2)^2
  distance <- 2 * radius * asin(sqrt(a))

  years <- seq(min(occurrences$year), max(occurrences$year))
  front <- vapply(
    years,
    function(y) unname(stats::quantile(distance[occurrences$year <= y], probs)),
    numeric(1)
  )

  dplyr::tibble(
    year = years,
    front = front,
    change = front - dplyr::lag(front)
  )
}
