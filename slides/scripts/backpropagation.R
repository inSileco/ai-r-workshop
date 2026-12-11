# How a neural network learns: backpropagation and gradient descent, on the
# obs2 network (6 inputs, 5 hidden neurons, 3 outputs).
#
#   Left: backpropagation. The forward pass runs the inputs through the
#         network to the probabilities; the error at the outputs (P - y) is
#         sent back, layer by layer (chain rule), so that every weight gets
#         its gradient: how much the loss changes when that weight changes.
#   Right: gradient descent, for the one weight highlighted on the left
#         (var6 to h1), the 52 others held at their trained values. The loss
#         is drawn as a function of that weight; starting from a poor value,
#         each step moves the weight against its gradient,
#         w <- w - learning rate * dL/dw: big steps where the slope is steep,
#         small ones near the bottom.
#
# The trained weights are those of neural_network_training.R (same data, same
# seed, same mini-batch training), retrained here so that the script stands
# alone.
#
# Run from anywhere inside the project: Rscript slides/scripts/backpropagation.R
# Output: slides/fig/backpropagation.png

library(ggplot2)

# inSileco brand: themes, palettes, and Poppins.
withr::with_dir(
  here::here(),
  source(here::here("_extensions", "insileco", "insileco-ggplot2.R"))
)

# Simulated data: dat, true_vars2, n_num.
source(here::here("slides", "scripts", "basic_regression_data.R"))

col <- insileco_colours
vars_num <- paste0("var", seq_len(n_num))
X <- as.matrix(dat[vars_num])
Y <- model.matrix(~ obs2 - 1, dat)  # one column per category, 1 for the observed one
colnames(Y) <- levels(dat$obs2)
n_hidden <- 5

# Network (as in neural_network_training.R) ------------------------------------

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

# Mean cross-entropy on the rows of X.
loss <- function(net, X, Y) -mean(log(rowSums(forward(net, X)$P * Y)))

# Backpropagation: the gradient of the loss for every weight.
gradients <- function(net, X, Y) {
  fw <- forward(net, X)
  d2 <- (fw$P - Y) / nrow(X)                    # error at the outputs
  d1 <- (d2 %*% t(net$W2)) * fw$H * (1 - fw$H)  # sent back to the hidden layer
  list(W2 = t(fw$H) %*% d2, b2 = colSums(d2), W1 = t(X) %*% d1, b1 = colSums(d1))
}

# Training: mini-batches of 10 rows, 200 epochs, learning rate 0.5, decay 0.01.
set.seed(123)
init <- function(nr, nc) matrix(runif(nr * nc, -0.7, 0.7), nr, nc)
net <- list(
  W1 = init(n_num, n_hidden), b1 = runif(n_hidden, -0.7, 0.7),
  W2 = init(n_hidden, ncol(Y)), b2 = runif(ncol(Y), -0.7, 0.7)
)
for (epoch in 1:200) {
  order_rows <- sample(nrow(X))
  for (start in seq(1, nrow(X), by = 10)) {
    rows <- order_rows[start:(start + 9)]
    g <- gradients(net, X[rows, , drop = FALSE], Y[rows, , drop = FALSE])
    for (w in names(g)) {
      pen <- if (w %in% c("W1", "W2")) 0.01 / nrow(X) * net[[w]] else 0
      net[[w]] <- net[[w]] - 0.5 * (g[[w]] + pen)
    }
  }
}

# 1. Backpropagation on the network --------------------------------------------

# The weight followed on the right: var6 -> h1, the largest of the network.
w_from <- "var6"
w_to <- "h1"

layer_nodes <- function(labels, x) {
  data.frame(label = labels, x = x, y = rev(seq_along(labels)) - (length(labels) + 1) / 2)
}
hidden <- paste0("h", seq_len(n_hidden))
nodes <- rbind(
  layer_nodes(vars_num, 0),
  layer_nodes(hidden, 1),
  layer_nodes(colnames(Y), 2)
)
nodes$fill <- ifelse(nodes$label %in% setdiff(vars_num, true_vars2), "Noise", "Other")
pos <- function(labels) nodes[match(labels, nodes$label), c("x", "y")]

links <- rbind(
  expand.grid(from = vars_num, to = hidden, stringsAsFactors = FALSE),
  expand.grid(from = hidden, to = colnames(Y), stringsAsFactors = FALSE)
)
links <- cbind(
  links,
  setNames(pos(links$from), c("x", "y")),
  setNames(pos(links$to), c("xend", "yend"))
)
links$followed <- links$from == w_from & links$to == w_to

top <- max(nodes$y) + 0.95
bottom <- min(nodes$y) - 0.95
passes <- data.frame(
  x = c(-0.1, 2.1), xend = c(2.1, -0.1), y = c(top, bottom), yend = c(top, bottom),
  colour = c("forward", "backward")
)
pass_labels <- data.frame(
  x = 1, y = c(top, bottom) + c(0.42, -0.42),
  label = c(
    "1. Forward: from the inputs to the probabilities",
    "3. Backward: from the error to the gradient of every weight"
  ),
  colour = c("forward", "backward")
)

