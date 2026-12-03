---
title: "AI and us"
subtitle: "Reproducible research with R and AI · Day 1 · 8:30–10:30"
author: "inSileco"
date: last-modified
footer: "Reproducible research with R and AI · Day 1"
format: insileco-revealjs
---

<!-- Slides of CST-936. Copy layouts from _template.qmd. Each slide title states a message. -->

# Welcome and intro

[Welcome]{.kicker}

[Round of introduction]{.lead}


## About this workshop

::: {.incremental}
- ❓ What is it about?
    - AI / R
    - no AI experts
    - the way we work
- 🎯 Goals:
    - talk about ai
    - how to work with LLM + R
- 🪎 The end product: a reproducible pipeline
:::


## About this workshop

::: {.incremental}
- Designing this workshop was challenging...
    - learning objectives hard to define
    - can't you just use Claude?
- ... but it was good for us
    - clarify what we do
    - take some tine to think about recent changes
- Material:
    - slides created with [Quarto](https://quarto.org/) with our template
    - structure/idea: us
    - code example: us + Claude
    - review grammar/typos, Claude Opus 5.5
:::


## What are your AI usage?

- How frequently?
- Do you talk about it?
- How do you feel about it?


## Before we start

- Everyone copies the template and clones it from Positron





# Historical eleemnts about AI

[Talk]{.kicker}

[Cognitive sceince, Neuron, Electronics, Mathematic, Systems and Chess]{.lead}


## Founding fathers -- 1940's

- Alan Turing: *computation theory*
    - *On Computable Numbers, with an Application to the Entscheidungsproblem*.(1937): Turing's machine (universal computing machine)
    - *Intelligent Machinery* (1948) --> Can a machine think?
    - *Computers and intelligence* (1950) --> Turing test (imitation game)

- Norbert Wiener
    - *Cybernetics: Or Control and Communication in the Animal and the Machine* (1948)
    - Machine-to-machine communication:
    - feedback loop

- **Claude** Shannon
    - A Mathematical Theory of Communication (1948)
    - > If the base 2 is used the resulting units may be called binary digits, or more briefly bits, a word suggested by
    J. W. Tukey (Bell Lab's -> S --> R)


## Founding papers

- McCulloch and Pitts: *A Logical Calculus of the Ideas Immanent in Nervous Activity* 1942

- a cyclic Nets (cneural networks.
- cyclic net
    - equivalence
- every neuron does something simple but together that can achive
just like electrical circuits (Shanon)


## Founding fathers -- 1950 the Darthmouth workshop

> We propose that a 2-month, 10-man study of artificial intelligence be carried out during the summer of 1956 at Dartmouth College in Hanover, New Hampshire.

They got 7,500$ from the Rockefeller foundation

- McCarthy, Minsky, Nathaniel Rochester and Claude E. Shannon coined the term "artificial intelligence" rather than automata studies


- <https://en.wikipedia.org/wiki/Dartmouth_workshop>
- <https://raysolomonoff.com/dartmouth/>
- <https://www.lesechos.fr/2017/08/1956-et-lintelligence-artificielle-devint-science-1116632>



## Founding fathers -- 1956 the Dartmouth workshop

1. **Dr. Marvin Minsky**  --> SNARC; *Perceptron*
1. Dr. Julian Bigelow  --> Cybernetics; first computer with John von Neumann
1. Professor D.M. Mackay --> Information Theory
1. Mr. Ray Solomonoff --> algorithmic probability
1. Mr. John Holland --> genetic algorithms; learning classifier systems
1. **Dr. John McCarthy** --> Lisp, garbage collection, Kotok-McCarthy

<hr>

2. **Dr. Claude Shannon**
2. **Mr. Nathaniel Rochester** --> IBM-701/701; cryogenics
2. Mr. Oliver Selfridge --> *Pandemonium: A Paradigm For Learning*

<hr>

10) Dr. Allen Newell -->  *The Chess Machine*; General Problem Solver
11) Professor Herbert Simon  --> *Administrative Behavior*; General Problem Solver

::: {.notes}
- first work in the “reasoning humanly” framework of AI.
- Using reinforcement learning, Arthur Samuel’s 1956 checker player quickly learned to play at an intermediate level-
TD-GAMMON in 1992, one of the world’s best backgammon players [33], and AlphaGo in 2016,
Written in FORTRAN, their “geometry machine” program is regarded as one of the first AI programs that could perform a task as well as a human
:::

## A Brief History of AI

![Adapted from Toosi et al. A Brief History of AI: How to Prevent Another Winter (A Critical Review) (2021). <https://doi.org/10.1016/j.cpet.2021.07.001>.](img/three_tildes.png)

::: {.notes}
- ALPAC 1966
- "In no part of the field (of AI) have the discoveries made so far produced the major impact that was then promised", James Lighthill
- ELISA 1964-1967 first chatbot; virtual therapist
- winter cause not a scla eonly toy; limit of single-layer perceptron
- expert system: MYCIN identification of bacteia causing sepcis
- Convolutional neural networks (CNN) architecture, was proposed by Fukushima in 1980
-. The US government, by establishing the Microelectronics and Computer Technology Corporation in 1982, revived AI research in hardware, chip design, and software research.
:::

## AI definitions

Minsky:

> “the science of making machines do things that would require intelligence if done by men”

McCarthy:

> "the science and engineering of making intelligent machines"


## God fathers of AI

Jointly won the 2018 ACM A.M. Turing Award for foundational breakthroughs in deep learning and neural networks

- Geoffrey Hinton (UoT)
     - backpropagation (1986)
     - Boltzmann machines
     - Deep Belief Networks
     - AlexNet
- Yann LeCun
    - [Convolutional Network Demo](https://www.youtube.com/watch?v=H0oEr40YhrQ)

- Yoshua Bengio



## November 30, 2022

when NVIDIA released the GeForce 256 and marketed it as the world's first GPU.
- general law

ChatGPT

- https://www.instagram.com/p/DHyIdR4pkTy/

:::{.notes}
• 1990s: Dedicated 2D and 3D graphics accelerators became common for PCs, workstations, and consoles. For example, the Mitsubishi 3Dpro/2MP (used in ATi's FireGL 4000) arrived in 1997 with transform and lighting capabilities.
• 1999: The GeForce 256 integrated hardware transform and lighting directly on a single consumer chip, cementing the modern definition of a GPU
:::



## Now


https://ai-timeline.org/

- AGI: Artificial Gneral Intelligence
- Agentic AI
- Erdos probels
- OpenAI agents hack Huggin Face
- Navier & Stokes
- pub / image everywhere
- Anhropic in

## Now

![From Artificial Intelligence Index Report 2025; <https://hai.stanford.edu/ai-index/2025-ai-index-report/economy>](slides/img/AI_invest.png)

## Now

- more frequent AI hack
    - https://www.cbc.ca/news/canada/livestory/cyberattack-canadian-federal-government-black-october-ai-assisted-9.7442930
Push back againt data centers
- gruond is shaking after massive change, post pertubation ripples.

:::{.notes}
- facts only
- Jeremy Howard on Machine Learning Street Talk
Machine Learning Street Talk https://www.youtube.com/watch?v=dHBEQ-Ryo24
- Mathematics https://www.youtube.com/watch?v=IRJDwtAreB4
:::



# How does it work

[Raw data and computational power]{.lead}


## Classical regressions

A simulated dataset: 100 rows, 6 candidate variables, 2 responses.

- `var1`–`var6`: random numbers drawn from a normal distribution
- `obs1` (numeric) = 1.5 × `var1` − 2 × `var2` + 0.8 × `var3` + noise
- `obs2` (categorical): `cat1`, `cat2` or `cat3` when `var4`, `var5` or `var6` is the largest


::: {.cell}
::: {.cell-output-display}


|  var1|  var2|  var3|  var4|  var5|  var6|  obs1|obs2 |
|-----:|-----:|-----:|-----:|-----:|-----:|-----:|:----|
|  1.37|  1.20| -2.00|  0.00|  1.33|  1.03| -2.19|cat2 |
| -0.56|  1.04|  0.33|  0.76| -0.87|  0.91| -2.25|cat3 |
|  0.36| -1.00|  1.17|  0.04|  0.06|  0.00|  4.48|cat2 |
|  0.63|  1.85|  2.06|  0.74|  0.05|  0.14| -0.26|cat1 |
|  0.40| -0.67| -1.38| -0.15| -0.58| -0.72|  0.18|cat1 |
| -0.11|  0.11| -1.15| -0.06| -1.00| -0.20|  0.27|cat1 |


:::
:::


## Classical regressions

![Adjusted R-squared for all possible models with increasing number of variable](fig/basic_regression_adj_r2.png)

[Package: `{stats::lm()}`, fitted on every combination of variables]{.small}


## Classical regressions

![Predictions of the simplest, best, and overfitted models over the observed range, other variables held at their mean](fig/basic_regression_predictions_range.png)

[Packages: `{stats::lm()}` for `obs1`, `{stats::glm(family = binomial)}` for `obs2`]{.small}

::: {.notes}
- Same three models as on the next slide, but only over the range of the data: no extrapolation.
- Within the data the three models largely agree; the overfitted one already wiggles near the edges.
:::


## Classical regressions

![Predictions of the simplest, best, and overfitted models, other variables held at their mean](fig/basic_regression_predictions.png)

[Packages: `{stats::lm()}` for `obs1`, `{stats::glm(family = binomial)}` for `obs2`]{.small}

::: {.notes}
- Left: linear regressions of `obs1` along `var1`. Simplest: `var1`; best (adjusted R²): `var1 + var2 + var3 + var6`; overfitted: degree-8 polynomials of all 6 variables.
- Right: logistic regressions of P(`obs2` = "cat1") along `var4`. Simplest: `var4`; best (AIC): `var2 + var4 + var5 + var6`; overfitted: same polynomials.
- Both "best" models keep one noise variable (`var6`, `var2`).
- The x-axis extends 30% beyond the observed range on each side: the overfitted model wiggles at the edges of the data and goes wild once it extrapolates.
:::


## Random Forest

![Two trees of a forest on `obs2`: each is grown on its own bootstrap sample and, at each split, keeps the better of 2 variables drawn at random](fig/random_forest_trees.png)

[Package: none, the trees are grown with base R code that mimics `{randomForest::randomForest()}`, which does not record the variables tried]{.small}

::: {.notes}
- Each tree sees a different bootstrap sample (here 64 distinct rows of 100) and tries different variables at each split, so the two trees differ.
- At each split, among the 2 variables tried, the tree keeps the variable and threshold that best separate the categories (lowest Gini impurity).
- Tree 1 starts on `var3`, a noise variable, because it was only offered `var1` and `var3`: individual trees are noisy, the vote of 500 of them is not.
- Trees are cut at depth 3 for the slide; the forest's trees are grown until their leaves are pure.
:::


## Random Forest

Predict `obs2` (`cat1`, `cat2`, `cat3`) from all 6 variables, with no model to choose, using `{randomForest::randomForest()}`.

- **500 decision trees**, each grown on a bootstrap sample of the 100 rows
- **At each split**, a tree only considers 2 of the 6 variables, drawn at random
- **Prediction**: every tree votes; the majority category wins, and the share of votes gives a probability
- **Out-of-bag (OOB)**: each row is predicted only by the trees that did not see it, an honest error estimate without a separate test set
- **Variable importance**: how much each variable improves the splits (mean decrease in Gini)

## Random Forest

![Random forest on `obs2`: variable importance, out-of-bag confusion matrix, and predicted P(`obs2` = "cat1") along `var4`](fig/random_forest_obs2.png)

[Package: `{randomForest::randomForest()}`]{.small}

::: {.notes}
- Importance: the three variables that build `obs2` (`var4`–`var6`) stand out; the noise variables (`var1`–`var3`) are well below. No variable selection was needed.
- OOB accuracy 79%: 79 of 100 rows correctly classified by trees that never saw them.
- Right: along `var4` (others at their mean) the forest gives a step-like curve; beyond the data it stays flat. Compare with the overfitted polynomial on the previous slide, which goes wild when it extrapolates.
- Trade-off: no formula and no coefficients to interpret, unlike the regressions.
:::


## Linear discriminant analysis (LDA)

Predict `obs2` (`cat1`, `cat2`, `cat3`) from all 6 variables, with `{MASS::lda()}`.

- **Idea**: find the linear combinations of the variables that best separate the categories, i.e. that spread the category means apart while keeping each category tight
- **Discriminant axes**: at most (number of categories − 1), so here 2 axes, LD1 and LD2, each a weighted sum of `var1`–`var6`
- **Assumption**: each category is a cloud of points of the same shape (normal, same covariance), only shifted
- **Prediction**: Bayes' rule gives the probability of each category; the most probable wins
- **Evaluation**: leave-one-out cross-validation (`CV = TRUE`), each row is predicted by an LDA fitted on the 99 others

## Linear discriminant analysis (LDA)

![LDA on `obs2`: rows on the two discriminant axes with the variable coefficients as arrows, cross-validated confusion matrix, and predicted P(`obs2` = "cat1") along `var4`](fig/lda_obs2.png)

[Package: `{MASS::lda()}`]{.small}

::: {.notes}
- Left: the 100 rows projected on LD1 and LD2 form three clouds, one per category. Arrows are the coefficients of each variable: `var4`, `var5`, `var6` (solid) point each toward "their" category; the noise variables (`var1`–`var3`, dotted) stay short. LD1 and LD2 share the separation almost equally (52% / 48%).
- Leave-one-out accuracy 92% (95% on the training data), close to the neural network (93%) and well above the random forest (79%), with 2 axes and 12 coefficients instead of 53 weights.
- Why it works so well here: `obs2` is "which of `var4`–`var6` is largest", so the boundaries between categories are straight lines, exactly what LDA draws. The normality assumption is not even met (the clouds are cut by those boundaries), yet the boundaries are right.
- Right: a smooth S-curve along `var4`, like a logistic regression, flat beyond the data.
- Trade-off: interpretable coefficients, fast, no tuning; but only linear boundaries, so it would fail on a curved one where the forest or the network would not.
- Script: `scripts/lda.R`.
:::


## Neural network

Predict `obs2` (`cat1`, `cat2`, `cat3`) from all 6 variables, with `{nnet::nnet()}`.

- **Layers**: 6 inputs → 5 hidden units → 3 outputs, every unit connected to every unit of the next layer
- **A unit**: a weighted sum of its inputs plus a bias, passed through a non-linear function (sigmoid)
- **Outputs**: a softmax turns the 3 outputs into probabilities that sum to 1
- **Training**: starting from random weights, adjust the 53 weights to reduce the prediction error on the data
- **Weight decay**: penalises large weights, to limit overfitting
- **Evaluation**: 10-fold cross-validation, each row is predicted by a network that never saw it

## Neural network: the calculation

For one row, the network runs a chain of weighted sums and activations:

1. **Hidden neuron** $j$ (×5): $z_j = b_j + \sum_{i=1}^{6} w_{ij}\,\text{var}_i$, then $h_j = \dfrac{1}{1 + e^{-z_j}}$ (sigmoid)
2. **Output** $k$ (×3): $z_k = b_k + \sum_{j=1}^{5} w_{jk}\,h_j$, then $P(\text{cat}_k) = \dfrac{e^{z_k}}{\sum_{l} e^{z_l}}$ (softmax)
3. **Prediction**: the category with the highest probability

**Training** repeats this for every row, measures how far the probabilities are from the observed categories, and nudges the 53 weights to reduce that gap, until it stops improving.

[Package: `{nnet::nnet()}`]{.small}

## Neural network: the calculation

![The forward pass of row 1 through the fitted network: the five hidden neurons on the sigmoid curve, and the softmax turning the three output sums into probabilities](fig/neural_network_calculation.png)

[Package: `{nnet::nnet()}` for the weights, the calculation itself by hand in base R]{.small}

::: {.notes}
-  Feedforward means information moves one way only: from the inputs, through any hidden layers, to the output, with no loops. A perceptron multiplies each input by its weight, adds them up with a bias, and puts the sum through a step function to get 0 or 1. Nothing is sent back into the neuron. That's the difference from a recurrent network, which feeds its outputs back in at the next step so it can handle sequences like text. Training does send errors backwards (backpropagation) to adjust the weights, but making a prediction is still one forward pass
- Same row as the first row of the data table shown earlier. The numbers come from the fitted weights (`coef(nn)`); the script checks the hand calculation against `predict()`.
- Left: each hidden neuron computes its own weighted sum `z` of the 6 inputs, and the sigmoid squeezes it between 0 and 1. Far from 0, the neuron is "off" (≈ 0) or "on" (≈ 1); near 0, it responds gradually.
- Right: each output computes a weighted sum of the 5 hidden values; the softmax exponentiates the three sums and divides by their total, so they become probabilities that sum to 1. The largest sum wins by a wide margin.
- Training (`nnet` uses the BFGS optimiser): minimise the cross-entropy, −log P(observed category) summed over rows, plus the weight decay penalty (decay × sum of squared weights).
:::

## Neural network

![Neural network on `obs2`: fitted weights, cross-validated confusion matrix, and predicted P(`obs2` = "cat1") along `var4`](fig/neural_network_obs2.png)

[Package: `{nnet::nnet()}`]{.small}

::: {.notes}
- Left: one line per weight, width = size, colour = sign (biases not drawn). The noise inputs (`var1`–`var3`, shaded) get thin lines; `var4`–`var6` get the thick ones. No variable selection was needed here either.
- Cross-validated accuracy 93%, against 79% (OOB) for the random forest: `obs2` is "which of `var4`–`var6` is largest", a smooth boundary that weighted sums capture well and axis-aligned splits only approximate with steps.
- Right: a smooth S-curve along `var4` that stays flat beyond the data, unlike the overfitted polynomial.
- Trade-off: 53 weights and none of them means anything on its own; even less interpretable than the forest.
- Script: `scripts/neural_network.R`.
:::


## Neural network

![Multi-layer perceptron: an input layer, two hidden layers and an output layer, every neuron connected to every neuron of the next layer](fig/mlp_architecture.png)

::: {.notes}
- A multi-layer perceptron (MLP) stacks perceptrons in layers. Each neuron computes a weighted sum of its inputs plus a bias, then applies a non-linear function σ (sigmoid, ReLU, ...).
- Feedforward: information flows one way, from inputs to outputs; no neuron receives its own output back.
- The network on `obs2` was an MLP with one hidden layer (6 → 5 → 3); "deep" learning means many hidden layers.
- Script: `scripts/neural_network_architectures.R`.
:::


## Neural network

![Recurrent neural network: the hidden state loops back on itself (left); unrolled over time, it reads a sentence one word at a time and predicts the next word, reusing the same weights at every step (right)](fig/rnn_architecture.png)

::: {.notes}
- Unlike a feedforward network, a recurrent network (RNN) feeds its hidden state back in: h~t~ depends on the current input x~t~ (weights U) and on the previous state h~t−1~ (weights W). The state is the network's memory of what it has read so far.
- Unrolled, it is a deep feedforward network with one layer per time step, all sharing the same weights U, W, V.
- Made for sequences: text, speech, time series. Here it predicts the next word, the task language models are trained on.
- Limits: steps are computed one after the other (slow to train), and the memory of early words fades over long sequences. Transformers (2017) replaced recurrence with attention, the basis of today's LLMs.
:::


## 2012


Geek maximus
Alex Krizhevsky


> Starting in 2010, in field after field, deep neural networks have been causing the same disruption in computer science communities dealing with signals, voice, speech, or text. A machine learning method proposing the “rawest” possible processing of inputs, eliminating any explicit modelling of data features and optimizing prediction based on enormous sets of examples has produced spectacular results. A simple way of thinking about this upheaval is to describe it as the transition from hypothetical-deductive machines to inductive machines (Figure 1).


## Fine tuning


## The ULMFiT 3-step approach



## Agentic AI

- Claude/Codex
- https://mitsloan.mit.edu/ideas-made-to-matter/agentic-ai-explained
-  breaks down how autonomous agents differ from standard chatbots



## The larger the better

##

