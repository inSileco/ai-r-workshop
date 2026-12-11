# The obs2 network and its two activation functions, side by side.
#
#   Left: the network of neural_network.R and neural_network_training.R
#         (6 inputs, 5 hidden neurons, 3 outputs), every connection drawn the
#         same, thin and black: the structure only, before any weight is known.
#         In figures 2 and 3, the connections the new panel is about are
#         drawn thicker.
#   Middle: the sigmoid, the activation of the hidden layer: it squeezes the
#         weighted sum z of a neuron between 0 and 1.
#   Right: the softmax, the activation of the output layer. It turns the three
#         output scores z1, z2, z3 into three probabilities that sum to 1.
#         Here z1 varies while z2 = 1 and z3 = 0: the three probabilities are
#         stacked, so they always fill the panel, and cat1 takes over as its
#         score rises.
#
# Run from anywhere inside the project: Rscript slides/scripts/neural_network_softmax.R
# Output: slides/fig/neural_network_softmax_1.png (network only),
#         slides/fig/neural_network_softmax_2.png (network and sigmoid),
#         slides/fig/neural_network_softmax_3.png (all three panels)

library(ggplot2)

# inSileco brand: themes, palettes, and Poppins.
withr::with_dir(
  here::here(),
  source(here::here("_extensions", "insileco", "insileco-ggplot2.R"))
)

col <- insileco_colours
vars_num <- paste0("var", 1:6)
noise_vars <- paste0("var", 1:3)  # obs2 is built from var4..var6 only
categories <- paste0("cat", 1:3)
n_hidden <- 5

# 1. The network ---------------------------------------------------------------

layer_nodes <- function(labels, x) {
  data.frame(label = labels, x = x, y = rev(seq_along(labels)) - (length(labels) + 1) / 2)
}
hidden <- paste0("h", seq_len(n_hidden))
nodes <- rbind(
  layer_nodes(vars_num, 0),
  layer_nodes(hidden, 1),
  layer_nodes(categories, 2)
)
nodes$fill <- ifelse(nodes$label %in% noise_vars, "Noise", "Other")
pos <- function(labels) nodes[match(labels, nodes$label), c("x", "y")]

links <- rbind(
  expand.grid(from = vars_num, to = hidden, stringsAsFactors = FALSE),
  expand.grid(from = hidden, to = categories, stringsAsFactors = FALSE)
)
# The two blocks of connections: into the hidden layer, into the output layer.
links$block <- ifelse(links$to %in% hidden, "hidden", "output")
links <- cbind(
  links,
  setNames(pos(links$from), c("x", "y")),
  setNames(pos(links$to), c("xend", "yend"))
)

# `highlight`: the block of connections drawn thicker ("hidden", "output"), or
# "none". The thick lines are drawn last, on top of the thin ones.
plot_network <- function(highlight = "none") {
  links$thick <- links$block == highlight
  ggplot() +
  geom_segment(
    data = links[order(links$thick), ],
    aes(x, y, xend = xend, yend = yend, linewidth = thick),
    colour = col[["dark-900"]]
  ) +
  scale_linewidth_manual(values = c("FALSE" = 0.4, "TRUE" = 1.2), guide = "none") +
  geom_point(
    data = nodes, aes(x, y, fill = fill),
    size = 13, shape = 21, stroke = 1.1, colour = col[["dark-800"]]
  ) +
  geom_text(
    data = nodes, aes(x, y, label = label),
    family = .insileco_family, size = 3.8, colour = col[["dark-800"]]
  ) +
  # phantom(): an invisible superscript, so that this title bar is as tall as
  # the sigmoid's, whose formula has one.
  facet_wrap(~"bold('Network · 6-5-3')*phantom(e^{-z})", labeller = label_parsed) +
  scale_fill_manual(
    values = c(Noise = col[["dark-200"]], Other = col[["light-200"]]),
    guide = "none"
  ) +
  scale_x_continuous(expand = expansion(add = 0.3)) +
  scale_y_continuous(expand = expansion(add = 0.6)) +
  labs(x = NULL, y = NULL) +
  theme_insileco_light(base_size = 18, grid = "") +
  theme(
    axis.text = element_blank(),
    axis.line = element_blank(),
    axis.line.x = element_blank(),
    axis.ticks = element_blank()
  )
}

# 2. The sigmoid ---------------------------------------------------------------

sig <- data.frame(z = seq(-6, 6, length.out = 300))
sig$h <- 1 / (1 + exp(-sig$z))

