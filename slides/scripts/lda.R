# Linear discriminant analysis (LDA) of obs2 (see basic_regression_data.R).
#
# LDA (MASS::lda) predicts obs2 (cat1, cat2, cat3) from all six candidate
# variables, var1..var6, with no variable selection. It looks for the linear
# combinations of the variables (the discriminant axes LD1 and LD2; at most
# number of categories - 1) that best separate the categories, assuming each
# category is a cloud of points with the same spread. Results:
#   1. The 100 rows projected on LD1 and LD2, coloured by observed category,
#      with one arrow per variable (its coefficients on the two axes).
#   2. Leave-one-out cross-validated confusion matrix: each row is predicted by
#      an LDA fitted on the 99 other rows (lda(CV = TRUE)).
#   3. Predicted P(obs2 = cat1) along var4, other variables held at their mean,
#      over the same extended range as the regression predictions figure.
#
# Run from anywhere inside the project: Rscript slides/scripts/lda.R
# Output: slides/fig/lda_obs2.png

library(ggplot2)

# inSileco brand: themes, palettes, and Poppins.
withr::with_dir(
  here::here(),
  source(here::here("_extensions", "insileco", "insileco-ggplot2.R"))
)

# Simulated data: dat, true_vars2, n_num.
source(here::here("slides", "scripts", "basic_regression_data.R"))

vars_num <- paste0("var", seq_len(n_num))
form <- reformulate(vars_num, "obs2")

# Model ------------------------------------------------------------------------

ld <- MASS::lda(form, data = dat)
print(ld)

# Leave-one-out cross-validation, built into lda().
cv_pred <- MASS::lda(form, data = dat, CV = TRUE)$class
cv_accuracy <- mean(cv_pred == dat$obs2)
cat(sprintf("\nLeave-one-out cross-validated accuracy: %.0f%%\n", 100 * cv_accuracy))
cat(sprintf("Training accuracy: %.0f%%\n",
            100 * mean(predict(ld, dat)$class == dat$obs2)))

# 1. Rows on the discriminant axes ---------------------------------------------

scores <- data.frame(predict(ld, dat)$x, obs2 = dat$obs2)
trace_pct <- 100 * ld$svd^2 / sum(ld$svd^2)  # share of separation per axis

# Arrows: the coefficients of each variable, rescaled to the spread of the scores.
coefs <- as.data.frame(ld$scaling)
coefs$variable <- rownames(coefs)
coefs$role <- ifelse(coefs$variable %in% true_vars2, "Builds obs2", "Noise")
arrow_scale <- 0.8 * max(abs(as.matrix(scores[, c("LD1", "LD2")]))) /
  max(sqrt(coefs$LD1^2 + coefs$LD2^2))
coefs$x <- coefs$LD1 * arrow_scale
coefs$y <- coefs$LD2 * arrow_scale

p_ld <- ggplot(scores, aes(LD1, LD2)) +
  geom_hline(yintercept = 0, colour = insileco_colours[["dark-200"]]) +
  geom_vline(xintercept = 0, colour = insileco_colours[["dark-200"]]) +
  geom_point(aes(colour = obs2), size = 2.8, alpha = 0.8) +
  geom_segment(
    data = coefs, aes(0, 0, xend = x, yend = y, linetype = role),
    colour = insileco_colours[["dark-800"]], linewidth = 0.9,
    arrow = arrow(length = unit(0.25, "cm"))
  ) +
  ggrepel::geom_label_repel(
    data = coefs, aes(x, y, label = variable),
    family = .insileco_family, size = 4.5, colour = insileco_colours[["dark-800"]],
    fill = insileco_colours[["light-100"]], label.size = 0,
    label.padding = unit(0.15, "lines"), min.segment.length = 0,
    segment.colour = insileco_colours[["dark-400"]], box.padding = 0.4, seed = 1
  ) +
  facet_wrap(~"Rows on the discriminant axes") +
  scale_colour_manual(
    values = c(
      cat1 = insileco_colours[["green-500"]],
      cat2 = insileco_colours[["dark-700"]],
      cat3 = insileco_colours[["blue-500"]]
    ),
    name = NULL
  ) +
  scale_linetype_manual(values = c("Builds obs2" = 1, "Noise" = 3), name = NULL) +
  coord_equal() +
  labs(
    x = sprintf("LD1 (%.0f%%)", trace_pct[1]),
    y = sprintf("LD2 (%.0f%%)", trace_pct[2])
  ) +
  theme_insileco_light(base_size = 18) +
  theme(legend.position = "bottom", legend.box = "vertical", legend.spacing.y = unit(0, "pt"))

# 2. Cross-validated confusion matrix ------------------------------------------

cm <- as.data.frame(table(observed = dat$obs2, predicted = cv_pred))
cm$observed <- factor(cm$observed, levels = rev(levels(dat$obs2)))
cm$label_colour <- ifelse(cm$Freq > max(cm$Freq) / 2, "light", "dark")

p_cm <- ggplot(cm, aes(predicted, observed, fill = Freq)) +
  geom_tile(colour = insileco_colours[["light-100"]], linewidth = 2) +
  geom_text(
    aes(label = Freq, colour = label_colour),
    size = 7, family = .insileco_family, fontface = "bold"
  ) +
  facet_wrap(~ sprintf("CV confusion matrix · accuracy %.0f%%", 100 * cv_accuracy)) +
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
grid$pred <- predict(ld, newdata = grid)$posterior[, "cat1"]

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

p <- patchwork::wrap_plots(p_ld, p_cm, p_pred, nrow = 1, widths = c(1.1, 0.9, 1.2))

out <- here::here("slides", "fig", "lda_obs2.png")
ggsave(out, p, width = 18, height = 6.75, dpi = 150, device = ragg::agg_png)
message("Figure saved to ", out)