p_net <- ggplot() +
  geom_segment(
    data = links[!links$followed, ], aes(x, y, xend = xend, yend = yend),
    colour = col[["dark-200"]], linewidth = 0.5
  ) +
  geom_segment(
    data = links[links$followed, ], aes(x, y, xend = xend, yend = yend),
    colour = col[["yellow-500"]], linewidth = 2.6
  ) +
  geom_point(
    data = nodes, aes(x, y, fill = fill),
    size = 13, shape = 21, stroke = 1.1, colour = col[["dark-800"]]
  ) +
  geom_text(
    data = nodes, aes(x, y, label = label),
    family = .insileco_family, size = 3.8, colour = col[["dark-800"]]
  ) +
  geom_segment(
    data = passes, aes(x, y, xend = xend, yend = yend, colour = colour),
    linewidth = 1.6, arrow = arrow(length = unit(0.35, "cm"), type = "closed")
  ) +
  geom_text(
    data = pass_labels, aes(x, y, label = label, colour = colour),
    family = .insileco_family, fontface = "bold", size = 5
  ) +
  annotate(
    "text", x = 2.3, y = 0, label = "2. Error\nP − y",
    hjust = 0, family = .insileco_family, fontface = "bold", size = 5,
    colour = col[["dark-800"]], lineheight = 0.9
  ) +
  facet_wrap(~"Backpropagation: forward, then backward") +
  scale_colour_manual(
    values = c(forward = col[["dark-800"]], backward = col[["green-500"]]),
    guide = "none"
  ) +
  scale_fill_manual(
    values = c(Noise = col[["dark-200"]], Other = col[["light-200"]]),
    guide = "none"
  ) +
  scale_x_continuous(limits = c(-0.25, 2.75)) +
  scale_y_continuous(limits = c(bottom - 0.7, top + 0.7)) +
  labs(x = NULL, y = NULL) +
  theme_insileco_light(base_size = 18, grid = "") +
  theme(
    axis.text = element_blank(),
    axis.line = element_blank(),
    axis.line.x = element_blank(),
    axis.ticks = element_blank()
  )

# 2. Gradient descent on the followed weight -----------------------------------

i <- match(w_from, vars_num)
j <- match(w_to, hidden)
with_weight <- function(v) {
  n2 <- net
  n2$W1[i, j] <- v
  n2
}

# The loss as a function of this one weight (on the 100 rows).
curve <- data.frame(w = seq(-11, 3.5, length.out = 400))
curve$loss <- vapply(curve$w, function(v) loss(with_weight(v), X, Y), numeric(1))

# Gradient descent from a poor starting value; the gradient comes from
# backpropagation.
learning_rate <- 12
path <- data.frame(w = 2.5)
for (s in 1:8) {
  w_now <- path$w[s]
  g <- gradients(with_weight(w_now), X, Y)$W1[i, j]
  path[s + 1, "w"] <- w_now - learning_rate * g
}
path$loss <- vapply(path$w, function(v) loss(with_weight(v), X, Y), numeric(1))
path$step <- seq_len(nrow(path)) - 1
steps <- data.frame(
  w = head(path$w, -1), loss = head(path$loss, -1),
  wend = path$w[-1], lossend = path$loss[-1]
)

p_gd <- ggplot(curve, aes(w, loss)) +
  geom_line(colour = col[["dark-800"]], linewidth = 1.6) +
  # Each step as an arc above the curve, so that the jumps show.
  geom_curve(
    data = steps, aes(w, loss, xend = wend, yend = lossend),
    colour = col[["green-500"]], linewidth = 1, curvature = 0.45,
    arrow = arrow(length = unit(0.22, "cm"), type = "closed")
  ) +
  geom_point(
    data = path, colour = col[["dark-800"]], fill = col[["yellow-500"]],
    shape = 21, size = 3.6, stroke = 1
  ) +
  annotate(
    "text", x = path$w[1] + 0.2, y = path$loss[1] - 0.03, label = "start",
    hjust = 0, vjust = 1, family = .insileco_family, size = 5,
    colour = col[["dark-800"]]
  ) +
  annotate(
    "label", x = -10.6, y = 0.6, hjust = 0, vjust = 1,
    label = "w %<-% w - eta * frac(partialdiff * L, partialdiff * w)",
    parse = TRUE, family = .insileco_family, size = 6,
    colour = col[["dark-800"]], fill = col[["light-100"]],
    linewidth = 0, label.padding = unit(0.5, "lines")
  ) +
  annotate(
    "text", x = 3.5, y = 0.05, hjust = 1, vjust = 0,
    label = "Steep slope: big step\nFlat slope: small step",
    family = .insileco_family, fontface = "bold", size = 5,
    colour = col[["green-500"]], lineheight = 0.95
  ) +
  facet_wrap(~"4. Update: a small step down the slope") +
  labs(
    x = "Value of the weight from var6 to h1 (the 52 others fixed)",
    y = "Loss (cross-entropy)"
  ) +
  theme_insileco_light(base_size = 18, grid = "xy")

# Figure -----------------------------------------------------------------------

p <- patchwork::wrap_plots(p_net, p_gd, nrow = 1, widths = c(1, 1.15))

out <- here::here("slides", "fig", "backpropagation.png")
ggsave(out, p, width = 18, height = 6.75, dpi = 150, device = ragg::agg_png)
message("Figure saved to ", out)

cat(sprintf("Trained loss %.3f; descent path:\n", loss(net, X, Y)))
print(round(path, 3))