p_sig <- ggplot(sig, aes(z, h)) +
  geom_hline(yintercept = c(0, 1), colour = col[["dark-200"]], linewidth = 0.6) +
  geom_line(colour = col[["dark-800"]], linewidth = 1.6) +
  facet_wrap(~"bold(Sigmoid)*bold(':')~~h == 1 / (1 + e^{-z})", labeller = label_parsed) +
  scale_y_continuous(breaks = c(0, 0.5, 1)) +
  labs(x = "z (weighted sum of the inputs)", y = "h") +
  theme_insileco_light(base_size = 18, grid = "xy")

# 3. The softmax ---------------------------------------------------------------

softmax <- function(z) exp(z) / sum(exp(z))

z_others <- c(1, 0)  # z2 and z3, held fixed
z1 <- seq(-5, 6, length.out = 300)
probs <- t(vapply(z1, function(z) softmax(c(z, z_others)), numeric(3)))

soft <- data.frame(
  z1 = rep(z1, 3),
  category = factor(rep(categories, each = length(z1)), levels = rev(categories)),
  p = as.vector(probs)
)

# Labels in the middle of each band, at a chosen z1.
label_z1 <- c(cat1 = 3.3, cat2 = -3, cat3 = -3)
band_labels <- do.call(rbind, lapply(seq_along(categories), function(k) {
  i <- which.min(abs(z1 - label_z1[[k]]))
  # Stacked with cat1 at the bottom and cat3 on top.
  lower <- if (k > 1) sum(probs[i, seq_len(k - 1)]) else 0
  data.frame(
    z1 = z1[i], y = lower + probs[i, k] / 2,
    label = sprintf("P(%s)", categories[k])
  )
}))

p_soft <- ggplot(soft, aes(z1, p, fill = category)) +
  geom_area(colour = col[["light-100"]], linewidth = 0.6) +
  geom_text(
    data = band_labels, aes(z1, y, label = label), inherit.aes = FALSE,
    family = .insileco_family, fontface = "bold", size = 5.5, colour = col[["dark-800"]]
  ) +
  annotate(
    "label", x = 5.8, y = 0.06, hjust = 1, vjust = 0,
    label = "P(cat[k]) == frac(e^{z[k]}, e^{z[1]} + e^{z[2]} + e^{z[3]})",
    parse = TRUE, family = .insileco_family, size = 6,
    colour = col[["dark-800"]], fill = col[["light-100"]],
    linewidth = 0, label.padding = unit(0.6, "lines")
  ) +
  facet_wrap(~"bold('Softmax: probabilities that sum to 1')*phantom(e^{-z})", labeller = label_parsed) +
  scale_fill_manual(
    values = c(
      cat1 = col[["green-200"]],
      cat2 = col[["blue-500"]],
      cat3 = col[["yellow-500"]]
    ),
    guide = "none"
  ) +
  scale_x_continuous(expand = c(0, 0)) +
  scale_y_continuous(expand = c(0, 0), labels = scales::label_percent()) +
  labs(
    x = expression(paste(z[1], " (score of cat1), with ", z[2] == 1, " and ", z[3] == 0)),
    y = "Probability"
  ) +
  theme_insileco_light(base_size = 18, grid = "")

# Figure -----------------------------------------------------------------------
# Three figures, for three consecutive slides: figure k shows the first k
# panels. The panels that are not shown yet are blanked in the assembled
# layout, so the visible ones stay at exactly the same place from one figure
# to the next. The network highlights the connections the newest panel is
# about: those into the hidden layer with the sigmoid, those into the output
# layer with the softmax.

n_panels <- 3
highlights <- c("none", "hidden", "output")

for (k in seq_len(n_panels)) {
  out <- here::here("slides", "fig", sprintf("neural_network_softmax_%d.png", k))
  ragg::agg_png(out, width = 18, height = 6.75, units = "in", res = 150)
  p <- patchwork::wrap_plots(
    plot_network(highlights[k]), p_sig, p_soft,
    nrow = 1, widths = c(1, 0.9, 1.3)
  )
  g <- patchwork::patchworkGrob(p)
  # The grobs of panel j are named "...-j" in the layout.
  for (j in setdiff(seq_len(n_panels), seq_len(k))) {
    hidden <- grep(sprintf("-%d$", j), g$layout$name)
    g$grobs[hidden] <- rep(list(ggplot2::zeroGrob()), length(hidden))
  }
  grid::grid.draw(g)
  dev.off()
  message("Figure saved to ", out)
}
