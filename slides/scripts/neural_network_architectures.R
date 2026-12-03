# Two neural network architectures, drawn as diagrams (no data, no model).
#
#   1. Multi-layer perceptron (MLP): a feedforward network with an input layer,
#      two hidden layers and an output layer, every neuron connected to every
#      neuron of the next layer. Information flows one way, from left to right.
#      One hidden neuron and its incoming weights are highlighted, with the
#      computation it performs.
#   2. Recurrent neural network (RNN): the compact view (the hidden state loops
#      back on itself) and the same network unrolled over 4 time steps, reading
#      a sentence one word at a time and predicting the next word. The same
#      weights (U, W, V) are reused at every step.
#
# Run from anywhere inside the project:
#   Rscript slides/scripts/neural_network_architectures.R
# Output: slides/fig/mlp_architecture.png
#         slides/fig/rnn_architecture.png

library(ggplot2)

# inSileco brand: themes, palettes, and Poppins.
withr::with_dir(
  here::here(),
  source(here::here("_extensions", "insileco", "insileco-ggplot2.R"))
)

col <- insileco_colours
r <- 0.32  # radius of a neuron, in data units

# Shorten a segment by `r` at both ends, so arrows stop at the circles.
shorten <- function(e, r_from = r, r_to = r) {
  dx <- e$xend - e$x
  dy <- e$yend - e$y
  len <- sqrt(dx^2 + dy^2)
  e$x <- e$x + r_from * dx / len
  e$y <- e$y + r_from * dy / len
  e$xend <- e$xend - r_to * dx / len
  e$yend <- e$yend - r_to * dy / len
  e
}

theme_diagram <- function() {
  theme_insileco_light(base_size = 18, grid = "") +
    theme(
      axis.text = element_blank(),
      axis.title = element_blank(),
      axis.line = element_blank(),
      axis.line.x = element_blank(),
      axis.ticks = element_blank()
    )
}

arrow_head <- arrow(length = unit(0.12, "inches"), type = "closed")

save_fig <- function(p, file, width = 16, height = 6.75) {
  out <- here::here("slides", "fig", file)
  ggsave(out, p, width = width, height = height, dpi = 150, device = ragg::agg_png)
  message("Figure saved to ", out)
}

# 1. Multi-layer perceptron ----------------------------------------------------

layers <- data.frame(
  name = c("Input layer", "Hidden layer 1", "Hidden layer 2", "Output layer"),
  n = c(4, 5, 5, 3),
  x = c(0, 4, 8, 12)
)

mlp_nodes <- do.call(rbind, lapply(seq_len(nrow(layers)), function(l) {
  n <- layers$n[l]
  data.frame(
    layer = l,
    i = seq_len(n),
    x = layers$x[l],
    y = (n + 1) / 2 - seq_len(n)
  )
}))
mlp_nodes$id <- paste(mlp_nodes$layer, mlp_nodes$i)
mlp_nodes$label <- ""
mlp_nodes$label[mlp_nodes$layer == 1] <- paste0("x[", 1:4, "]")
mlp_nodes$label[mlp_nodes$layer == 4] <- paste0("y[", 1:3, "]")

# The highlighted neuron: second neuron of hidden layer 1.
focus <- "2 2"
mlp_nodes$role <- ifelse(
  mlp_nodes$id == focus, "focus",
  ifelse(mlp_nodes$layer %in% c(1, 4), "io", "hidden")
)

mlp_edges <- do.call(rbind, lapply(1:3, function(l) {
  from <- mlp_nodes[mlp_nodes$layer == l, ]
  to <- mlp_nodes[mlp_nodes$layer == l + 1, ]
  pairs <- expand.grid(f = seq_len(nrow(from)), t = seq_len(nrow(to)))
  data.frame(
    x = from$x[pairs$f], y = from$y[pairs$f],
    xend = to$x[pairs$t], yend = to$y[pairs$t],
    to_id = to$id[pairs$t]
  )
}))
mlp_edges$focus <- mlp_edges$to_id == focus
mlp_edges <- shorten(mlp_edges[order(mlp_edges$focus), ])

focus_node <- mlp_nodes[mlp_nodes$id == focus, ]
y_bottom <- min(mlp_nodes$y) - 0.9

