# Neural network architectures, drawn as diagrams (no data, no model).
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
#   3. Deep network: a convolutional neural network (CNN) reading an image of
#      a handwritten "3", from pixels to edges, motifs, parts and the digit.
#   4. One convolution layer, step by step, on the same "3": two 3 x 3 filters,
#      the feature maps they produce, ReLU, and 2 x 2 max pooling.
#   5. Transformer (decoder-only, as in LLMs): the stack of layers reading the
#      RNN's sentence, and the (illustrative) attention weights of one head.
#
# Run from anywhere inside the project:
#   Rscript slides/scripts/neural_network_architectures.R
# Output: slides/fig/mlp_architecture.png
#         slides/fig/mlp_parameters.png
#         slides/fig/neural_network_parameters.png
#         slides/fig/deep_network_architecture.png
#         slides/fig/cnn_convolution.png
#         slides/fig/transformer_architecture.png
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

# 1b. Number of parameters of an MLP ---------------------------------------------
# One weight per connection (n inputs x n outputs between two layers) and one
# bias per neuron after the input layer. Drawn for the MLP above (4-5-5-3) and
# for the network fitted on obs2 in neural_network.R (6-5-3, 53 parameters).
#
# `n`: neurons per layer; `names`: layer names; `labels`: one vector of
# plotmath labels per layer; `r`: radius of a neuron.

plot_mlp_parameters <- function(n, names, labels, r = 0.32, label_size = 5.5) {
  n_layers <- length(n)
  xs <- (seq_len(n_layers) - 1) * 4
  nodes <- do.call(rbind, lapply(seq_len(n_layers), function(l) {
    data.frame(
      layer = l,
      x = xs[l],
      y = (n[l] + 1) / 2 - seq_len(n[l]),
      label = labels[[l]]
    )
  }))
  edges <- do.call(rbind, lapply(seq_len(n_layers - 1), function(l) {
    from <- nodes[nodes$layer == l, ]
    to <- nodes[nodes$layer == l + 1, ]
    pairs <- expand.grid(f = seq_len(nrow(from)), t = seq_len(nrow(to)))
    data.frame(
      x = from$x[pairs$f], y = from$y[pairs$f],
      xend = to$x[pairs$t], yend = to$y[pairs$t],
      block = l
    )
  }))
  edges <- shorten(edges, r, r)

  n_weights <- n[-n_layers] * n[-1]
  n_biases <- n[-1]

  block_line <- c(col[["green-500"]], col[["dark-600"]], col[["blue-500"]])
  block_fill <- c(col[["green-200"]], col[["dark-200"]], col[["blue-500"]])
  blocks <- data.frame(
    x = (xs[-n_layers] + xs[-1]) / 2,
    y = max(nodes$y) + 0.85,
    label = sprintf("%d × %d = %d weights", n[-n_layers], n[-1], n_weights)
  )
  layer_labels <- data.frame(
    x = xs,
    name = names,
    detail = c(
      sprintf("%d inputs, no parameter", n[1]),
      sprintf("%d neurons: %d biases", n_biases, n_biases)
    )
  )
  y_names <- min(nodes$y) - 0.9

  ggplot() +
    geom_segment(
      data = edges,
      aes(x, y, xend = xend, yend = yend, colour = factor(block)),
      linewidth = 0.7
    ) +
    ggforce::geom_circle(
      data = nodes,
      aes(x0 = x, y0 = y, r = r, fill = ifelse(layer == 1, "input", "bias")),
      colour = col[["dark-800"]], linewidth = 0.8
    ) +
    geom_text(
      data = nodes, aes(x, y, label = label), parse = TRUE,
      family = .insileco_family, size = label_size, colour = col[["dark-800"]]
    ) +
    # Weights between two layers.
    geom_label(
      data = blocks, aes(x, y, label = label),
      fill = block_fill[seq_len(n_layers - 1)], family = .insileco_family,
      size = 5.5, colour = col[["dark-800"]], linewidth = 0,
      label.padding = unit(0.5, "lines")
    ) +
    # Layer names, and the biases of each layer.
    geom_text(
      data = layer_labels, aes(x, y_names, label = name),
      family = .insileco_family, size = 5.5, colour = col[["dark-600"]]
    ) +
    geom_text(
      data = layer_labels, aes(x, y_names - 0.5, label = detail),
      family = .insileco_family, size = 5, colour = col[["dark-800"]]
    ) +
    # The total.
    annotate(
      "label", x = mean(range(xs)), y = y_names - 1.5,
      label = sprintf(
        "(%s) weights + (%s) biases = %d + %d = %d parameters",
        paste(n_weights, collapse = " + "), paste(n_biases, collapse = " + "),
        sum(n_weights), sum(n_biases), sum(n_weights) + sum(n_biases)
      ),
      family = .insileco_family, size = 6, fontface = "bold",
      colour = col[["dark-800"]], fill = col[["light-200"]], linewidth = 0,
      label.padding = unit(0.6, "lines")
    ) +
    scale_colour_manual(
      values = block_line[seq_len(n_layers - 1)], guide = "none"
    ) +
    scale_fill_manual(
      values = c(input = col[["light-200"]], bias = col[["light-100"]]),
      guide = "none"
    ) +
    coord_fixed(clip = "off") +
    scale_x_continuous(expand = expansion(add = 3)) +
    theme_diagram()
}

