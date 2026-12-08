# Classical regressions on a simulated dataset (see basic_regression_data.R).
#
# 1. Adjusted R² of every linear model of obs1 (every non-empty subset of
#    var1..var6, 63 models) against the number of variables in the model,
#    highlighting the true model.
# 2. Predictions of three models for each response, side by side:
#    obs1 (numeric, linear regression) along var1, and obs2 (categorical,
#    logistic regression of P(obs2 = "cat1")) along var4. The three models are
#    the simplest (the selected variable only), the best of all subsets
#    (adjusted R² for obs1, AIC for obs2), and an overfitted one (degree-8
#    polynomials of every variable). The other variables are held at their
#    mean. Two versions: the selected variable spans its observed range only
#    (interpolation), then its observed range extended by 30% on each side
#    (extrapolation).
#
# Run from anywhere inside the project: Rscript slides/scripts/basic_regression.R
# Output: slides/fig/basic_regression_adj_r2.png
#         slides/fig/basic_regression_predictions_range.png
#         slides/fig/basic_regression_predictions.png

library(ggplot2)

# inSileco brand: themes, palettes, and Poppins (registered from the extension's
# fonts/ folder, which the helper looks for relative to the project root).
withr::with_dir(
  here::here(),
  source(here::here("_extensions", "insileco", "insileco-ggplot2.R"))
)

# Simulated data: dat, true_vars, true_vars2, n_num (basic_regression_data.R) 

source(here::here("slides", "scripts", "basic_regression_data.R"))

# Functions --------------------------------------------------------------------

# Fit every non-empty subset of `vars` and return one row per model.
fit_all_models <- function(data, vars, true_vars) {
  subsets <- unlist(
    lapply(seq_along(vars), function(k) combn(vars, k, simplify = FALSE)),
    recursive = FALSE
  )
  res <- do.call(rbind, lapply(subsets, function(v) {
    fit <- lm(reformulate(v, response = "obs1"), data = data)
    data.frame(
      model = paste(v, collapse = " + "),
      n_variables = length(v),
      adj_r2 = summary(fit)$adj.r.squared,
      true_model = setequal(v, true_vars)
    )
  }))
  res <- res[order(-res$adj_r2), ]
  rownames(res) <- NULL
  res
}

# Adjusted R² against the number of variables, true model highlighted.
plot_adj_r2 <- function(res) {
  res$type <- factor(
    ifelse(res$true_model, "True model", "Other models"),
    levels = c("Other models", "True model")
  )
  true_pt <- res[res$true_model, ]
  n_max <- max(res$n_variables)

  ggplot(res, aes(n_variables, adj_r2, colour = type)) +
    geom_point(
      data = res[!res$true_model, ],
      size = 3, alpha = 0.7,
      position = position_jitter(width = 0.08, height = 0, seed = 1)
    ) +
    geom_point(data = true_pt, size = 6) +
    annotate(
      "text",
      x = true_pt$n_variables, y = true_pt$adj_r2 + 0.06,
      label = true_pt$model, size = 5,
      colour = insileco_colours[["dark-800"]], family = .insileco_family
    ) +
    scale_colour_manual(
      values = c(
        "Other models" = insileco_colours[["dark-600"]],
        "True model" = insileco_colours[["green-500"]]
      ),
      name = NULL
    ) +
    scale_x_continuous(breaks = seq_len(n_max), limits = c(0.8, n_max + 0.2)) +
    labs(x = "Number of variables in the model", y = "Adjusted R²") +
    theme_insileco_light(base_size = 18, grid = "y")
}

save_fig <- function(p, file, width = 12, height = 6.75) {
  out <- here::here("slides", "fig", file)
  ggsave(out, p, width = width, height = height, dpi = 150, device = ragg::agg_png)
  message("Figure saved to ", out)
}

show_results <- function(res, title) {
  cat("\n==", title, "==\n")
  print(transform(res, adj_r2 = round(adj_r2, 3)), row.names = FALSE)
}

# 1. Adjusted R² of every model of obs1 ---------------------------------------

vars_num <- paste0("var", seq_len(n_num))
res_num <- fit_all_models(dat, vars_num, true_vars)
show_results(res_num, "obs1: adjusted R² of every model")
save_fig(plot_adj_r2(res_num), "basic_regression_adj_r2.png")

# 2. Predictions of the simplest, best, and overfitted models -----------------

# obs2 is modelled as a binary outcome: is it cat1 (var4 the largest)?
dat$obs2_is_cat1 <- as.integer(dat$obs2 == "cat1")

