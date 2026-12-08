# Random forest classification of obs2 (see basic_regression_data.R).
#
# A forest of 500 classification trees predicts obs2 (cat1, cat2, cat3) from
# all six candidate variables, var1..var6, with no variable selection. Results:
#   1. Variable importance (mean decrease in Gini impurity).
#   2. Out-of-bag (OOB) confusion matrix: each row is predicted only by the
#      trees that did not see it during training.
#   3. Predicted P(obs2 = cat1) along var4, other variables held at their mean,
#      over the same extended range as the regression predictions figure.
#
# Run from anywhere inside the project: Rscript slides/scripts/random_forest.R
# Output: slides/fig/random_forest_obs2.png

library(ggplot2)

# inSileco brand: themes, palettes, and Poppins.
withr::with_dir(
  here::here(),
  source(here::here("_extensions", "insileco", "insileco-ggplot2.R"))
)

# Simulated data: dat, true_vars2, n_num.
source(here::here("slides", "scripts", "basic_regression_data.R"))

vars_num <- paste0("var", seq_len(n_num))

# Model ------------------------------------------------------------------------

set.seed(123)
rf <- randomForest::randomForest(
  reformulate(vars_num, "obs2"),
  data = dat, ntree = 500, importance = TRUE
)
print(rf)

oob_accuracy <- 1 - rf$err.rate[rf$ntree, "OOB"]

# 1. Variable importance -------------------------------------------------------

imp <- data.frame(
  variable = rownames(randomForest::importance(rf)),
  gini = randomForest::importance(rf, type = 2)[, 1]
)
imp$role <- factor(
  ifelse(imp$variable %in% true_vars2, "Builds obs2", "Noise"),
  levels = c("Builds obs2", "Noise")
)
imp$variable <- factor(imp$variable, levels = imp$variable[order(imp$gini)])

p_imp <- ggplot(imp, aes(gini, variable, fill = role)) +
  geom_col(width = 0.7) +
  facet_wrap(~"Variable importance") +
  scale_fill_manual(
    values = c(
      "Builds obs2" = insileco_colours[["green-500"]],
      "Noise" = insileco_colours[["dark-400"]]
    ),
    name = NULL
  ) +
  labs(x = "Mean decrease in Gini", y = NULL) +
  theme_insileco_light(base_size = 18, grid = "x")

# 2. OOB confusion matrix ------------------------------------------------------

cm <- as.data.frame(table(observed = dat$obs2, predicted = rf$predicted))
cm$observed <- factor(cm$observed, levels = rev(levels(dat$obs2)))
cm$label_colour <- ifelse(cm$Freq > max(cm$Freq) / 2, "light", "dark")

p_cm <- ggplot(cm, aes(predicted, observed, fill = Freq)) +
  geom_tile(colour = insileco_colours[["light-100"]], linewidth = 2) +
  geom_text(
    aes(label = Freq, colour = label_colour),
    size = 7, family = .insileco_family, fontface = "bold"
  ) +
  facet_wrap(~ sprintf("OOB confusion matrix · accuracy %.0f%%", 100 * oob_accuracy)) +
  scale_fill_insileco_c() +
  guides(fill = "none") +
  scale_colour_manual(
    values = c(
      light = insileco_colours[["light-100"]],
      dark = insileco_colours[["dark-800"]]
    ),
    guide = "none"
  ) +
  labs(x = "Predicted", y = "Observed") +
  theme_insileco_light(base_size = 18, grid = "")

# 3. P(obs2 = cat1) along var4 -------------------------------------------------

pad <- 0.3
x <- dat$var4
ext <- pad * diff(range(x))
grid <- as.data.frame(lapply(dat[vars_num], function(v) rep(mean(v), 400)))
grid$var4 <- seq(min(x) - ext, max(x) + ext, length.out = 400)
grid$pred <- predict(rf, newdata = grid, type = "prob")[, "cat1"]

p_pred <- ggplot(grid, aes(var4, pred)) +
  geom_point(
    data = data.frame(var4 = dat$var4, y = as.integer(dat$obs2 == "cat1")),
    aes(var4, y), colour = insileco_colours[["dark-400"]], size = 2, alpha = 0.6
  ) +
  geom_line(colour = insileco_colours[["dark-800"]], linewidth = 1.4) +
  facet_wrap(~"P(obs2 = cat1) along var4") +
  coord_cartesian(ylim = c(-0.05, 1.05)) +
  labs(x = "var4", y = "Prediction") +
  theme_insileco_light(base_size = 18)

# Figure -----------------------------------------------------------------------

p <- patchwork::wrap_plots(p_imp, p_cm, p_pred, nrow = 1, widths = c(1, 0.9, 1.2))

out <- here::here("slides", "fig", "random_forest_obs2.png")
ggsave(out, p, width = 18, height = 6.75, dpi = 150, device = ragg::agg_png)
message("Figure saved to ", out)