# The MLP above: neurons after the input layer are marked b, for their bias.
p_mlp_params <- plot_mlp_parameters(
  n = layers$n,
  names = layers$name,
  labels = list(
    paste0("x[", 1:4, "]"), rep("italic(b)", 5), rep("italic(b)", 5),
    rep("italic(b)", 3)
  )
)
save_fig(p_mlp_params, "mlp_parameters.png")

# The network fitted on obs2 (neural_network.R), with the same node names.
p_nn_params <- plot_mlp_parameters(
  n = c(6, 5, 3),
  names = c("Input", "Hidden", "Output"),
  labels = list(paste0("var", 1:6), paste0("h", 1:5), paste0("cat", 1:3)),
  r = 0.4, label_size = 4.5
)
save_fig(p_nn_params, "neural_network_parameters.png")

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

# 3. Deep network: a convolutional neural network ------------------------------
#
# A convolutional neural network (CNN) reading a 10 x 10 image of a handwritten
# "3": three convolution layers (fewer pixels, more feature maps at each step),
# a dense layer, and 10 outputs, one per digit. The first feature map is the
# real convolution of the image with a vertical-edge filter (Sobel); the 3 x 3
# window shows the filter sliding over the image, one output pixel per position.
# Output: slides/fig/deep_network_architecture.png

digit <- c(
  "..........",
  "..######..",
  ".......##.",
  ".......##.",
  "...#####..",
  ".......##.",
  ".......##.",
  ".......##.",
  "..######..",
  ".........."
)
img <- do.call(rbind, lapply(strsplit(digit, ""), function(r) as.numeric(r == "#")))
n_px <- nrow(img)

# Convolution with zero padding, so the feature map keeps the image size.
sobel_x <- matrix(c(-1, 0, 1, -2, 0, 2, -1, 0, 1), 3, byrow = TRUE)
padded <- matrix(0, n_px + 2, n_px + 2)
padded[2:(n_px + 1), 2:(n_px + 1)] <- img
edges <- outer(seq_len(n_px), seq_len(n_px), Vectorize(function(i, j) {
  sum(padded[i:(i + 2), j:(j + 2)] * sobel_x)
}))
edges <- abs(edges) / max(abs(edges))

# A grid of tiles: cell (row, col) of an n x n matrix drawn in a square of side
# `size` whose bottom-left corner is (x0, y0); row 1 at the top.
tiles <- function(m, x0, y0, size) {
  n <- nrow(m)
  s <- size / n
  g <- expand.grid(row = seq_len(n), col = seq_len(n))
  g$xmin <- x0 + (g$col - 1) * s
  g$xmax <- g$xmin + s
  g$ymax <- y0 + size - (g$row - 1) * s
  g$ymin <- g$ymax - s
  g$value <- m[cbind(g$row, g$col)]
  g
}

ramp <- grDevices::colorRampPalette(c(col[["light-100"]], col[["dark-800"]]))(101)

# Input image.
in_size <- 3
in_x0 <- 0
in_y0 <- -in_size / 2
input_tiles <- tiles(img, in_x0, in_y0, in_size)
input_tiles$fill <- ramp[1 + round(100 * input_tiles$value)]

# Stack of `n` feature maps of side `size`, each one shifted up-right by `off`;
# the front map (k = 0) is drawn last.
stack <- function(x0, size, n, off) {
  y0 <- -size / 2 - (n - 1) * off / 2
  k <- rev(seq_len(n) - 1)
  data.frame(
    k = k,
    xmin = x0 + k * off, xmax = x0 + k * off + size,
    ymin = y0 + k * off, ymax = y0 + k * off + size
  )
}

blocks <- list(
  conv1 = list(x0 = 4.3, size = 2.6, n = 4, off = 0.22),
  conv2 = list(x0 = 8.6, size = 1.6, n = 8, off = 0.16),
  conv3 = list(x0 = 12.3, size = 0.9, n = 12, off = 0.1)
)
maps <- do.call(rbind, lapply(names(blocks), function(b) {
  s <- do.call(stack, blocks[[b]])
  cbind(block = b, s)
}))
block_right <- sapply(blocks, function(b) b$x0 + b$size + (b$n - 1) * b$off)