# Best logistic model of obs2: lowest AIC over every subset of var1..var6.
subsets <- unlist(
  lapply(seq_along(vars_num), function(k) combn(vars_num, k, simplify = FALSE)),
  recursive = FALSE
)
aic2 <- sapply(subsets, function(v) {
  AIC(glm(reformulate(v, "obs2_is_cat1"), family = binomial, data = dat))
})
best2 <- subsets[[which.min(aic2)]]
best1 <- strsplit(res_num$model[1], " \\+ ")[[1]]

overfit_terms <- paste0("poly(", vars_num, ", 8)")

models <- list(
  obs1 = list(
    response = "obs1", selected = "var1", family = gaussian,
    terms = list(Simplest = "var1", Best = best1, Overfitted = overfit_terms)
  ),
  obs2 = list(
    response = "obs2_is_cat1", selected = "var4", family = binomial,
    terms = list(Simplest = "var4", Best = best2, Overfitted = overfit_terms)
  )
)

# Prediction grid: the selected variable spans its observed range extended by
# `pad` (a share of that range) on each side; the other variables are held at
# their mean.
predict_along <- function(m, pad = 0.3) {
  x <- dat[[m$selected]]
  grid <- as.data.frame(lapply(dat[vars_num], function(v) rep(mean(v), 400)))
  ext <- pad * diff(range(x))
  grid[[m$selected]] <- seq(min(x) - ext, max(x) + ext, length.out = 400)
  do.call(rbind, lapply(names(m$terms), function(nm) {
    # The overfitted logistic model separates the data perfectly, so glm warns
    # that fitted probabilities of 0 or 1 occurred: that is the point here.
    fit <- suppressWarnings(
      glm(reformulate(m$terms[[nm]], m$response), family = m$family, data = dat)
    )
    data.frame(
      model = nm,
      formula = paste(m$terms[[nm]], collapse = " + "),
      x = grid[[m$selected]],
      pred = predict(fit, newdata = grid, type = "response")
    )
  }))
}

panel_label <- c(
  obs1 = "obs1 (numeric) along var1",
  obs2 = "P(obs2 = cat1) along var4"
)

points <- rbind(
  data.frame(panel = panel_label[["obs1"]], x = dat$var1, y = dat$obs1),
  data.frame(panel = panel_label[["obs2"]], x = dat$var4, y = dat$obs2_is_cat1)
)

# One plot per response, so each keeps its own y limits: the overfitted model
# leaves the frame when it extrapolates instead of squashing the other lines.
y_lim <- list(
  obs1 = range(dat$obs1) + c(-1, 1),
  obs2 = c(-0.05, 1.05)
)

# Predictions of the three models for both responses, the selected variable
# spanning its observed range extended by `pad` on each side.
plot_predictions <- function(pad) {
  pred <- do.call(rbind, lapply(names(models), function(r) {
    cbind(panel = panel_label[[r]], predict_along(models[[r]], pad = pad))
  }))
  pred$model <- factor(pred$model, levels = c("Simplest", "Best", "Overfitted"))

  plot_panel <- function(r) {
    lab <- panel_label[[r]]
    ggplot(pred[pred$panel == lab, ], aes(x, pred, colour = model)) +
      geom_point(
        data = points[points$panel == lab, ], aes(x, y), inherit.aes = FALSE,
        colour = insileco_colours[["dark-400"]], size = 2, alpha = 0.6
      ) +
      geom_line(linewidth = 1.4) +
      facet_wrap(~panel) +
      coord_cartesian(ylim = y_lim[[r]]) +
      scale_colour_insileco_d(name = NULL) +
      labs(x = models[[r]]$selected, y = "Prediction") +
      theme_insileco_light(base_size = 18)
  }

  patchwork::wrap_plots(lapply(names(models), plot_panel), nrow = 1) +
    patchwork::plot_layout(guides = "collect") &
    theme(legend.position = "top", legend.justification = "left")
}

cat("\n== Models used for the predictions ==\n")
for (r in names(models)) {
  cat(panel_label[[r]], "\n")
  for (nm in names(models[[r]]$terms)) {
    cat("  ", nm, ": ", paste(models[[r]]$terms[[nm]], collapse = " + "), "\n", sep = "")
  }
}

# Observed range only: no extrapolation.
save_fig(plot_predictions(pad = 0), "basic_regression_predictions_range.png", width = 16)
# Observed range extended by 30% on each side.
save_fig(plot_predictions(pad = 0.3), "basic_regression_predictions.png", width = 16)
