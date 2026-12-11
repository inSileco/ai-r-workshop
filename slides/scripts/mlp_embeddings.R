# Multi-layer perceptron with three hidden layers, and where embeddings come from.
#
# Same drawing as the MLP in neural_network_architectures.R (day 1), with one
# more hidden layer. The last hidden layer is highlighted: its values, a vector
# whose length is the layer's dimension, are what people extract as an
# embedding. The output layer, specific to the training task, is dropped.
# Step 2 adds an arrow from the embedding to what it is reused for.
#
# Run from anywhere inside the project:
#   Rscript slides/scripts/mlp_embeddings.R
# Output: slides/fig/mlp_embeddings_1.png  (step 1: the network)
#         slides/fig/mlp_embeddings_2.png  (step 2: + what embeddings are used for)

library(ggplot2)

# inSileco brand: themes, palettes, and Poppins.
withr::with_dir(
  here::here(),
  source(here::here("_extensions", "insileco", "insileco-ggplot2.R"))
)

col <- insileco_colours
r <- 0.32  # radius of a neuron, in data units

# Shorten a segment by `r` at both ends, so lines stop at the circles.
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

# Layers -----------------------------------------------------------------------

layers <- data.frame(
  name = c("Input layer", "Hidden layer 1", "Hidden layer 2", "Hidden layer 3",
           "Output layer"),
  n = c(4, 5, 5, 5, 3),
  x = c(0, 4, 8, 12, 16)
)
emb_layer <- 4  # the last hidden layer

nodes <- do.call(rbind, lapply(seq_len(nrow(layers)), function(l) {
  n <- layers$n[l]
  data.frame(
    layer = l,
    i = seq_len(n),
    x = layers$x[l],
    y = (n + 1) / 2 - seq_len(n)
  )
}))
nodes$label <- ""
nodes$label[nodes$layer == 1] <- paste0("x[", 1:4, "]")
nodes$label[nodes$layer == emb_layer] <- paste0("e[", 1:5, "]")
nodes$label[nodes$layer == 5] <- paste0("y[", 1:3, "]")
nodes$role <- ifelse(
  nodes$layer == emb_layer, "embedding",
  ifelse(nodes$layer %in% c(1, 5), "io", "hidden")
)

edges <- do.call(rbind, lapply(seq_len(nrow(layers) - 1), function(l) {
  from <- nodes[nodes$layer == l, ]
  to <- nodes[nodes$layer == l + 1, ]
  pairs <- expand.grid(f = seq_len(nrow(from)), t = seq_len(nrow(to)))
  data.frame(
    x = from$x[pairs$f], y = from$y[pairs$f],
    xend = to$x[pairs$t], yend = to$y[pairs$t],
    head = l == emb_layer  # connections to the output layer
  )
}))
edges <- shorten(edges)

# Annotation positions -----------------------------------------------------------

x_emb <- layers$x[emb_layer]
x_out <- layers$x[5]
y_top <- max(nodes$y)
y_low <- min(nodes$y)
y_bottom <- y_low - 0.9
x_use <- 18.4      # left edge of the "what for" box (step 2)
y_arrow <- y_low - 0.3  # the reuse arrow passes under the output layer

# Plot -------------------------------------------------------------------------

