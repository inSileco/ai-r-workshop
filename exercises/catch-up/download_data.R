#' Download the occurrence records
#'
#' Downloads the frozen file of round goby (*Neogobius melanostomus*) records
#' of the USGS Nonindigenous Aquatic Species (NAS) database, prepared for the
#' workshop, and saves it unchanged. The file holds every record the NAS API
#' returned on 2026-12-03, with each record's HydroBASINS level 7 watershed
#' added in the column `hybas_id`, and without the columns `year`, `month`,
#' and `day`.
#'
#' @param url Address of the frozen file.
#' @param path Path of the CSV file to write. Its folder is created when
#'   missing.
#'
#' @return The path of the file written, invisibly.
#'
#' @examples
#' \dontrun{
#' download_data(
#'   url = "https://insileco-workshop.s3.ca-central-1.amazonaws.com/ai-r-workshop/round_goby_occurrences.csv",
#'   path = "data-raw/occurrences.csv"
#' )
#' }
download_data <- function(url, path = "data-raw/occurrences.csv") {
  dir.create(dirname(path), showWarnings = FALSE, recursive = TRUE)
  utils::download.file(url, path, mode = "wb", quiet = TRUE)
  message("Downloaded to ", path)
  invisible(path)
}
