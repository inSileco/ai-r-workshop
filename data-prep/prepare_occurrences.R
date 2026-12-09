# Prepare the frozen round goby dataset of the case study.
#
# Downloads every round goby (Neogobius melanostomus, NAS species 713)
# record from the USGS Nonindigenous Aquatic Species (NAS) API, and adds to
# each record the HydroBASINS level 7 watershed it falls in. NAS gives a US
# watershed (HUC8) only, so most Québec records have none; HydroBASINS
# delineates watersheds the same way in both countries. Nothing is cleaned:
# every record is kept, and every NAS column but `year`, `month`, and `day`
# (left out for the date-cleaning exercise) is kept as the API returns it (each
# record's list of references as JSON text, since a CSV cell cannot hold a
# list), and the cleaning is left to the workshop pipeline. One column is
# added: `hybas_id`, missing for records in no watershed (in the St.
# Lawrence estuary, which HydroBASINS treats as sea).
#
# The output is hosted on the public bucket, at
# https://insileco-workshop.s3.ca-central-1.amazonaws.com/ai-r-workshop/round_goby_occurrences.csv
# HydroBASINS itself is not hosted: its licence forbids distributing it as
# a stand-alone product. Only the watershed identifiers go in the dataset.
#
# Run from the root of the materials repository:
#   Rscript data-prep/prepare_occurrences.R
# Needs dplyr, jsonlite, readr, and sf. Writes
# data-prep/output/round_goby_occurrences.csv, which git ignores.

species_id <- 713
level <- 7
out <- "data-prep/output/round_goby_occurrences.csv"

# 1. NAS records, page by page, as download_data() does in the template
url <- "https://nas.er.usgs.gov/api/v2/occurrence/search"
page_size <- 1000
pages <- list()
offset <- 0
repeat {
  query <- sprintf(
    "%s?species_ID=%s&offset=%d&limit=%d",
    url,
    species_id,
    offset,
    page_size
  )
  response <- jsonlite::fromJSON(query)
  records <- response$results
  if (NROW(records) == 0) {
    break
  }
  # A CSV cell cannot hold a list: each record's references are kept as JSON
  records$references <- vapply(
    records$references,
    function(x) as.character(jsonlite::toJSON(x, auto_unbox = TRUE)),
    character(1)
  )
  pages[[length(pages) + 1]] <- records
  offset <- offset + nrow(records)
  if (identical(response$endOfRecords, "true")) {
    break
  }
}
occurrences <- dplyr::bind_rows(pages)
# The year, month, and day are left out on purpose: participants recover the
# year from `date`, whose format varies (YYYY-M-D, YYYY-M, or YYYY)
occurrences <- dplyr::select(occurrences, -c(year, month, day))
cat("NAS records:", nrow(occurrences), "\n")
cat("Accessed:", format(Sys.time(), "%Y-%m-%d %H:%M %Z"), "\n")

# 2. HydroBASINS level 7 for North America, repaired as in prepare_basins.R
name <- sprintf("hybas_na_lev%02d_v1c", level)
zip_url <- sprintf(
  "https://data.hydrosheds.org/file/HydroBASINS/standard/%s.zip",
  name
)
work <- file.path(tempdir(), "hydrobasins")
dir.create(work, showWarnings = FALSE)
options(timeout = max(600, getOption("timeout")))
utils::download.file(
  zip_url,
  file.path(work, paste0(name, ".zip")),
  mode = "wb"
)
utils::unzip(file.path(work, paste0(name, ".zip")), exdir = work)
basins <- sf::st_read(file.path(work, paste0(name, ".shp")), quiet = TRUE)
basins <- sf::st_make_valid(basins)["HYBAS_ID"]

# 3. The watershed of each record. Every record keeps its row.
points <- sf::st_as_sf(
  occurrences,
  coords = c("decimalLongitude", "decimalLatitude"),
  crs = sf::st_crs(basins),
  remove = FALSE
)
joined <- sf::st_join(points, basins, join = sf::st_within) |>
  sf::st_drop_geometry()
if (nrow(joined) != nrow(occurrences)) {
  stop("A record fell in more than one watershed: ", nrow(joined), " rows")
}
occurrences$hybas_id <- format(joined$HYBAS_ID, scientific = FALSE, trim = TRUE)
occurrences$hybas_id[is.na(joined$HYBAS_ID)] <- NA

# A summary only: the data are not changed
no_huc8 <- is.na(occurrences$huc8) | occurrences$huc8 == "00000000"
cat("Records with no HUC8 (missing or 00000000):", sum(no_huc8), "\n")
cat("  of which given a watershed:", sum(no_huc8 & !is.na(occurrences$hybas_id)), "\n")
cat("Records in no watershed:", sum(is.na(occurrences$hybas_id)), "\n")

dir.create(dirname(out), showWarnings = FALSE, recursive = TRUE)
readr::write_csv(occurrences, out)
cat("Written:", out, round(file.size(out) / 1e6, 1), "MB\n")
