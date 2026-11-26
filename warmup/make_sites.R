# Make the Day 1 warm-up file: a sites x species table of understory plants,
# with ambiguities that a one-line request leaves Claude to settle on its own.
# Run from the materials repository root: Rscript warmup/make_sites.R
# Writes warmup/sites.csv, handed out on Day 1 in an empty folder outside the template.

set.seed(20261210)

species <- c(
  "Acer saccharum", "Acer rubrum", "Acer spicatum", "Fagus grandifolia",
  "Betula alleghaniensis", "Abies balsamea", "Tsuga canadensis",
  "Trillium erectum", "Trillium grandiflorum", "Erythronium americanum",
  "Maianthemum canadense", "Maianthemum racemosum", "Clintonia borealis",
  "Oxalis montana", "Dryopteris carthusiana", "Dryopteris intermedia",
  "Athyrium filix-femina", "Polystichum acrostichoides",
  "Osmunda claytoniana", "Aralia nudicaulis", "Uvularia sessilifolia",
  "Medeola virginiana", "Streptopus lanceolatus", "Viola pubescens",
  "Viola sororia", "Carex pedunculata", "Carex arctata",
  "Carex plantaginea", "Mitella nuda", "Coptis trifolia",
  "Cornus canadensis", "Lysimachia borealis", "Lycopodium annotinum",
  "Huperzia lucidula", "Actaea rubra", "Caulophyllum thalictroides",
  "Sanguinaria canadensis", "Asarum canadense", "Anemone acutiloba",
  "Arisaema triphyllum"
)

n_sites <- 30
sites <- sprintf("S%02d", seq_len(n_sites))
prevalence <- runif(length(species), 0.15, 0.7)

# Counts: empty cell (NA here) when the species was not recorded
counts <- sapply(prevalence, function(p) {
  present <- runif(n_sites) < p
  ifelse(present, rpois(n_sites, 6) + 1, NA)
})
colnames(counts) <- species

# Ambiguity: explicit zeros, a species "recorded" with an abundance of 0
zero_cells <- which(is.na(counts) & runif(length(counts)) < 0.04)
counts[zero_cells] <- 0

# Ambiguity: one species also spelled with a typo, and one with a capital letter
add_variant <- function(m, name, n, overlap) {
  col <- rep(NA, nrow(m))
  with_original <- which(!is.na(m[, overlap]) & m[, overlap] > 0)
  without <- setdiff(seq_len(nrow(m)), with_original)
  rows <- c(sample(with_original, 2), sample(without, n - 2))
  col[rows] <- rpois(n, 4) + 1
  m <- cbind(m, col)
  colnames(m)[ncol(m)] <- name
  m
}
counts <- add_variant(counts, "Trilium erectum", 6, "Trillium erectum")
counts <- add_variant(counts, "Oxalis Montana", 4, "Oxalis montana")

# Ambiguity: identifications to genus only, next to species of the same genus
genus_only <- function(m, name, n) {
  col <- rep(NA, nrow(m))
  col[sample(nrow(m), n)] <- rpois(n, 3) + 1
  m <- cbind(m, col)
  colnames(m)[ncol(m)] <- name
  m
}
counts <- genus_only(counts, "Carex sp.", 8)
counts <- genus_only(counts, "Viola sp.", 6)

# Order species columns alphabetically, as a field sheet would
counts <- counts[, order(colnames(counts))]

df <- data.frame(
  site = sites,
  date = format(as.Date("2025-06-02") + sort(sample(0:70, n_sites, replace = TRUE))),
  elevation_m = round(runif(n_sites, 180, 620)),
  counts,
  check.names = FALSE
)

# Ambiguity: two sites visited twice, in spring and in summer
revisits <- df[df$site %in% c("S07", "S18"), ]
revisits$date <- format(as.Date(revisits$date) + 75)
species_cols <- setdiff(names(df), c("site", "date", "elevation_m"))
for (s in species_cols) {
  keep <- !is.na(revisits[[s]]) & runif(nrow(revisits)) < 0.7
  revisits[[s]] <- ifelse(keep, rpois(nrow(revisits), 5) + 1, NA)
}
df <- rbind(df, revisits)
df <- df[order(df$site, df$date), ]

# Ambiguity: sedges not surveyed at five sites ("NA", unlike an empty cell)
carex <- grep("^Carex", names(df), value = TRUE)
not_surveyed <- df$site %in% sprintf("S%02d", 26:30)
csv_values <- lapply(df, function(x) ifelse(is.na(x), "", as.character(x)))
csv_values <- as.data.frame(csv_values, check.names = FALSE)
csv_values[not_surveyed, carex] <- "NA"

write.csv(csv_values, "warmup/sites.csv", row.names = FALSE, quote = FALSE)
message("Wrote warmup/sites.csv: ", nrow(csv_values), " rows, ", length(species_cols), " species columns")
