# How a random forest grows its trees: two trees on obs2 (see
# basic_regression_data.R), drawn side by side.
#
# Each tree is grown the way randomForest grows one, but stopped at depth 3 so
# it fits on a slide:
#   - the tree is grown on a bootstrap sample of the 100 rows (drawn with
#     replacement, so some rows appear several times and others not at all);
#   - at each split, 2 of the 6 variables are drawn at random ("tried"), and
#     the split kept is the variable and threshold that most reduce the Gini
#     impurity among those 2;
#   - a leaf predicts the majority category of the rows that reach it.
# The two trees differ because their samples and their candidate variables
# differ.
#
# Run from anywhere inside the project: Rscript slides/scripts/random_forest_trees.R
# Output: slides/fig/random_forest_trees.png

library(ggplot2)

# inSileco brand: themes, palettes, and Poppins.
withr::with_dir(
  here::here(),
  source(here::here("_extensions", "insileco", "insileco-ggplot2.R"))
)

# Simulated data: dat, n_num.
source(here::here("slides", "scripts", "basic_regression_data.R"))

vars_num <- paste0("var", seq_len(n_num))
mtry <- 2        # variables tried at each split (as in random_forest.R)
max_depth <- 3   # the forest's trees are grown fully; these are cut short
min_node <- 5    # do not split nodes smaller than this

# Growing a tree ---------------------------------------------------------------

gini <- function(y) 1 - sum((table(y) / length(y))^2)

# Best threshold of variable `x` for classes `y`: lowest weighted Gini.
best_split <- function(x, y) {
  xs <- sort(unique(x))
  if (length(xs) < 2) return(list(threshold = NA, impurity = Inf))
  thresholds <- (head(xs, -1) + tail(xs, -1)) / 2
  imp <- vapply(thresholds, function(t) {
    left <- x <= t
    (sum(left) * gini(y[left]) + sum(!left) * gini(y[!left])) / length(y)
  }, numeric(1))
  list(threshold = thresholds[which.min(imp)], impurity = min(imp))
}

# Grow a tree on the rows `rows` of `data`. Nodes are numbered as in a heap
# (root 1, children 2i and 2i + 1), which also gives their position in the plot.
grow_tree <- function(data, rows, id = 1, depth = 0) {
  y <- data$obs2[rows]
  counts <- table(y)
  leaf <- data.frame(
    id = id, depth = depth, leaf = TRUE,
    tried = NA, variable = NA, threshold = NA,
    class = names(counts)[which.max(counts)],
    n = length(rows),
    counts = paste(counts, collapse = " / ")
  )
  if (depth == max_depth || length(rows) < min_node || max(counts) == length(y)) {
    return(leaf)
  }

  tried <- sort(sample(vars_num, mtry))
  splits <- lapply(tried, function(v) best_split(data[rows, v], y))
  best <- which.min(vapply(splits, `[[`, numeric(1), "impurity"))
  if (!is.finite(splits[[best]]$impurity)) return(leaf)

  variable <- tried[best]
  threshold <- splits[[best]]$threshold
  go_left <- data[rows, variable] <= threshold

  node <- leaf
  node$leaf <- FALSE
  node$tried <- paste(tried, collapse = ", ")
  node$variable <- variable
  node$threshold <- threshold
  rbind(
    node,
    grow_tree(data, rows[go_left], 2 * id, depth + 1),
    grow_tree(data, rows[!go_left], 2 * id + 1, depth + 1)
  )
}

# Layout: x from the heap index, y from the depth.
layout_tree <- function(tree, label) {
  tree$x <- (tree$id - 2^tree$depth + 0.5) / 2^tree$depth
  tree$y <- -tree$depth
  tree$tree <- label
  tree
}

edges_of <- function(tree) {
  child <- tree[tree$id > 1, ]
  parent <- tree[match(child$id %/% 2, tree$id), ]
  data.frame(
    tree = child$tree,
    x = parent$x, y = parent$y, xend = child$x, yend = child$y,
    side = ifelse(child$id %% 2 == 0, "yes", "no"),
    root = parent$id == 1
  )
}

# Two trees --------------------------------------------------------------------

set.seed(2024)
trees <- lapply(1:2, function(k) {
  rows <- sample(nrow(dat), replace = TRUE)
  label <- sprintf(
    "Tree %d · bootstrap sample: %d distinct rows of %d",
    k, length(unique(rows)), nrow(dat)
  )
  layout_tree(grow_tree(dat, rows), label)
})
nodes <- do.call(rbind, trees)
edges <- do.call(rbind, lapply(trees, edges_of))

print(nodes[, c("tree", "id", "tried", "variable", "threshold", "class", "counts")],
      row.names = FALSE)

splits <- nodes[!nodes$leaf, ]
leaves <- nodes[nodes$leaf, ]
splits$label <- sprintf("%s ≤ %.2f", splits$variable, splits$threshold)
leaves$label <- sprintf("%s\n%s", leaves$class, leaves$counts)

# Figure -----------------------------------------------------------------------

p <- ggplot() +
  geom_segment(
    data = edges, aes(x, y, xend = xend, yend = yend),
    colour = insileco_colours[["dark-400"]], linewidth = 0.8
  ) +
  geom_label(
    data = edges[edges$root, ],
    aes((x + xend) / 2, (y + yend) / 2, label = side),
    family = .insileco_family, size = 4.5, colour = insileco_colours[["dark-600"]],
    fill = insileco_colours[["light-100"]], linewidth = 0
  ) +
  # Split: the variables tried above, the split kept in the box.
  geom_label(
    data = splits, aes(x, y + 0.3, label = paste("tried:", tried)),
    family = .insileco_family, size = 4.2, colour = insileco_colours[["dark-600"]],
    fill = insileco_colours[["light-100"]], linewidth = 0,
    label.padding = unit(0.1, "lines")
  ) +
  geom_label(
    data = splits, aes(x, y, label = label),
    family = .insileco_family, fontface = "bold", size = 4.8,
    colour = insileco_colours[["dark-800"]], fill = insileco_colours[["light-200"]],
    label.padding = unit(0.4, "lines"), linewidth = 0
  ) +
  # Leaf: the predicted category and the counts of cat1 / cat2 / cat3.
  geom_label(
    data = leaves, aes(x, y, label = label, fill = class),
    family = .insileco_family, size = 4.5, lineheight = 0.9,
    colour = insileco_colours[["dark-800"]],
    label.padding = unit(0.4, "lines"), linewidth = 0
  ) +
  facet_wrap(~tree) +
  scale_fill_manual(
    values = c(
      cat1 = insileco_colours[["green-200"]],
      cat2 = insileco_colours[["blue-500"]],
      cat3 = insileco_colours[["yellow-500"]]
    ),
    guide = "none"
  ) +
  scale_x_continuous(limits = c(-0.02, 1.02), expand = c(0, 0)) +
  scale_y_continuous(limits = c(-max_depth - 0.4, 0.5), expand = c(0, 0)) +
  labs(
    x = NULL, y = NULL,
    subtitle = paste(
      "Split: best of the 2 variables tried (left branch = yes).",
      "Leaf: predicted category, then counts of cat1 / cat2 / cat3."
    )
  ) +
  theme_insileco_light(base_size = 18, grid = "") +
  theme(
    axis.text = element_blank(),
    axis.line = element_blank(),
    axis.line.x = element_blank(),
    axis.ticks = element_blank()
  )

out <- here::here("slides", "fig", "random_forest_trees.png")
ggsave(out, p, width = 18, height = 6.75, dpi = 150, device = ragg::agg_png)
message("Figure saved to ", out)
