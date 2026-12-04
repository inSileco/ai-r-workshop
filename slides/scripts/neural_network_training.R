# How a neural network learns: the weights of the obs2 network (6 inputs,
# 5 hidden neurons, 3 outputs, as in neural_network.R) at three moments of its
# training, drawn side by side.
#
# nnet fits all 100 rows at once (BFGS), so it has no batches. Here the same
# network is trained by hand, in base R, with mini-batch gradient descent:
#   - the weights start at random values (uniform on [-0.7, 0.7], as in nnet);
#   - the rows are shuffled and cut into batches of 10;
#   - for each batch: forward pass (sigmoid, then softmax), cross-entropy loss,
#     backward pass (backpropagation), and every weight moves a small step
#     against its gradient;
#   - 200 passes over the data (epochs), i.e. 2,000 batches.
# Snapshots after batches 1, 50 and 2,000, with the loss and the accuracy of
# the network on all 100 rows at that moment.
#
# Run from anywhere inside the project: Rscript slides/scripts/neural_network_training.R
# Output: slides/fig/neural_network_training_1.png (first snapshot only),
#         slides/fig/neural_network_training_2.png (first two),
#         slides/fig/neural_network_training_3.png (all three)

library(ggplot2)

# inSileco brand: themes, palettes, and Poppins.
withr::with_dir(
  here::here(),
  source(here::here("_extensions", "insileco", "insileco-ggplot2.R"))
)

# Simulated data: dat, true_vars2, n_num.
source(here::here("slides", "scripts", "basic_regression_data.R"))

vars_num <- paste0("var", seq_len(n_num))
X <- as.matrix(dat[vars_num])
Y <- model.matrix(~ obs2 - 1, dat)  # one column per category, 1 for the observed one
colnames(Y) <- levels(dat$obs2)

n_hidden <- 5
batch_size <- 10
n_epochs <- 200
learning_rate <- 0.5
decay <- 0.01      # weight decay, as in neural_network.R
snapshots <- c(1, 50, n_epochs * nrow(X) / batch_size)

# Network ----------------------------------------------------------------------

sigmoid <- function(z) 1 / (1 + exp(-z))
softmax <- function(z) {
  e <- exp(z - apply(z, 1, max))
  e / rowSums(e)
}

forward <- function(net, X) {
  H <- sigmoid(sweep(X %*% net$W1, 2, net$b1, "+"))
  P <- softmax(sweep(H %*% net$W2, 2, net$b2, "+"))
  list(H = H, P = P)
}

# Mean cross-entropy and accuracy on all the rows.
evaluate <- function(net) {
  P <- forward(net, X)$P
  c(
    loss = -mean(log(rowSums(P * Y))),
    accuracy = mean(max.col(P) == max.col(Y))
  )
}

# One step of gradient descent on the rows of one batch.
step <- function(net, Xb, Yb) {
  fw <- forward(net, Xb)
  m <- nrow(Xb)
  d2 <- (fw$P - Yb) / m                       # gradient at the outputs
  d1 <- (d2 %*% t(net$W2)) * fw$H * (1 - fw$H) # backpropagated to the hidden layer
  pen <- decay / nrow(X)
  net$W2 <- net$W2 - learning_rate * (t(fw$H) %*% d2 + pen * net$W2)
  net$b2 <- net$b2 - learning_rate * colSums(d2)
  net$W1 <- net$W1 - learning_rate * (t(Xb) %*% d1 + pen * net$W1)
  net$b1 <- net$b1 - learning_rate * colSums(d1)
  net
}

# Training ---------------------------------------------------------------------

set.seed(123)
init <- function(nr, nc) matrix(runif(nr * nc, -0.7, 0.7), nr, nc)
net <- list(
  W1 = init(n_num, n_hidden), b1 = runif(n_hidden, -0.7, 0.7),
  W2 = init(n_hidden, ncol(Y)), b2 = runif(ncol(Y), -0.7, 0.7)
)

saved <- list()
batch <- 0
for (epoch in seq_len(n_epochs)) {
  order_rows <- sample(nrow(X))
  for (start in seq(1, nrow(X), by = batch_size)) {
    rows <- order_rows[start:(start + batch_size - 1)]
    net <- step(net, X[rows, , drop = FALSE], Y[rows, , drop = FALSE])
    batch <- batch + 1
    if (batch %in% snapshots) {
      saved[[as.character(batch)]] <- list(net = net, perf = evaluate(net))
      cat(sprintf(
        "Batch %4d (epoch %3d): loss %.3f, accuracy %.0f%%\n",
        batch, epoch, saved[[as.character(batch)]]$perf[["loss"]],
        100 * saved[[as.character(batch)]]$perf[["accuracy"]]
      ))
    }
  }
}

# Network drawings -------------------------------------------------------------

