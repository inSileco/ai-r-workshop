# inSileco ggplot2 themes: theme_insileco_light() and theme_insileco_dark(),
# with the brand chart palettes as scales. Colours and type come from
# references/guidelines.md in the insileco-brand skill.
#
# In a Quarto document or deck that uses the insileco extension:
#
#   source("_extensions/insileco/insileco-ggplot2.R")
#   ggplot(df, aes(x, y, fill = group)) +
#     geom_col() +
#     scale_fill_insileco_d() +
#     theme_insileco_light()
#
# Needs ggplot2 3.5 or later; with ggplot2 4.0 or later the themes also set the
# default colours of geoms and scales. Poppins is used when it is installed or
# when systemfonts can register it from the extension's fonts/ folder, in which
# case figures must be drawn with ragg (set below when knitr is running).

insileco_colours <- c(
  "dark-900"   = "#1f1d1e",
  "dark-800"   = "#07485e",
  "dark-700"   = "#396d7e",
  "dark-600"   = "#6a919e",
  "dark-400"   = "#9cb6bf",
  "dark-200"   = "#cddadf",
  "light-100"  = "#ffffff",
  "light-200"  = "#edf3f7",
  "yellow-500" = "#ceee60",
  "green-500"  = "#67c78e",
  "green-200"  = "#c2e9d2",
  "blue-500"   = "#a4d8ff"
)

# Chart palettes, per theme. The light ones are those of the guidelines; the
# dark ones extend them to marks on dark-800, where only lime, green, blue,
# white, and dark-400 (4.7:1) stay visible.
insileco_palettes <- list(
  light = list(
    fill = insileco_colours[c("dark-800", "green-500", "blue-500", "yellow-500", "dark-600")],
    line = insileco_colours[c("dark-800", "dark-600", "green-500")],
    sequential = insileco_colours[c("dark-200", "dark-800")],
    diverging = insileco_colours[c("dark-800", "dark-400", "light-200", "green-200", "green-500")]
  ),
  dark = list(
    fill = insileco_colours[c("yellow-500", "green-500", "blue-500", "light-100", "dark-400")],
    line = insileco_colours[c("yellow-500", "green-500", "blue-500", "light-100", "dark-400")],
    sequential = insileco_colours[c("dark-700", "green-500", "yellow-500")],
    diverging = insileco_colours[c("blue-500", "dark-400", "dark-700", "green-500", "yellow-500")]
  )
)

# Fonts ------------------------------------------------------------------------

.insileco_family <- local({
  font_dir <- file.path("_extensions", "insileco", "fonts")
  family <- "sans"
  if (requireNamespace("systemfonts", quietly = TRUE)) {
    if (any(systemfonts::system_fonts()$family == "Poppins")) {
      family <- "Poppins"
    } else if (file.exists(file.path(font_dir, "Poppins-Regular.ttf"))) {
      # "bold" is SemiBold, the heading weight of the brand.
      systemfonts::register_font(
        name = "Poppins",
        plain = file.path(font_dir, "Poppins-Regular.ttf"),
        bold = file.path(font_dir, "Poppins-SemiBold.ttf"),
        italic = file.path(font_dir, "Poppins-Italic.ttf"),
        bolditalic = file.path(font_dir, "Poppins-SemiBoldItalic.ttf")
      )
      family <- "Poppins"
    }
  }
  if (family == "sans") {
    message("insileco-ggplot2: Poppins not found; figures use the default sans-serif font.")
  }
  if (isTRUE(getOption("knitr.in.progress")) && requireNamespace("ragg", quietly = TRUE)) {
    knitr::opts_chunk$set(dev = "ragg_png")
  }
  family
})

# Themes -----------------------------------------------------------------------