# Front map of layer 1: the edge response of the image.
front1 <- maps[maps$block == "conv1" & maps$k == 0, ]
edge_tiles <- tiles(edges, front1$xmin, front1$ymin, blocks$conv1$size)
edge_tiles$fill <- ramp[1 + round(100 * edge_tiles$value)]

# The 3 x 3 window on the input and the pixel it produces in the front map.
win <- list(row = 2:4, col = 7:9)
s_in <- in_size / n_px
win_rect <- data.frame(
  xmin = in_x0 + (min(win$col) - 1) * s_in, xmax = in_x0 + max(win$col) * s_in,
  ymax = in_y0 + in_size - (min(win$row) - 1) * s_in,
  ymin = in_y0 + in_size - max(win$row) * s_in
)
target <- edge_tiles[edge_tiles$row == 3 & edge_tiles$col == 8, ]
win_lines <- data.frame(
  x = win_rect$xmax, y = c(win_rect$ymax, win_rect$ymin),
  xend = (target$xmin + target$xmax) / 2, yend = (target$ymin + target$ymax) / 2
)

# Dense layer and outputs.
x_dense <- 15.4
x_out <- 17.4
r_small <- 0.17
dense <- data.frame(x = x_dense, y = seq(1.25, -1.25, length.out = 6))
outs <- data.frame(x = x_out, y = seq(2.25, -2.25, length.out = 10), label = 0:9)
outs$role <- ifelse(outs$label == 3, "focus", "io")
dense_in <- data.frame(
  x = block_right[["conv3"]], y = 0, xend = dense$x - r_small, yend = dense$y
)
dense_out <- expand.grid(d = seq_len(nrow(dense)), o = seq_len(nrow(outs)))
dense_out <- data.frame(
  x = dense$x[dense_out$d] + r_small, y = dense$y[dense_out$d],
  xend = outs$x[dense_out$o] - r_small, yend = outs$y[dense_out$o]
)

# Arrows between blocks.
gaps <- data.frame(
  x = c(in_x0 + in_size, block_right[["conv1"]], block_right[["conv2"]]) + 0.15,
  xend = c(blocks$conv1$x0, blocks$conv2$x0, blocks$conv3$x0) - 0.15,
  y = -2.1, yend = -2.1
)

# Labels under each block.
y_lab <- -2.75
block_labels <- data.frame(
  x = c(
    in_x0 + in_size / 2,
    sapply(blocks, function(b) b$x0 + (b$size + (b$n - 1) * b$off) / 2),
    x_dense, x_out
  ),
  title = c("Input", "Layer 1", "Layer 2", "Layer 3", "Layer 4", "Output"),
  detail = c(
    "10 × 10 pixels", "4 maps · edges", "8 maps · motifs", "12 maps · parts",
    "dense", "10 digits"
  )
)

