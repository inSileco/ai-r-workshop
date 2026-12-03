# Run the whole analysis, from raw data to the manuscript draft.
# Run from the project root: source("analysis/run.R")

devtools::load_all()

# 1. Download the raw data into data-raw/
download_data(
  url = "https://insileco-workshop.s3.ca-central-1.amazonaws.com/ai-r-workshop/round_goby_occurrences.csv",
  path = "data-raw/occurrences.csv"
)


# 2. Clean the occurrences
occurrences <- readr::read_csv(
  "data-raw/occurrences.csv",
  col_types = readr::cols(.default = readr::col_character())
) |>
  dplyr::mutate(dplyr::across(
    c(decimalLatitude, decimalLongitude),
    as.numeric
  ))
cleaned <- clean_occurrences(occurrences)


# 3. Summarise the records
records <- summarise_records(cleaned)
dir.create("outputs", showWarnings = FALSE)
readr::write_csv(records, "outputs/records.csv")


# 4. How far did the invasion front go each year?
front <- summarise_front(cleaned)
readr::write_csv(front, "outputs/front.csv")
ggplot2::ggsave(
  "outputs/front.png",
  plot_front(front),
  width = 7,
  height = 4.5,
  dpi = 150,
  bg = "white"
)


# 5. Count the watersheds reached each year, and fit the logistic curve
spread <- summarise_spread(cleaned)
readr::write_csv(spread, "outputs/spread.csv")
parameters <- fit_spread(spread)
readr::write_csv(parameters, "outputs/parameters.csv")


# 6. Plot the spread, and map the records over time
ggplot2::ggsave(
  "outputs/spread.png",
  plot_spread(spread, parameters),
  width = 7,
  height = 4.5,
  dpi = 150,
  bg = "white"
)
ggplot2::ggsave(
  "outputs/map.png",
  map_spread(cleaned, by_years = c(1995, 2005, 2015, 2026)),
  width = 10,
  height = 6,
  dpi = 150,
  bg = "white"
)


# 7. Render the manuscript draft
quarto::quarto_render("manuscript")
