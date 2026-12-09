#' Summarise the records by year, status, and record type
#'
#' Counts the records of each year, status, and record type, to show how the
#' records themselves changed over time: how many there are, what was
#' reported about the population, and where the records come from. Records
#' with no status are counted in a group of their own, with a missing
#' status.
#'
#' @param occurrences A data frame of cleaned occurrence records, as returned
#'   by [clean_occurrences()], with the columns `year`, `status`, and
#'   `record_type`.
#'
#' @return A data frame with one row per combination of year, status, and
#'   record type found in the records, and the columns `year`, `status`,
#'   `record_type`, and `records`, the number of records.
#'
#' @examples
#' \dontrun{
#' summarise_records(cleaned)
#' }
summarise_records <- function(occurrences) {
  dplyr::count(occurrences, year, status, record_type, name = "records")
}