p <- ggplot() +
  geom_segment(
    data = edges[!edges$head, ],
    aes(x, y, xend = xend, yend = yend),
    colour = col[["dark-200"]], linewidth = 0.6
  ) +
  # The task-specific head: dropped when extracting embeddings.
  geom_segment(
    data = edges[edges$head, ],
    aes(x, y, xend = xend, yend = yend),
    colour = col[["dark-200"]], linewidth = 0.5, linetype = "22"
  ) +
  # The embedding layer, framed.
  annotate(
    "rect", xmin = x_emb - 0.65, xmax = x_emb + 0.65,
    ymin = y_low - 0.6, ymax = y_top + 0.6,
    fill = NA, colour = col[["green-500"]], linewidth = 1.2, linetype = "solid"
  ) +
  ggforce::geom_circle(
    data = nodes[nodes$layer != 5, ], aes(x0 = x, y0 = y, r = r, fill = role),
    colour = col[["dark-800"]], linewidth = 0.8
  ) +
  ggforce::geom_circle(
    data = nodes[nodes$layer == 5, ], aes(x0 = x, y0 = y, r = r, fill = role),
    colour = col[["dark-400"]], linewidth = 0.8, linetype = "22"
  ) +
  geom_text(
    data = nodes, aes(x, y, label = label), parse = TRUE,
    family = .insileco_family, size = 5.5,
    colour = ifelse(nodes$layer == 5, col[["dark-400"]], col[["dark-800"]])
  ) +
  # What the embedding is.
  annotate(
    "label", x = x_emb - 3.2, y = y_top + 1.45,
    label = "embedding = the values of the last hidden layer\na vector of 5 numbers: its dimension is the layer's size",
    family = .insileco_family, size = 5, colour = col[["dark-800"]],
    fill = col[["green-200"]], linewidth = 0, lineheight = 1.1,
    label.padding = unit(0.5, "lines")
  ) +
  annotate(
    "segment", x = x_emb - 0.4, y = y_top + 1.0,
    xend = x_emb - 0.15, yend = y_top + 0.62,
    colour = col[["green-500"]], linewidth = 0.8
  ) +
  # The output layer is task specific.
  annotate(
    "text", x = x_out, y = y_top + 1.1,
    label = "dropped:\nspecific to the training task",
    family = .insileco_family, size = 4.5, colour = col[["dark-400"]],
    lineheight = 1
  ) +
  # Layer names and the direction of the flow.
  annotate(
    "text", x = layers$x, y = y_bottom, label = layers$name,
    family = .insileco_family, size = 5.5,
    colour = ifelse(seq_len(nrow(layers)) == emb_layer,
                    col[["green-500"]], col[["dark-600"]]),
    fontface = ifelse(seq_len(nrow(layers)) == emb_layer, "bold", "plain")
  ) +
  annotate(
    "segment", x = 0, xend = x_out, y = y_bottom - 0.6, yend = y_bottom - 0.6,
    colour = col[["dark-600"]], linewidth = 1, arrow = arrow_head
  ) +
  annotate(
    "text", x = x_out / 2, y = y_bottom - 0.95,
    label = "feedforward: information flows one way, from inputs to outputs",
    family = .insileco_family, size = 5, colour = col[["dark-600"]]
  ) +
  scale_fill_manual(
    values = c(
      io = col[["light-200"]],
      hidden = col[["light-100"]],
      embedding = col[["green-200"]]
    ),
    guide = "none"
  ) +
  # Reserve room on the right, so both steps have the same layout.
  annotate("blank", x = x_use + 6, y = 0) +
  coord_fixed(clip = "off") +
  scale_x_continuous(expand = expansion(add = c(1, 0.3))) +
  scale_y_continuous(expand = expansion(add = c(0.3, 0.6))) +
  theme_diagram()

# Step 2: the embedding, reused for other tasks.
p_uses <- p +
  annotate(
    "segment", x = x_emb + 0.65, xend = x_use - 0.2,
    y = y_arrow, yend = y_arrow,
    colour = col[["green-500"]], linewidth = 1.6, arrow = arrow_head
  ) +
  annotate(
    "text", x = (x_emb + 0.65 + x_use) / 2 + 0.4, y = y_arrow + 0.3,
    label = "reuse the embedding", family = .insileco_family,
    size = 4.5, colour = col[["green-500"]], fontface = "bold"
  ) +
  annotate(
    "label", x = x_use, y = y_arrow, hjust = 0, vjust = 0.5,
    label = paste(
      "What for?",
      "- land-cover classification",
      "- search optimization",
      "- data restructuring",
      "- clustering, similarity, ...",
      sep = "\n"
    ),
    family = .insileco_family, size = 5, colour = col[["dark-800"]],
    fill = col[["green-200"]], linewidth = 0, lineheight = 1.25,
    label.padding = unit(0.7, "lines")
  )

save_fig <- function(plot, file) {
  out <- here::here("slides", "fig", file)
  dir.create(dirname(out), showWarnings = FALSE)
  ggsave(out, plot, width = 16, height = 6.75, dpi = 150, device = ragg::agg_png)
  message("Figure saved to ", out)
}
save_fig(p, "mlp_embeddings_1.png")
save_fig(p_uses, "mlp_embeddings_2.png")