layer_nodes <- function(labels, x) {
  data.frame(label = labels, x = x, y = rev(seq_along(labels)) - (length(labels) + 1) / 2)
}
nodes <- rbind(
  layer_nodes(vars_num, 0),
  layer_nodes(paste0("h", seq_len(n_hidden)), 1),
  layer_nodes(levels(dat$obs2), 2)
)
nodes$fill <- ifelse(nodes$label %in% setdiff(vars_num, true_vars2), "Noise", "Other")
pos <- function(labels) nodes[match(labels, nodes$label), c("x", "y")]

panel_label <- function(b, perf) {
  sprintf(
    "After batch %s · loss %.2f · accuracy %.0f%%",
    format(b, big.mark = ","), perf[["loss"]], 100 * perf[["accuracy"]]
  )
}

edges <- do.call(rbind, lapply(names(saved), function(b) {
  s <- saved[[b]]
  e <- rbind(
    data.frame(
      from = rep(vars_num, n_hidden),
      to = rep(paste0("h", seq_len(n_hidden)), each = n_num),
      weight = as.vector(s$net$W1)
    ),
    data.frame(
      from = rep(paste0("h", seq_len(n_hidden)), ncol(Y)),
      to = rep(levels(dat$obs2), each = n_hidden),
      weight = as.vector(s$net$W2)
    )
  )
  cbind(
    panel = panel_label(as.numeric(b), s$perf),
    e,
    setNames(pos(e$from), c("x", "y")),
    setNames(pos(e$to), c("xend", "yend"))
  )
}))
panels <- unique(edges$panel)
edges$panel <- factor(edges$panel, levels = panels)
edges$sign <- ifelse(edges$weight > 0, "Positive", "Negative")
edges <- edges[order(abs(edges$weight)), ]  # largest weights drawn on top

nodes_all <- merge(nodes, data.frame(panel = factor(panels, levels = panels)))

# One drawing per snapshot, on shared scales, so that the growth of the
# weights shows from one panel to the next.
# With `visible = FALSE` everything is drawn transparent: the panel keeps its
# exact size and place, so the figures line up when shown one after the other.
plot_snapshot <- function(panel, visible = TRUE) {
  ink <- if (visible) insileco_colours[["dark-800"]] else "transparent"
  ggplot() +
    geom_segment(
      data = edges[edges$panel == panel, ],
      aes(x, y, xend = xend, yend = yend, linewidth = abs(weight), colour = sign),
      alpha = if (visible) 0.8 else 0
    ) +
    geom_point(
      data = nodes_all[nodes_all$panel == panel, ], aes(x, y, fill = fill),
      size = 13, shape = 21, stroke = 1.1, colour = ink,
      alpha = if (visible) 1 else 0
    ) +
    geom_text(
      data = nodes_all[nodes_all$panel == panel, ], aes(x, y, label = label),
      family = .insileco_family, size = 3.8, colour = ink
    ) +
    facet_wrap(~panel) +
    scale_colour_manual(
      values = c(
        Positive = insileco_colours[["green-500"]],
        Negative = insileco_colours[["dark-800"]]
      ),
      limits = c("Negative", "Positive"),
      name = "Weight"
    ) +
    scale_fill_manual(
      values = c(
        Noise = insileco_colours[["dark-200"]],
        Other = insileco_colours[["light-200"]]
      ),
      guide = "none"
    ) +
    scale_linewidth(
      range = c(0.1, 4), limits = c(0, max(abs(edges$weight))),
      breaks = c(1, 3, 5), name = "Size of the weight",
      guide = guide_legend(nrow = 1)
    ) +
    scale_x_continuous(limits = c(0, 2), expand = expansion(add = 0.3)) +
    scale_y_continuous(limits = range(nodes$y), expand = expansion(add = 0.6)) +
    labs(x = NULL, y = NULL) +
    theme_insileco_light(base_size = 18, grid = "") +
    theme(
      axis.text = element_blank(),
      axis.line = element_blank(),
      axis.line.x = element_blank(),
      axis.ticks = element_blank()
    ) +
    if (!visible) {
      list(
        guides(colour = "none", linewidth = "none"),
        theme(
          strip.background = element_blank(),
          strip.text = element_text(colour = "transparent")
        )
      )
    }
}

# Figure k shows the first k snapshots; the others are drawn invisible.
for (k in seq_along(panels)) {
  shown <- lapply(seq_along(panels), function(j) plot_snapshot(panels[j], visible = j <= k))
  p <- patchwork::wrap_plots(shown, nrow = 1) +
    patchwork::plot_layout(guides = "collect") &
    theme(legend.position = "top", legend.justification = "left")
  out <- here::here("slides", "fig", sprintf("neural_network_training_%d.png", k))
  ggsave(out, p, width = 18, height = 6.75, dpi = 150, device = ragg::agg_png)
  message("Figure saved to ", out)
}