p_deep <- ggplot() +
  # Input image and the sliding window.
  geom_rect(
    data = input_tiles, aes(xmin = xmin, xmax = xmax, ymin = ymin, ymax = ymax, fill = fill),
    colour = col[["dark-200"]], linewidth = 0.2
  ) +
  # Feature maps, back to front.
  geom_rect(
    data = maps, aes(xmin = xmin, xmax = xmax, ymin = ymin, ymax = ymax),
    fill = col[["light-200"]], colour = col[["dark-600"]], linewidth = 0.4
  ) +
  geom_rect(
    data = edge_tiles, aes(xmin = xmin, xmax = xmax, ymin = ymin, ymax = ymax, fill = fill),
    colour = NA
  ) +
  geom_rect(
    data = front1, aes(xmin = xmin, xmax = xmax, ymin = ymin, ymax = ymax),
    fill = NA, colour = col[["dark-600"]], linewidth = 0.4
  ) +
  geom_segment(
    data = win_lines, aes(x, y, xend = xend, yend = yend),
    colour = col[["green-500"]], linewidth = 0.8
  ) +
  geom_rect(
    data = win_rect, aes(xmin = xmin, xmax = xmax, ymin = ymin, ymax = ymax),
    fill = NA, colour = col[["green-500"]], linewidth = 1.4
  ) +
  geom_rect(
    data = target, aes(xmin = xmin, xmax = xmax, ymin = ymin, ymax = ymax),
    fill = NA, colour = col[["green-500"]], linewidth = 1.2
  ) +
  annotate(
    "label", x = (win_rect$xmax + front1$xmin) / 2 + 0.3, y = 2.35,
    label = "a 3 × 3 filter slides over the image",
    family = .insileco_family, size = 4.5, colour = col[["dark-800"]],
    fill = col[["green-200"]], linewidth = 0, label.padding = unit(0.35, "lines")
  ) +
  # Dense layer and outputs.
  geom_segment(
    data = dense_in, aes(x, y, xend = xend, yend = yend),
    colour = col[["dark-200"]], linewidth = 0.5
  ) +
  geom_segment(
    data = dense_out, aes(x, y, xend = xend, yend = yend),
    colour = col[["dark-200"]], linewidth = 0.3
  ) +
  ggforce::geom_circle(
    data = dense, aes(x0 = x, y0 = y, r = r_small),
    fill = col[["light-100"]], colour = col[["dark-800"]], linewidth = 0.6
  ) +
  ggforce::geom_circle(
    data = outs, aes(x0 = x, y0 = y, r = r_small, fill = I(ifelse(role == "focus", col[["green-200"]], col[["light-200"]]))),
    colour = col[["dark-800"]], linewidth = 0.6
  ) +
  geom_text(
    data = outs, aes(x + 0.35, y, label = label), hjust = 0,
    family = .insileco_family, size = 4.5, colour = col[["dark-800"]]
  ) +
  annotate(
    "text", x = x_out + 0.75, y = outs$y[outs$label == 3], label = "“3”", hjust = 0,
    family = .insileco_family, fontface = "bold", size = 4.5, colour = col[["green-500"]]
  ) +
  # Flow and labels.
  geom_segment(
    data = gaps, aes(x, y, xend = xend, yend = yend),
    colour = col[["dark-600"]], linewidth = 0.8, arrow = arrow_head
  ) +
  geom_text(
    data = block_labels, aes(x, y_lab, label = title),
    family = .insileco_family, fontface = "bold", size = 5, colour = col[["dark-800"]]
  ) +
  geom_text(
    data = block_labels, aes(x, y_lab - 0.42, label = detail),
    family = .insileco_family, size = 4.5, colour = col[["dark-600"]]
  ) +
  annotate(
    "segment", x = 0, xend = x_out + 1.4, y = y_lab - 0.95, yend = y_lab - 0.95,
    colour = col[["dark-600"]], linewidth = 1, arrow = arrow_head
  ) +
  annotate(
    "text", x = (x_out + 1.4) / 2, y = y_lab - 1.3,
    label = "each layer combines the features of the previous one: from pixels to edges, motifs, parts, then the digit",
    family = .insileco_family, size = 5, colour = col[["dark-600"]]
  ) +
  scale_fill_identity() +
  coord_fixed(clip = "off") +
  scale_x_continuous(expand = expansion(add = 0.4)) +
  scale_y_continuous(expand = expansion(add = 0.3)) +
  theme_diagram()

save_fig(p_deep, "deep_network_architecture.png")

# 4. One convolution layer, step by step ---------------------------------------
#
# The same image of a "3" (section 3) through one convolution layer with two
# 3 x 3 filters (Sobel: vertical edges, horizontal edges). For each filter:
#   convolution: the filter slides over the image; at each position, the sum of
#                pixel x weight gives one pixel of the feature map;
#   ReLU:        negative values set to 0, max(0, x);
#   max pooling: each 2 x 2 block replaced by its maximum, halving the size.
# All maps are computed, not drawn by hand. The worked calculation at the
# bottom is the one of the green window.
# Output: slides/fig/cnn_convolution.png

sobel_y <- t(sobel_x)
filters <- list(vertical = sobel_x, horizontal = sobel_y)

convolve <- function(m, f) {
  p <- matrix(0, nrow(m) + 2, ncol(m) + 2)
  p[2:(nrow(m) + 1), 2:(ncol(m) + 1)] <- m
  outer(seq_len(nrow(m)), seq_len(ncol(m)), Vectorize(function(i, j) {
    sum(p[i:(i + 2), j:(j + 2)] * f)
  }))
}
max_pool <- function(m) {
  n <- nrow(m) / 2
  outer(seq_len(n), seq_len(n), Vectorize(function(i, j) {
    max(m[(2 * i - 1):(2 * i), (2 * j - 1):(2 * j)])
  }))
}

conv_maps <- lapply(filters, convolve, m = img)
relu_maps <- lapply(conv_maps, function(m) pmax(m, 0))
pool_maps <- lapply(relu_maps, max_pool)
v_max <- max(abs(unlist(conv_maps)))

