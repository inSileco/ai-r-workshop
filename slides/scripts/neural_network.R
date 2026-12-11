# Neural network classification of obs2 (see basic_regression_data.R).
#
# A feedforward network with one hidden layer (nnet) predicts obs2 (cat1, cat2,
# cat3) from all six candidate variables, var1..var6: 6 inputs, 5 hidden
# neurons, 3 outputs (softmax), 53 weights. Results:
#   1. The fitted network: every weight drawn as an edge, its width the size of
#      the weight and its colour its sign (biases not drawn); the noise
#      inputs (var1..var3) are shaded.
#   2. Cross-validated confusion matrix: each row is predicted by a network
#      fitted without it (10-fold cross-validation), an honest error estimate
#      comparable to the random forest's out-of-bag one.
#   3. Predicted P(obs2 = cat1) along var4, other variables held at their mean,
#      over the same extended range as the regression predictions figure.
#
# Run from anywhere inside the project: Rscript slides/scripts/neural_network.R
# Output: slides/fig/neural_network_obs2.png

library(ggplot2)

# inSileco brand: themes, palettes, and Poppins.
withr::with_dir(
  here::here(),
  source(here::here("_extensions", "insileco", "insileco-ggplot2.R"))
)

# Simulated data: dat, n_num.
source(here::here("slides", "scripts", "basic_regression_data.R"))

vars_num <- paste0("var", seq_len(n_num))
form <- reformulate(vars_num, "obs2")
n_hidden <- 5    # neurons in the hidden layer
decay <- 0.01    # weight decay: penalises large weights, limits overfitting

fit_nnet <- function(data) {
  # Weights start at random values: several restarts would be safer, one
  # seeded fit is enough here.
  nnet::nnet(form, data = data, size = n_hidden, decay = decay,
             maxit = 1000, trace = FALSE)
}

# Model ------------------------------------------------------------------------

set.seed(123)
nn <- fit_nnet(dat)
print(nn)

# 10-fold cross-validation.
folds <- sample(rep(1:10, length.out = nrow(dat)))
cv_pred <- factor(character(nrow(dat)), levels = levels(dat$obs2))
for (k in 1:10) {
  test <- folds == k
  cv_pred[test] <- predict(fit_nnet(dat[!test, ]), dat[test, ], type = "class")
}
cv_accuracy <- mean(cv_pred == dat$obs2)
cat(sprintf("Cross-validated accuracy: %.0f%%\n", 100 * cv_accuracy))
cat(sprintf("Training accuracy: %.0f%%\n",
            100 * mean(predict(nn, dat, type = "class") == dat$obs2)))

# 1. The network ---------------------------------------------------------------

# coef() names the weights "i1->h1", "h1->o2", "b->h1", ...
w <- coef(nn)
w <- w[!grepl("^b->", names(w))]
ends <- do.call(rbind, strsplit(names(w), "->"))
edges <- data.frame(from = ends[, 1], to = ends[, 2], weight = unname(w))

layer_nodes <- function(prefix, labels, x) {
  data.frame(
    id = paste0(prefix, seq_along(labels)),
    label = labels,
    x = x,
    y = rev(seq_along(labels)) - (length(labels) + 1) / 2
  )
}
nodes <- rbind(
  layer_nodes("i", vars_num, 0),
  layer_nodes("h", paste0("h", seq_len(n_hidden)), 1),
  layer_nodes("o", levels(dat$obs2), 2)
)
nodes$layer <- c("i" = "Input", "h" = "Hidden", "o" = "Output")[substr(nodes$id, 1, 1)]
nodes$fill <- ifelse(nodes$label %in% setdiff(vars_num, true_vars2), "Noise", "Other")

edges <- cbind(
  edges,
  setNames(nodes[match(edges$from, nodes$id), c("x", "y")], c("x", "y")),
  setNames(nodes[match(edges$to, nodes$id), c("x", "y")], c("xend", "yend"))
)
edges$sign <- ifelse(edges$weight > 0, "Positive", "Negative")
edges <- edges[order(abs(edges$weight)), ]  # largest weights drawn on top