p_mlp <- ggplot() +
  geom_segment(
    data = mlp_edges[!mlp_edges$focus, ],
    aes(x, y, xend = xend, yend = yend),
    colour = col[["dark-200"]], linewidth = 0.6
  ) +
  geom_segment(
    data = mlp_edges[mlp_edges$focus, ],
    aes(x, y, xend = xend, yend = yend),
    colour = col[["green-500"]], linewidth = 1.4, arrow = arrow_head
  ) +
  ggforce::geom_circle(
    data = mlp_nodes, aes(x0 = x, y0 = y, r = r, fill = role),
    colour = col[["dark-800"]], linewidth = 0.8
  ) +
  geom_text(
    data = mlp_nodes, aes(x, y, label = label), parse = TRUE,
    family = .insileco_family, size = 5.5, colour = col[["dark-800"]]
  ) +
  # The computation of the highlighted neuron.
  annotate(
    "label", x = focus_node$x + 2, y = max(mlp_nodes$y) + 0.75,
    label = "one neuron:  a = σ( Σ wᵢ xᵢ + b )",
    family = .insileco_family, size = 5.5, colour = col[["dark-800"]],
    fill = col[["green-200"]], linewidth = 0, label.padding = unit(0.5, "lines")
  ) +
  annotate(
    "segment", x = focus_node$x + 0.8, y = max(mlp_nodes$y) + 0.45,
    xend = focus_node$x + 0.2, yend = focus_node$y + r + 0.05,
    colour = col[["green-500"]], linewidth = 0.8
  ) +
  # Layer names and the direction of the flow.
  annotate(
    "text", x = layers$x, y = y_bottom, label = layers$name,
    family = .insileco_family, size = 5.5, colour = col[["dark-600"]]
  ) +
  annotate(
    "segment", x = 0, xend = 12, y = y_bottom - 0.6, yend = y_bottom - 0.6,
    colour = col[["dark-600"]], linewidth = 1, arrow = arrow_head
  ) +
  annotate(
    "text", x = 6, y = y_bottom - 0.95,
    label = "feedforward: information flows one way, from inputs to outputs",
    family = .insileco_family, size = 5, colour = col[["dark-600"]]
  ) +
  scale_fill_manual(
    values = c(
      io = col[["light-200"]],
      hidden = col[["light-100"]],
      focus = col[["green-200"]]
    ),
    guide = "none"
  ) +
  coord_fixed(clip = "off") +
  scale_x_continuous(expand = expansion(add = 1)) +
  theme_diagram()

save_fig(p_mlp, "mlp_architecture.png")

# 2. Recurrent neural network --------------------------------------------------

words_in <- c("The", "cat", "sat", "on")
words_out <- c("cat", "sat", "on", "the")
n_steps <- length(words_in)

y_x <- 0; y_h <- 2; y_y <- 4  # rows: inputs, hidden states, outputs

# Compact view, on the left.
x_fold <- 0
fold_nodes <- data.frame(
  x = x_fold, y = c(y_x, y_h, y_y),
  label = c("x[t]", "h[t]", "y[t]"),
  role = c("io", "hidden", "io")
)
fold_edges <- shorten(data.frame(
  x = x_fold, y = c(y_x, y_h), xend = x_fold, yend = c(y_h, y_y)
))
fold_weights <- data.frame(x = x_fold + 0.3, y = c(1, 3), label = c("U", "V"))

# Unrolled view, on the right.
x0 <- 4.6
dx <- 2.6
steps <- x0 + (seq_len(n_steps) - 1) * dx
unrolled_nodes <- rbind(
  data.frame(x = steps, y = y_x, label = paste0("x[", 1:n_steps, "]"), role = "io"),
  data.frame(x = steps, y = y_h, label = paste0("h[", 1:n_steps, "]"), role = "hidden"),
  data.frame(x = steps, y = y_y, label = paste0("y[", 1:n_steps, "]"), role = "io")
)
vertical <- shorten(rbind(
  data.frame(x = steps, y = y_x, xend = steps, yend = y_h),
  data.frame(x = steps, y = y_h, xend = steps, yend = y_y)
))
recurrent <- rbind(
  # h0, the initial state, enters the first step from the left.
  shorten(data.frame(x = x0 - 1.3, y = y_h, xend = x0, yend = y_h), r_from = 0.25),
  shorten(data.frame(
    x = steps[-n_steps], y = y_h, xend = steps[-1], yend = y_h
  ))
)
recurrent_labels <- data.frame(
  x = c(x0 - 0.65, (steps[-n_steps] + steps[-1]) / 2), y = y_h + 0.3, label = "W"
)
vertical_labels <- data.frame(
  x = rep(steps, 2) + 0.3, y = rep(c(1, 3), each = n_steps), label = rep(c("U", "V"), each = n_steps)
)