# Colours: diverging for signed values (negative dark, positive green),
# sequential for the positive values after ReLU.
diverging <- grDevices::colorRampPalette(unname(insileco_palettes$light$diverging))(201)
signed_fill <- function(v) diverging[101 + round(100 * v / v_max)]
positive <- grDevices::colorRampPalette(c(col[["light-100"]], col[["green-500"]]))(101)
positive_fill <- function(v) positive[1 + round(100 * v / v_max)]

# Layout: one row per filter; columns from left to right.
row_y <- c(vertical = 1.7, horizontal = -1.7)
map_size <- 2.6
x_in <- 0; in_size <- 3.2
x_filter <- 4.6; f_size <- 1.2
x_conv <- 7.0
x_relu <- 10.8
x_pool <- 14.6; pool_size <- map_size / 2

input_tiles <- tiles(img, x_in, -in_size / 2, in_size)
input_tiles$fill <- ifelse(input_tiles$value == 1, col[["dark-800"]], col[["light-100"]])

grids <- do.call(rbind, lapply(names(filters), function(f) {
  y <- row_y[[f]]
  ft <- tiles(filters[[f]], x_filter, y - f_size / 2, f_size)
  ft$fill <- diverging[101 + 50 * ft$value]
  ct <- tiles(conv_maps[[f]], x_conv, y - map_size / 2, map_size)
  ct$fill <- signed_fill(ct$value)
  rt <- tiles(relu_maps[[f]], x_relu, y - map_size / 2, map_size)
  rt$fill <- positive_fill(rt$value)
  pt <- tiles(pool_maps[[f]], x_pool, y - pool_size / 2, pool_size)
  pt$fill <- positive_fill(pt$value)
  rbind(
    cbind(filter = f, step = "filter", ft),
    cbind(filter = f, step = "conv", ct),
    cbind(filter = f, step = "relu", rt),
    cbind(filter = f, step = "pool", pt)
  )
}))
weights_text <- grids[grids$step == "filter", ]
weights_text$label <- sub("-", "−", format(weights_text$value))
weights_text$text_colour <- ifelse(abs(weights_text$value) == 2, col[["light-100"]], col[["dark-800"]])

# Outline of every grid.
frame_of <- function(x0, y0, size) data.frame(xmin = x0, xmax = x0 + size, ymin = y0, ymax = y0 + size)
frames <- do.call(rbind, c(
  list(frame_of(x_in, -in_size / 2, in_size)),
  lapply(names(filters), function(f) {
    y <- row_y[[f]]
    rbind(
      frame_of(x_filter, y - f_size / 2, f_size),
      frame_of(x_conv, y - map_size / 2, map_size),
      frame_of(x_relu, y - map_size / 2, map_size),
      frame_of(x_pool, y - pool_size / 2, pool_size)
    )
  })
))

# The green window, the vertical filter, and the pixel they produce.
win <- list(row = 2:4, col = 7:9)
s_in <- in_size / n_px
win_rect <- data.frame(
  xmin = x_in + (min(win$col) - 1) * s_in, xmax = x_in + max(win$col) * s_in,
  ymax = in_size / 2 - (min(win$row) - 1) * s_in,
  ymin = in_size / 2 - max(win$row) * s_in
)
out_cell <- grids[grids$filter == "vertical" & grids$step == "conv" &
                    grids$row == 3 & grids$col == 8, ]
highlight <- rbind(
  win_rect,
  frame_of(x_filter, row_y[["vertical"]] - f_size / 2, f_size),
  out_cell[, c("xmin", "xmax", "ymin", "ymax")]
)

patch <- img[win$row, win$col]
terms <- sprintf("%d×%s", as.integer(t(patch)), sub("-", "−", t(sobel_x)))
terms <- ifelse(grepl("−", terms), sub("×(.*)$", "×(\\1)", terms), terms)
calc_label <- sprintf(
  "Green window × vertical filter:  %s = %s",
  paste(terms, collapse = " + "), sub("-", "−", sum(patch * sobel_x))
)
stopifnot(sum(patch * sobel_x) == out_cell$value)

# Arrows between columns, for both rows.
arrows_df <- do.call(rbind, lapply(names(filters), function(f) {
  y <- row_y[[f]]
  data.frame(
    x = c(x_in + in_size, x_filter + f_size, x_conv + map_size, x_relu + map_size) + 0.15,
    xend = c(x_filter, x_conv, x_relu, x_pool) - 0.15,
    y = c(0.6 * y / abs(y) * 0.9, y, y, y), yend = y
  )
}))

