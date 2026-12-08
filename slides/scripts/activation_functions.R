# Activation functions: the non-linear function a neuron applies to its
# weighted sum z = b + sum(w * x). One panel per function, with its formula
# and where it is typically used:
#   - step: the original perceptron (0 or 1);
#   - sigmoid: squeezes z between 0 and 1 (the hidden neurons of nnet, as in
#     neural_network.R);
#   - tanh: same S shape, between -1 and 1 (classic RNNs);
#   - ReLU: max(0, z), the default in CNNs and most deep networks;
#   - leaky ReLU: a small slope below 0 (here 0.1, often 0.01), so a neuron is
#     never completely "off";
#   - GELU: a smooth ReLU, z times the normal CDF, used in transformers.
# Without them, a stack of layers would collapse into one weighted sum: a
# linear model.
#
# Run from anywhere inside the project: Rscript slides/scripts/activation_functions.R
# Output: slides/fig/activation_functions.png

library(ggplot2)

# inSileco brand: themes, palettes, and Poppins.
withr::with_dir(
  here::here(),
  source(here::here("_extensions", "insileco", "insileco-ggplot2.R"))
)

col <- insileco_colours

# Functions --------------------------------------------------------------------

z <- seq(-4, 4, length.out = 801)

fns <- list(
  "Step" = function(z) as.numeric(z >= 0),
  "Sigmoid" = function(z) 1 / (1 + exp(-z)),
  "Tanh" = function(z) tanh(z),
  "ReLU" = function(z) pmax(0, z),
  "Leaky ReLU" = function(z) pmax(0.1 * z, z),
  "GELU" = function(z) z * pnorm(z)
)

# Formulas (plotmath) and typical uses.
info <- data.frame(
  fn = names(fns),
  formula = c(
    "f(z) == bgroup('{', atop(1 ~~ 'if' ~ z >= 0, 0 ~~ 'if' ~ z < 0), '')",
    "f(z) == frac(1, 1 + e^{-z})",
    "f(z) == frac(e^z - e^{-z}, e^z + e^{-z})",
    "f(z) == 'max' * group('(', list(0, z), ')')",
    "f(z) == 'max' * group('(', list(0.1 * z, z), ')')",
    "f(z) == z %.% Phi(z)"
  ),
  use = c(
    "Perceptron (1958)",
    "Our nnet (hidden neurons)",
    "Recurrent networks",
    "CNNs, most deep networks",
    "Variant of ReLU",
    "Transformers (GPT, BERT)"
  )
)
info$fn <- factor(info$fn, levels = names(fns))
info$ours <- info$fn == "Sigmoid"

curves <- do.call(rbind, lapply(names(fns), function(f) {
  y <- fns[[f]](z)
  # Break the line at the jump of the step function.
  segment <- if (f == "Step") as.integer(z >= 0) else 0L
  data.frame(fn = f, z = z, y = y, segment = segment)
}))
curves$fn <- factor(curves$fn, levels = names(fns))
curves$ours <- curves$fn == "Sigmoid"

# Step function: closed dot at (0, 1), open dot at (0, 0).
step_dots <- data.frame(
  fn = factor("Step", levels = names(fns)),
  z = c(0, 0), y = c(1, 0), filled = c(TRUE, FALSE)
)

# Figure -----------------------------------------------------------------------

p <- ggplot(curves, aes(z, y)) +
  geom_hline(yintercept = 0, colour = col[["dark-200"]]) +
  geom_vline(xintercept = 0, colour = col[["dark-200"]]) +
  geom_line(
    aes(group = segment, colour = ours),
    linewidth = 1.6, lineend = "round"
  ) +
  geom_point(
    data = step_dots, aes(fill = filled),
    shape = 21, size = 3.2, stroke = 1.4, colour = col[["dark-800"]]
  ) +
  geom_text(
    data = info, aes(x = -Inf, y = Inf, label = formula),
    parse = TRUE, hjust = -0.06, vjust = 1.25,
    family = .insileco_family, size = 5, colour = col[["dark-800"]]
  ) +
  geom_text(
    data = info, aes(x = Inf, y = -Inf, label = use, colour = ours),
    hjust = 1.05, vjust = -0.8,
    family = .insileco_family, size = 4.4, fontface = "bold"
  ) +
  facet_wrap(~fn, nrow = 2, scales = "free_y") +
  scale_colour_manual(
    values = c(`TRUE` = col[["green-500"]], `FALSE` = col[["dark-800"]]),
    guide = "none"
  ) +
  scale_fill_manual(
    values = c(`TRUE` = col[["dark-800"]], `FALSE` = col[["light-100"]]),
    guide = "none"
  ) +
  scale_x_continuous(breaks = c(-4, -2, 0, 2, 4)) +
  scale_y_continuous(expand = expansion(mult = c(0.35, 0.55))) +
  labs(x = "Weighted sum z", y = "Neuron output f(z)") +
  theme_insileco_light(base_size = 18) +
  theme(panel.spacing.x = unit(1.5, "lines"))

out <- here::here("slides", "fig", "activation_functions.png")
ggsave(out, p, width = 16, height = 6.75, dpi = 150, device = ragg::agg_png)
message("Figure saved to ", out)