p_net <- ggplot() +
  geom_segment(
    data = edges,
    aes(x, y, xend = xend, yend = yend, linewidth = abs(weight), colour = sign),
    alpha = 0.8
  ) +
  geom_point(
    data = nodes, aes(x, y, fill = fill), size = 15, shape = 21, stroke = 1.2,
    colour = insileco_colours[["dark-800"]]
  ) +
  scale_fill_manual(
    values = c(
      Noise = insileco_colours[["dark-200"]],
      Other = insileco_colours[["light-200"]]
    ),
    guide = "none"
  ) +
  geom_text(
    data = nodes, aes(x, y, label = label),
    family = .insileco_family, size = 4.2, colour = insileco_colours[["dark-800"]]
  ) +
  annotate(
    "text", x = 0:2, y = max(nodes$y) + 0.9, label = c("Input", "Hidden", "Output"),
    family = .insileco_family, size = 5, colour = insileco_colours[["dark-600"]]
  ) +
  facet_wrap(~"Network · 6-5-3") +
  scale_colour_manual(
    values = c(
      Positive = insileco_colours[["green-500"]],
      Negative = insileco_colours[["dark-800"]]
    ),
    name = "Weight"
  ) +
  scale_linewidth(range = c(0.2, 3), guide = "none") +
  scale_x_continuous(expand = expansion(add = 0.3)) +
  scale_y_continuous(expand = expansion(add = c(0.6, 0.3))) +
  labs(x = NULL, y = NULL) +
  theme_insileco_light(base_size = 18, grid = "") +
  theme(
    axis.text = element_blank(),
    axis.line = element_blank(),
    axis.line.x = element_blank(),
    axis.ticks = element_blank(),
    legend.position = "bottom"
  )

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
grid$pred <- predict(nn, newdata = grid, type = "raw")[, "cat1"]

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

p <- patchwork::wrap_plots(p_net, p_cm, p_pred, nrow = 1, widths = c(1.1, 0.9, 1.2))

out <- here::here("slides", "fig", "neural_network_obs2.png")
ggsave(out, p, width = 18, height = 6.75, dpi = 150, device = ragg::agg_png)
message("Figure saved to ", out)

# 4. The calculation, by hand, for one row --------------------------------------
#
# Forward pass of row 1 (the first row of the table on the slides) through the
# fitted network, with the weights from coef(nn):
#   hidden neuron j:  z_j = b_j + sum_i w_ij x_i    h_j = sigmoid(z_j)
#   output k:         z_k = b_k + sum_j w_jk h_j    P(cat_k) = softmax(z)_k
# Checked against predict().
# Output: slides/fig/neural_network_calculation.png

sigmoid <- function(z) 1 / (1 + exp(-z))
softmax <- function(z) exp(z) / sum(exp(z))

row_id <- 1
x_row <- unlist(dat[row_id, vars_num])
wts <- coef(nn)
weight <- function(from, to) wts[[paste0(from, "->", to)]]

hidden <- data.frame(neuron = paste0("h", seq_len(n_hidden)))
hidden$z <- sapply(seq_len(n_hidden), function(j) {
  weight("b", paste0("h", j)) +
    sum(sapply(seq_along(x_row), function(i) weight(paste0("i", i), paste0("h", j)) * x_row[[i]]))
})
hidden$h <- sigmoid(hidden$z)

output <- data.frame(category = levels(dat$obs2))
output$z <- sapply(seq_along(output$category), function(k) {
  weight("b", paste0("o", k)) +
    sum(sapply(seq_len(n_hidden), function(j) weight(paste0("h", j), paste0("o", k)) * hidden$h[j]))
})
output$p <- softmax(output$z)