col_titles <- data.frame(
  x = c(x_in + in_size / 2, x_filter + f_size / 2, x_conv + map_size / 2,
        x_relu + map_size / 2, x_pool + pool_size / 2),
  title = c("Input", "Filters", "Convolution", "ReLU", "Max pooling"),
  detail = c("10 × 10 pixels", "3 × 3 weights", "10 × 10 map", "max(0, x)", "max of each 2 × 2 block")
)
y_title <- max(row_y) + map_size / 2 + 0.85
filter_names <- data.frame(
  x = x_filter + f_size / 2, y = row_y - f_size / 2 - 0.35,
  label = c("vertical edges", "horizontal edges")
)

p_cnn <- ggplot() +
  geom_rect(
    data = input_tiles, aes(xmin = xmin, xmax = xmax, ymin = ymin, ymax = ymax, fill = fill),
    colour = col[["dark-200"]], linewidth = 0.2
  ) +
  geom_rect(
    data = grids, aes(xmin = xmin, xmax = xmax, ymin = ymin, ymax = ymax, fill = fill),
    colour = col[["light-100"]], linewidth = 0.2
  ) +
  geom_text(
    data = weights_text, aes((xmin + xmax) / 2, (ymin + ymax) / 2, label = label, colour = text_colour),
    family = .insileco_family, size = 4.5
  ) +
  geom_rect(
    data = frames, aes(xmin = xmin, xmax = xmax, ymin = ymin, ymax = ymax),
    fill = NA, colour = col[["dark-600"]], linewidth = 0.4
  ) +
  geom_segment(
    data = arrows_df, aes(x, y, xend = xend, yend = yend),
    colour = col[["dark-600"]], linewidth = 0.8, arrow = arrow_head
  ) +
  geom_rect(
    data = highlight, aes(xmin = xmin, xmax = xmax, ymin = ymin, ymax = ymax),
    fill = NA, colour = col[["green-500"]], linewidth = 1.4
  ) +
  geom_text(
    data = filter_names, aes(x, y, label = label),
    family = .insileco_family, size = 4.5, colour = col[["dark-600"]]
  ) +
  geom_text(
    data = col_titles, aes(x, y_title, label = title),
    family = .insileco_family, fontface = "bold", size = 5, colour = col[["dark-800"]]
  ) +
  geom_text(
    data = col_titles, aes(x, y_title - 0.42, label = detail),
    family = .insileco_family, size = 4.5, colour = col[["dark-600"]]
  ) +
  annotate(
    "label", x = (x_in + x_pool + pool_size) / 2, y = min(row_y) - map_size / 2 - 0.65,
    label = calc_label,
    family = .insileco_family, size = 4.5, colour = col[["dark-800"]],
    fill = col[["green-200"]], linewidth = 0, label.padding = unit(0.45, "lines")
  ) +
  scale_fill_identity() +
  scale_colour_identity() +
  coord_fixed(clip = "off") +
  scale_x_continuous(expand = expansion(add = 0.3)) +
  scale_y_continuous(expand = expansion(add = 0.3)) +
  theme_diagram()

save_fig(p_cnn, "cnn_convolution.png")

# 5. Transformer ----------------------------------------------------------------
#
# A decoder-only transformer (the GPT family, the basis of LLMs) reading the
# same sentence as the RNN, "The cat sat on", and predicting the next word at
# every position, all positions at once.
#   Left:  the stack, from bottom to top: tokens, embedding + position, then N
#          identical layers (masked multi-head self-attention, feed-forward
#          network, each with a residual connection and a normalisation),
#          then a linear layer + softmax giving the next word.
#   Right: the attention weights of one head: each word (row) spreads its
#          attention over itself and the words before it (each row sums to 1);
#          the words after it are masked. The weights are illustrative, not
#          those of a trained model.
# Output: slides/fig/transformer_architecture.png

words <- c("The", "cat", "sat", "on")
next_words <- c("cat", "sat", "on", "the")
n_w <- length(words)

# Left: the stack. Boxes span the width of the 4 tokens.
tok_x <- seq(0.6, 4.2, length.out = n_w)
tok_w <- 0.95
stack_x <- c(0, 4.8)

box <- function(y, h, label, fill, bold = FALSE) {
  data.frame(
    xmin = stack_x[1], xmax = stack_x[2], ymin = y - h / 2, ymax = y + h / 2,
    y = y, label = label, fill = fill, bold = bold
  )
}
y_tok <- 0; y_emb <- 1.2; y_att <- 2.6; y_an1 <- 3.45; y_ffn <- 4.3; y_an2 <- 5.15
y_out <- 6.45; y_next <- 7.55
boxes <- rbind(
  box(y_emb, 0.6, "Embedding + position", col[["light-200"]]),
  box(y_att, 0.75, "Masked multi-head self-attention", col[["green-200"]], TRUE),
  box(y_an1, 0.4, "Add & normalise", col[["light-100"]]),
  box(y_ffn, 0.75, "Feed-forward network (MLP)", col[["light-200"]], TRUE),
  box(y_an2, 0.4, "Add & normalise", col[["light-100"]]),
  box(y_out, 0.6, "Linear + softmax", col[["light-200"]])
)
layer_frame <- data.frame(
  xmin = stack_x[1] - 0.25, xmax = stack_x[2] + 0.25,
  ymin = y_att - 0.6, ymax = y_an2 + 0.4
)