.theme_insileco <- function(mode, base_size, base_family, grid, legend) {
  light <- mode == "light"
  bg <- if (light) insileco_colours[["light-100"]] else insileco_colours[["dark-800"]]
  text <- if (light) insileco_colours[["dark-800"]] else insileco_colours[["light-100"]]
  text_2 <- if (light) insileco_colours[["dark-700"]] else insileco_colours[["light-200"]]
  surface <- if (light) insileco_colours[["light-200"]] else insileco_colours[["dark-900"]]
  accent <- if (light) insileco_colours[["dark-800"]] else insileco_colours[["yellow-500"]]
  border <- grDevices::adjustcolor(text, alpha.f = 0.2)
  rule <- grDevices::adjustcolor(text, alpha.f = 0.1)
  pal <- insileco_palettes[[mode]]

  grid_line <- ggplot2::element_line(colour = rule, linewidth = 0.4)
  th <- ggplot2::theme_minimal(base_size = base_size, base_family = base_family) +
    ggplot2::theme(
      text = ggplot2::element_text(colour = text, family = base_family),
      plot.background = ggplot2::element_rect(fill = bg, colour = NA),
      panel.background = ggplot2::element_rect(fill = NA, colour = NA),
      plot.title = ggplot2::element_text(
        face = "bold", size = ggplot2::rel(1.3), hjust = 0,
        margin = ggplot2::margin(b = base_size * 0.4)
      ),
      plot.subtitle = ggplot2::element_text(
        colour = text_2, hjust = 0, margin = ggplot2::margin(b = base_size * 0.8)
      ),
      plot.caption = ggplot2::element_text(
        colour = text_2, size = ggplot2::rel(0.7), hjust = 0,
        margin = ggplot2::margin(t = base_size * 0.8)
      ),
      plot.title.position = "plot",
      plot.caption.position = "plot",
      plot.margin = ggplot2::margin(base_size, base_size, base_size, base_size),
      axis.title = ggplot2::element_text(colour = text_2, size = ggplot2::rel(0.8)),
      axis.text = ggplot2::element_text(colour = text_2, size = ggplot2::rel(0.8)),
      axis.line.x = ggplot2::element_line(colour = border, linewidth = 0.6),
      axis.ticks = ggplot2::element_blank(),
      panel.grid.major = grid_line,
      panel.grid.minor = ggplot2::element_blank(),
      legend.position = legend,
      legend.justification = "left",
      legend.location = "plot",
      legend.title = ggplot2::element_text(colour = text_2, size = ggplot2::rel(0.8)),
      legend.text = ggplot2::element_text(colour = text, size = ggplot2::rel(0.8)),
      legend.key = ggplot2::element_rect(fill = NA, colour = NA),
      strip.background = ggplot2::element_rect(fill = surface, colour = NA),
      strip.text = ggplot2::element_text(
        colour = text, face = "bold", size = ggplot2::rel(0.85), hjust = 0,
        margin = ggplot2::margin(base_size * 0.3, base_size * 0.4, base_size * 0.3, base_size * 0.4)
      ),
      panel.spacing = grid::unit(base_size, "pt")
    )
  if (!grepl("x", grid)) th <- th + ggplot2::theme(panel.grid.major.x = ggplot2::element_blank())
  if (!grepl("y", grid)) th <- th + ggplot2::theme(panel.grid.major.y = ggplot2::element_blank())

  # ggplot2 4.0: default colours of geoms and scales follow the theme.
  if (utils::packageVersion("ggplot2") >= "4.0.0") {
    th <- th + ggplot2::theme(
      geom = ggplot2::element_geom(
        ink = text, paper = bg, accent = accent, family = base_family
      ),
      palette.colour.discrete = unname(pal$line),
      palette.fill.discrete = unname(pal$fill),
      palette.colour.continuous = unname(pal$sequential),
      palette.fill.continuous = unname(pal$sequential)
    )
  }
  th
}

#' inSileco Light theme: white background, dark-800 text. For light slides and
#' documents.
#'
#' @param base_size Base font size in points: about 18 for a deck, 11 for a
#'   document.
#' @param base_family Font family; Poppins when available.
#' @param grid Major grid lines to draw: "xy", "x", "y", or "".
#' @param legend Legend position, "top" by default.
theme_insileco_light <- function(base_size = 18, base_family = .insileco_family,
                                 grid = "xy", legend = "top") {
  .theme_insileco("light", base_size, base_family, grid, legend)
}

#' inSileco Dark theme: dark-800 background, white text. For dark slides
#' ({.dark}, section openers); same arguments as theme_insileco_light().
theme_insileco_dark <- function(base_size = 18, base_family = .insileco_family,
                                grid = "xy", legend = "top") {
  .theme_insileco("dark", base_size, base_family, grid, legend)
}

# Scales -----------------------------------------------------------------------

.insileco_discrete <- function(aesthetic, mode, type, ...) {
  values <- unname(insileco_palettes[[match.arg(mode, c("light", "dark"))]][[type]])
  ggplot2::discrete_scale(
    aesthetic,
    palette = function(n) {
      if (n > length(values)) {
        warning(
          "The inSileco ", type, " palette has ", length(values), " colours; ",
          n, " categories were given. Group the smaller ones, or facet.",
          call. = FALSE
        )
      }
      values[seq_len(n)]
    },
    ...
  )
}

#' Discrete scales. `mode` is the theme ("light" or "dark"). `type` is "fill"
#' for filled marks (bars, areas, regions, up to 5 categories) or "line" for
#' lines and points (3 categories on light, 5 on dark). Colour scales default
#' to "line", fill scales to "fill".
scale_colour_insileco_d <- function(mode = "light", type = "line", ...) {
  .insileco_discrete("colour", mode, type, ...)
}
scale_color_insileco_d <- scale_colour_insileco_d

scale_fill_insileco_d <- function(mode = "light", type = "fill", ...) {
  .insileco_discrete("fill", mode, type, ...)
}

#' Continuous scales: "sequential" from low to high, or "diverging" around
#' `midpoint`.
.insileco_continuous <- function(aesthetic, mode, type, midpoint, ...) {
  values <- unname(insileco_palettes[[match.arg(mode, c("light", "dark"))]][[type]])
  # A bar long enough for its labels when the legend is on top.
  guide <- ggplot2::guide_colourbar(
    theme = ggplot2::theme(legend.key.width = grid::unit(12, "lines"))
  )
  if (type == "diverging") {
    ggplot2::scale_fill_gradientn(
      colours = values, aesthetics = aesthetic, guide = guide,
      rescaler = function(x, to = c(0, 1), from = range(x, na.rm = TRUE)) {
        scales::rescale_mid(x, to = to, from = from, mid = midpoint)
      },
      ...
    )
  } else {
    ggplot2::scale_fill_gradientn(colours = values, aesthetics = aesthetic, guide = guide, ...)
  }
}

scale_colour_insileco_c <- function(mode = "light", type = "sequential", midpoint = 0, ...) {
  .insileco_continuous("colour", mode, match.arg(type, c("sequential", "diverging")), midpoint, ...)
}
scale_color_insileco_c <- scale_colour_insileco_c

scale_fill_insileco_c <- function(mode = "light", type = "sequential", midpoint = 0, ...) {
  .insileco_continuous("fill", mode, match.arg(type, c("sequential", "diverging")), midpoint, ...)
}