stopifnot(isTRUE(all.equal(
  output$p, unname(predict(nn, dat[row_id, ], type = "raw")[1, ]), tolerance = 1e-6
)))

cat(sprintf("\n== Forward pass of row %d (observed: %s) ==\n", row_id, dat$obs2[row_id]))
print(round(x_row, 2))
print(transform(hidden, z = round(z, 2), h = round(h, 3)), row.names = FALSE)
print(transform(output, z = round(z, 2), p = round(p, 3)), row.names = FALSE)

# Left: the sigmoid, with the five hidden neurons of row 1 on the curve.
z_lim <- max(8, ceiling(max(abs(hidden$z))))
curve_df <- data.frame(z = seq(-z_lim, z_lim, length.out = 400))
curve_df$h <- sigmoid(curve_df$z)

p_sigmoid <- ggplot(curve_df, aes(z, h)) +
  geom_hline(yintercept = c(0, 1), colour = insileco_colours[["dark-200"]], linetype = 2) +
  geom_line(colour = insileco_colours[["dark-800"]], linewidth = 1.4) +
  geom_point(data = hidden, colour = insileco_colours[["green-500"]], size = 4.5) +
  ggrepel::geom_label_repel(
    data = hidden, aes(label = sprintf("%s: z = %.2f, h = %.2f", neuron, z, h)),
    nudge_x = ifelse(hidden$z > 0, -4, 4), nudge_y = ifelse(hidden$z > 0, -0.12, 0.12),
    direction = "y", min.segment.length = 0, segment.colour = insileco_colours[["dark-400"]],
    family = .insileco_family, size = 4.5, colour = insileco_colours[["dark-800"]],
    fill = insileco_colours[["light-100"]], label.size = 0, seed = 1
  ) +
  annotate(
    "text", x = -z_lim, y = 0.85, hjust = 0,
    label = "h = 1 / (1 + exp(-z))",
    family = .insileco_family, size = 5.5, colour = insileco_colours[["dark-800"]]
  ) +
  facet_wrap(~"Hidden neurons: sigmoid activation") +
  scale_y_continuous(breaks = c(0, 0.5, 1)) +
  labs(
    x = "z = bias + weighted sum of var1..var6",
    y = "Output of the neuron, h"
  ) +
  theme_insileco_light(base_size = 18)

# Right: the softmax, from the three output sums to the three probabilities.
output$label <- sprintf("z = %.2f\nP = %.2f", output$z, output$p)
output$observed <- ifelse(output$category == dat$obs2[row_id], "Observed category", "Other")

p_softmax <- ggplot(output, aes(category, p, fill = observed)) +
  geom_col(width = 0.6) +
  geom_text(
    aes(label = label), vjust = -0.25, lineheight = 0.9,
    family = .insileco_family, size = 5, colour = insileco_colours[["dark-800"]]
  ) +
  annotate(
    "text", x = 0.5, y = 1.22, hjust = 0,
    label = "P(cat k) = exp(z_k) / sum of exp(z)",
    family = .insileco_family, size = 5.5, colour = insileco_colours[["dark-800"]]
  ) +
  facet_wrap(~ sprintf("Outputs: softmax for row %d (observed: %s)", row_id, dat$obs2[row_id])) +
  scale_fill_manual(
    values = c(
      "Observed category" = insileco_colours[["green-500"]],
      "Other" = insileco_colours[["dark-400"]]
    ),
    guide = "none"
  ) +
  scale_y_continuous(limits = c(0, 1.3), breaks = c(0, 0.5, 1)) +
  labs(x = NULL, y = "Probability") +
  theme_insileco_light(base_size = 18, grid = "y")

p_calc <- patchwork::wrap_plots(p_sigmoid, p_softmax, nrow = 1, widths = c(1.3, 1))

out <- here::here("slides", "fig", "neural_network_calculation.png")
ggsave(out, p_calc, width = 16, height = 6.75, dpi = 150, device = ragg::agg_png)
message("Figure saved to ", out)
