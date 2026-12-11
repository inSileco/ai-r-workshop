#' Summarise the spread of the species across watersheds
#'
#' Finds the first year the species was recorded in each HydroBASINS
#' watershed (`hybas_id`), then counts, for every year from the first record
#' to the last, the watersheds first reached that year and the watersheds
#' reached so far. Records with no watershed or no year are not used, and
#' their number is reported.
#'
#' @param occurrences A data frame of cleaned occurrence records, as returned
#'   by [clean_occurrences()], with the columns `hybas_id` and `year`.
#'
#' @return A data frame with one row per year and the columns `year`,
#'   `new_watersheds` (watersheds first reached that year), and `watersheds`
#'   (watersheds reached by the end of that year).
#'
#' @examples
#' \dontrun{
#' summarise_spread(cleaned)
#' }
summarise_spread <- function(occurrences) {
  n <- nrow(occurrences)
  occurrences <- dplyr::filter(occurrences, !is.na(hybas_id), !is.na(year))
  message(n - nrow(occurrences), " records with no watershed or no year not used")
  years <- seq(min(occurrences$year), max(occurrences$year))

  occurrences |>
    dplyr::summarise(year = min(year), .by = hybas_id) |>
    dplyr::count(year, name = "new_watersheds") |>
    tidyr::complete(year = years, fill = list(new_watersheds = 0)) |>
    dplyr::mutate(watersheds = cumsum(new_watersheds))
}
