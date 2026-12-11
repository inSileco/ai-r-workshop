# Core topics in AI: nested fields, from artificial intelligence to generative
# AI, each drawn as a circle inside the previous one, with the methods and
# concepts that belong to it. Redrawn in the inSileco brand (Dark theme) from
# the infographic "Core topics in AI" by Artificialintelligence.co.
#
# Run from anywhere inside the project:
#   Rscript slides/scripts/ia_all.R
# Output: slides/fig/ia_all.png

library(ggplot2)

# inSileco brand: themes, palettes, and Poppins.
withr::with_dir(
  here::here(),
  source(here::here("_extensions", "insileco", "insileco-ggplot2.R"))
)

col <- insileco_colours

# Canvas, in pixels of the original layout (1200 x 1490), y pointing up.
w <- 1200
h <- 1490
bottom <- 115  # where all circles touch

# Fields, from the outermost to the innermost. Every circle touches the same
# bottom point; the innermost one (generative AI, the topic of the workshop)
# is in lime.
fields <- data.frame(
  name = c(
    "Artificial Intelligence", "Machine Learning", "Neural Networks",
    "Deep Learning", "Generative AI"
  ),
  x = c(598, 598, 598, 590, 580),
  r = c(560, 468, 370, 272, 194),
  colour = col[c("dark-400", "light-100", "green-500", "blue-500", "yellow-500")]
)
fields$y <- bottom + fields$r

circles <- do.call(rbind, lapply(seq_len(nrow(fields)), function(i) {
  t <- seq(0, 2 * pi, length.out = 361)
  data.frame(
    name = fields$name[i],
    x = fields$x[i] + fields$r[i] * cos(t),
    y = fields$y[i] + fields$r[i] * sin(t)
  )
}))
circles$name <- factor(circles$name, levels = fields$name)

# Field titles, near the top of each circle.
titles <- data.frame(
  name = fields$name,
  x = c(598, 595, 595, 592, 578),
  y = h - c(314, 499, 692, 887, 1068)
)

# Topics: label, then x and y of the label's centre in the original layout
# (y from the top).
topics <- read.csv(text = '
label,x,y
"Reinforcement\nLearning",428,403
"Augmented\nProgramming",754,403
"Speech\nRecognition",275,457
"Algorithm\nBuilding",924,466
"Emergent\nBehavior",189,569
"AI Ethics",998,545
"Robotics",1053,619
"Unsupervised\nLearning",424,572
"Linear\nRegression",600,569
"Supervised\nLearning",772,572
"K-Nearest\nNeighbours",308,650
"Hypothesis\nTesting",878,659
"Logistic\nRegression",236,745
"Support\nVector\nMachine",973,767
"K-Means",202,841
"Decision\nTrees",1004,892
"PCA",171,924
"Perceptron",430,748
"Feed\nForward",553,766
"Backpropagation",721,749
"Liquid State\nMachines",400,810
"Hopfield\nNetwork",794,815
"Boltzmann\nMachine",859,897
"Self-\nOrganizing\nMaps",316,893
"Deep\nBelief\nNetwork",906,1004
"LSTM",470,941
"Deep Reinforcement\nLearning",664,955
"Transformers",452,985
"Auto-\nencoders",762,1012
"Epochs",397,1030
"RNN",366,1083
"BERT",795,1091
"CNN",356,1159
"GPT",812,1140
"N-Shot Learning",512,1118
"OSL",683,1109
"QLoRA",491,1169
"Multimodal AI",665,1156
"Agents",445,1216
"LLM",553,1217
"Foundation\nModel",666,1223
"BigGAN",488,1264
"ZSL",586,1259
"Transfer\nLearning",587,1316
')
topics$label <- gsub("\\\\n", "\n", topics$label)
topics$y <- h - topics$y

p <- ggplot() +
  geom_path(
    data = circles, aes(x, y, colour = name),
    linewidth = 0.9, show.legend = FALSE
  ) +
  geom_text(
    data = titles, aes(x, y, label = name, colour = name),
    family = .insileco_family, fontface = "bold", size = 6.6,
    show.legend = FALSE
  ) +
  geom_text(
    data = topics, aes(x, y, label = label),
    family = .insileco_family, size = 4, lineheight = 0.9,
    colour = col[["light-100"]]
  ) +
  annotate(
    "text", x = w / 2, y = h - 150, label = "Core topics in AI",
    family = .insileco_family, fontface = "bold", size = 17,
    colour = col[["light-100"]]
  ) +
  annotate(
    "text", x = w / 2, y = 50,
    label = "Adapted from Artificialintelligence.co",
    family = .insileco_family, size = 4, colour = col[["dark-400"]]
  ) +
  scale_colour_manual(values = setNames(fields$colour, fields$name)) +
  coord_fixed(xlim = c(0, w), ylim = c(0, h), expand = FALSE) +
  theme_void() +
  theme(plot.background = element_rect(fill = col[["dark-800"]], colour = NA))

out <- here::here("slides", "fig", "ia_all.png")
ggsave(out, p, width = w / 150, height = h / 150, dpi = 150, device = ragg::agg_png)
message("Figure saved to ", out)