nodes_rnn <- rbind(fold_nodes, unrolled_nodes)

# Self-loop of the compact view: an arc on the right of h[t], clockwise from
# its top to its bottom.
loop_r <- 0.32
loop_centre <- x_fold + r + 0.12
angles <- seq(125, -125, length.out = 60) * pi / 180
loop <- data.frame(
  x = loop_centre + loop_r * cos(angles),
  y = y_h + loop_r * sin(angles)
)

p_rnn <- ggplot() +
  # Compact view: the hidden state feeds back into itself.
  geom_segment(
    data = fold_edges, aes(x, y, xend = xend, yend = yend),
    colour = col[["dark-600"]], linewidth = 1, arrow = arrow_head
  ) +
  geom_path(
    data = loop, aes(x, y),
    colour = col[["green-500"]], linewidth = 1.4, arrow = arrow_head
  ) +
  annotate(
    "text", x = max(loop$x) + 0.25, y = y_h, label = "W",
    family = .insileco_family, fontface = "bold", size = 5.5, colour = col[["green-500"]]
  ) +
  geom_text(
    data = fold_weights, aes(x, y, label = label),
    family = .insileco_family, size = 5, colour = col[["dark-600"]], hjust = 0
  ) +
  annotate(
    "text", x = x_fold, y = y_y + 1.05, label = "Compact",
    family = .insileco_family, fontface = "bold", size = 5.5, colour = col[["dark-800"]]
  ) +
  annotate(
    "text", x = x_fold + 1.75, y = y_h, label = "=",
    family = .insileco_family, size = 10, colour = col[["dark-600"]]
  ) +
  # Unrolled view.
  geom_segment(
    data = vertical, aes(x, y, xend = xend, yend = yend),
    colour = col[["dark-600"]], linewidth = 1, arrow = arrow_head
  ) +
  geom_segment(
    data = recurrent, aes(x, y, xend = xend, yend = yend),
    colour = col[["green-500"]], linewidth = 1.4, arrow = arrow_head
  ) +
  geom_text(
    data = recurrent_labels, aes(x, y, label = label),
    family = .insileco_family, fontface = "bold", size = 5, colour = col[["green-500"]]
  ) +
  geom_text(
    data = vertical_labels, aes(x, y, label = label),
    family = .insileco_family, size = 5, colour = col[["dark-600"]], hjust = 0
  ) +
  annotate(
    "text", x = x0 - 1.45, y = y_h, label = "h[0]", parse = TRUE,
    family = .insileco_family, size = 5.5, colour = col[["dark-600"]], hjust = 1
  ) +
  annotate(
    "text", x = mean(steps), y = y_y + 1.05,
    label = "Unrolled over time: the same weights U, W, V at every step",
    family = .insileco_family, fontface = "bold", size = 5.5, colour = col[["dark-800"]]
  ) +
  # Nodes.
  ggforce::geom_circle(
    data = nodes_rnn, aes(x0 = x, y0 = y, r = r, fill = role),
    colour = col[["dark-800"]], linewidth = 0.8
  ) +
  geom_text(
    data = nodes_rnn, aes(x, y, label = label), parse = TRUE,
    family = .insileco_family, size = 5.5, colour = col[["dark-800"]]
  ) +
  # The example: read a sentence one word at a time, predict the next word.
  annotate(
    "text", x = steps, y = y_x - 0.65, label = paste0("“", words_in, "”"),
    family = .insileco_family, size = 5, colour = col[["dark-600"]]
  ) +
  annotate(
    "text", x = steps, y = y_y + 0.6, label = paste0("“", words_out, "”"),
    family = .insileco_family, size = 5, colour = col[["dark-600"]]
  ) +
  annotate(
    "text", x = x0 - 1.45, y = y_x - 0.65, label = "word read:", hjust = 1,
    family = .insileco_family, size = 4.5, colour = col[["dark-400"]]
  ) +
  annotate(
    "text", x = x0 - 1.45, y = y_y + 0.6, label = "next word:", hjust = 1,
    family = .insileco_family, size = 4.5, colour = col[["dark-400"]]
  ) +
  scale_fill_manual(
    values = c(io = col[["light-200"]], hidden = col[["green-200"]]),
    guide = "none"
  ) +
  coord_fixed(clip = "off") +
  scale_x_continuous(expand = expansion(add = 0.8)) +
  scale_y_continuous(expand = expansion(add = 0.4)) +
  theme_diagram()

save_fig(p_rnn, "rnn_architecture.png")
