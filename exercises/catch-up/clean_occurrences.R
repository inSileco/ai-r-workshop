#' Clean the occurrence records
#'
#' Keeps the columns the analysis uses and applies the cleaning rules, in
#' this order:
#'
#' 1. `date` becomes a real date. Some records give only a year and a month,
#'    or only a year: their date is set to the first day of the month, or of
#'    the year. The year comes from the date, and the month too, but only for
#'    the records whose date gives one; the others have a missing month.
#' 2. Province codes are written in full: `ON` and `ONT` become `Ontario`, and
#'    `QC` becomes `Quebec`.
#' 3. Records whose status is in `exclude_status` are removed. Records with no
#'    status are kept, with a missing status.
#' 4. Records at the same coordinates on the same date are duplicates; only
#'    the first is kept.
#'
#' No record is removed for where it is: the question is about every record
#' of the database.
#'
#' The number of records each rule removes is reported.
#'
#' @param occurrences A data frame of NAS occurrence records, as written by
#'   [download_data()] and read with every column as text, with
#'   `decimalLatitude` and `decimalLongitude` converted to numbers.
#' @param exclude_status Statuses of the records to remove.
#'
#' @return A data frame with one row per record kept, and the columns `key`,
#'   `date`, `year`, `month`, `state`, `status`, `record_type`, `hybas_id`,
#'   `latitude`, and `longitude`.
#'
#' @examples
#' \dontrun{
#' clean_occurrences(occurrences)
#' }
clean_occurrences <- function(
  occurrences,
  exclude_status = c("failed", "extirpated", "eradicated")
) {
  cleaned <- occurrences |>
    dplyr::select(
      key,
      date,
      state,
      status,
      record_type = recordType,
      hybas_id,
      latitude = decimalLatitude,
      longitude = decimalLongitude
    ) |>
    dplyr::mutate(
      has_month = grepl("-", date),
      date = lubridate::ymd(date, truncated = 2),
      year = as.integer(lubridate::year(date)),
      month = dplyr::if_else(has_month, as.integer(lubridate::month(date)), NA),
      .after = date
    ) |>
    dplyr::select(-has_month) |>
    dplyr::mutate(
      state = dplyr::replace_values(
        state,
        c("ON", "ONT") ~ "Ontario",
        "QC" ~ "Quebec"
      )
    )
  message(nrow(cleaned), " records read")

  n <- nrow(cleaned)
  cleaned <- dplyr::filter(cleaned, !status %in% exclude_status)
  message(n - nrow(cleaned), " removed by their status")

  n <- nrow(cleaned)
  cleaned <- dplyr::distinct(cleaned, latitude, longitude, date, .keep_all = TRUE)
  message(n - nrow(cleaned), " removed as duplicates")

  message(nrow(cleaned), " records kept")
  cleaned
}