tokens <- rbind(
  data.frame(x = tok_x, y = y_tok, label = paste0("“", words, "”"), role = "in"),
  data.frame(x = tok_x, y = y_next, label = paste0("“", next_words, "”"), role = "out")
)
tokens$role[tokens$role == "out" & tokens$x == max(tok_x)] <- "focus"

# Vertical flow: token arrows into the stack, and between boxes.
flow <- rbind(
  data.frame(x = tok_x, y = y_tok + 0.3, xend = tok_x, yend = y_emb - 0.32),
  data.frame(x = tok_x, y = y_out + 0.32, xend = tok_x, yend = y_next - 0.3)
)
between <- data.frame(
  y = c(y_emb + 0.3, y_att + 0.375, y_an1 + 0.2, y_ffn + 0.375, y_an2 + 0.2),
  yend = c(y_att - 0.375, y_an1 - 0.2, y_ffn - 0.375, y_an2 - 0.2, y_out - 0.3)
)
between$x <- between$xend <- mean(stack_x)
between$yend <- between$yend - 0.02

# Residual connections: around attention and around the feed-forward network,
# drawn on the left of the stack.
x_res <- stack_x[1] - 0.12
residual <- rbind(
  data.frame(group = 1, x = c(mean(stack_x), x_res, x_res, stack_x[1]),
             y = c(y_att - 0.5, y_att - 0.5, y_an1, y_an1)),
  data.frame(group = 2, x = c(mean(stack_x), x_res, x_res, stack_x[1]),
             y = c(y_ffn - 0.5, y_ffn - 0.5, y_an2, y_an2))
)

# Right: the attention weights of one head (illustrative).
att <- matrix(NA_real_, n_w, n_w, dimnames = list(words, words))
att[1, 1] <- 1
att[2, 1:2] <- c(0.6, 0.4)
att[3, 1:3] <- c(0.2, 0.5, 0.3)
att[4, 1:4] <- c(0.1, 0.45, 0.3, 0.15)
stopifnot(all(abs(rowSums(att, na.rm = TRUE) - 1) < 1e-9))

m_x0 <- 8.6; m_cell <- 0.95
m_y_top <- 5.6
att_df <- expand.grid(row = seq_len(n_w), col = seq_len(n_w))
att_df$value <- att[cbind(att_df$row, att_df$col)]
att_df$xmin <- m_x0 + (att_df$col - 1) * m_cell
att_df$xmax <- att_df$xmin + m_cell
att_df$ymax <- m_y_top - (att_df$row - 1) * m_cell
att_df$ymin <- att_df$ymax - m_cell
att_ramp <- grDevices::colorRampPalette(c(col[["light-100"]], col[["green-500"]]))(101)
att_df$fill <- ifelse(is.na(att_df$value), col[["dark-200"]], att_ramp[1 + round(100 * att_df$value)])
att_df$label <- ifelse(is.na(att_df$value), "masked", sprintf("%.2f", att_df$value))
att_df$text_size <- ifelse(is.na(att_df$value), 3.6, 4.8)
att_df$text_colour <- ifelse(is.na(att_df$value), col[["dark-600"]], col[["dark-800"]])

focus_row <- data.frame(
  xmin = m_x0, xmax = m_x0 + n_w * m_cell,
  ymin = m_y_top - n_w * m_cell, ymax = m_y_top - (n_w - 1) * m_cell
)
m_mid_x <- m_x0 + n_w * m_cell / 2
m_bottom <- m_y_top - n_w * m_cell

p_tr <- ggplot() +
  # Stack.
  geom_rect(
    data = layer_frame, aes(xmin = xmin, xmax = xmax, ymin = ymin, ymax = ymax),
    fill = NA, colour = col[["dark-400"]], linewidth = 0.8, linetype = 2
  ) +
  annotate(
    "text", x = layer_frame$xmax + 0.2, y = (layer_frame$ymin + layer_frame$ymax) / 2,
    label = "× N layers", hjust = 0,
    family = .insileco_family, fontface = "bold", size = 5, colour = col[["dark-600"]]
  ) +
  geom_segment(
    data = rbind(flow, between), aes(x, y, xend = xend, yend = yend),
    colour = col[["dark-600"]], linewidth = 0.8, arrow = arrow(length = unit(0.09, "inches"), type = "closed")
  ) +
  geom_path(
    data = residual, aes(x, y, group = group),
    colour = col[["dark-400"]], linewidth = 0.8,
    arrow = arrow(length = unit(0.09, "inches"), type = "closed")
  ) +
  geom_rect(
    data = boxes, aes(xmin = xmin, xmax = xmax, ymin = ymin, ymax = ymax, fill = fill),
    colour = col[["dark-800"]], linewidth = 0.6
  ) +
  geom_text(
    data = boxes, aes((xmin + xmax) / 2, y, label = label, fontface = ifelse(bold, "bold", "plain")),
    family = .insileco_family, size = 4.8, colour = col[["dark-800"]]
  ) +
  geom_label(
    data = tokens, aes(x, y, label = label, fill = I(ifelse(role == "focus", col[["green-200"]], col[["light-100"]]))),
    family = .insileco_family, size = 4.8, colour = col[["dark-800"]],
    linewidth = 0.4, label.padding = unit(0.35, "lines")
  ) +
  annotate(
    "text", x = stack_x[1] - 0.35, y = c(y_tok, y_next), hjust = 1,
    label = c("words read", "next word"),
    family = .insileco_family, size = 4.5, colour = col[["dark-400"]]
  ) +
  annotate(
    "text", x = layer_frame$xmin - 0.15, y = (y_att + y_an1) / 2, hjust = 1,
    label = "residual\nconnections", lineheight = 0.9,
    family = .insileco_family, size = 4, colour = col[["dark-400"]]
  ) +
  # Link from the attention box to the matrix.
  annotate(
    "segment", x = layer_frame$xmax + 0.05, y = y_att,
    xend = m_x0 - 1.0, yend = m_bottom + 0.5,
    colour = col[["green-500"]], linewidth = 0.8, linetype = 2
  ) +
  # Attention matrix.
  geom_rect(
    data = att_df, aes(xmin = xmin, xmax = xmax, ymin = ymin, ymax = ymax, fill = fill),
    colour = col[["light-100"]], linewidth = 1
  ) +
  geom_text(
    data = att_df, aes((xmin + xmax) / 2, (ymin + ymax) / 2, label = label,
                       size = I(text_size), colour = text_colour),
    family = .insileco_family
  ) +
  geom_rect(
    data = focus_row, aes(xmin = xmin, xmax = xmax, ymin = ymin, ymax = ymax),
    fill = NA, colour = col[["green-500"]], linewidth = 1.4
  ) +
  annotate(
    "text", x = m_x0 - 0.15, y = m_y_top - (seq_len(n_w) - 0.5) * m_cell, hjust = 1,
    label = paste0("“", words, "”"),
    family = .insileco_family, size = 4.8, colour = col[["dark-800"]]
  ) +
  annotate(
    "text", x = m_x0 + (seq_len(n_w) - 0.5) * m_cell, y = m_y_top + 0.3,
    label = paste0("“", words, "”"),
    family = .insileco_family, size = 4.8, colour = col[["dark-800"]]
  ) +
  annotate(
    "text", x = m_mid_x, y = m_y_top + 0.85, label = "looks at",
    family = .insileco_family, size = 4.5, colour = col[["dark-400"]]
  ) +
  annotate(
    "text", x = m_x0 - 1.35, y = m_y_top - n_w * m_cell / 2, label = "word read", angle = 90,
    family = .insileco_family, size = 4.5, colour = col[["dark-400"]]
  ) +
  annotate(
    "text", x = m_mid_x, y = m_y_top + 1.55,
    label = "Attention of one head (illustrative)",
    family = .insileco_family, fontface = "bold", size = 5.5, colour = col[["dark-800"]]
  ) +
  annotate(
    "text", x = m_mid_x, y = m_bottom - 0.55,
    label = "each row sums to 1; the words after are masked",
    family = .insileco_family, size = 4.5, colour = col[["dark-600"]]
  ) +
  annotate(
    "text", x = m_mid_x, y = m_bottom - 1.35, parse = TRUE,
    label = "Attention(Q, K, V) == softmax(frac(Q * K^T, sqrt(d))) * V",
    family = .insileco_family, size = 5.5, colour = col[["dark-800"]]
  ) +
  scale_fill_identity() +
  scale_colour_identity() +
  coord_fixed(clip = "off") +
  scale_x_continuous(expand = expansion(add = c(1.8, 0.6))) +
  scale_y_continuous(expand = expansion(add = 0.4)) +
  theme_diagram()

save_fig(p_tr, "transformer_architecture.png", height = 7)
