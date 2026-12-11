# Simulated dataset for the classical-regression example.
#
# Creates `dat`: 100 rows, 6 candidate variables and 2 responses.
#   var1..var6  numeric, drawn from a standard normal distribution
#   obs1        numeric: 1.5 * var1 - 2 * var2 + 0.8 * var3 + noise
#   obs2        categorical: cat1, cat2 or cat3 when var4, var5 or var6 is the
#               largest of the three
# obs1 depends only on var1..var3, obs2 only on var4..var6.
#
# Sourced by slides/scripts/basic_regression.R and slides/day1-1-ai-and-us.qmd.

set.seed(42)

n <- 100      # number of observations
n_num <- 6    # number of candidate variables
n_true <- 3   # obs1 depends on the first n_true variables only

dat <- as.data.frame(matrix(rnorm(n * n_num), nrow = n))
names(dat) <- paste0("var", seq_len(n_num))

coefs <- c(1.5, -2, 0.8)[seq_len(n_true)]
true_vars <- names(dat)[seq_len(n_true)]
obs1 <- as.vector(as.matrix(dat[, true_vars]) %*% coefs) + rnorm(n, sd = 1)

# obs2: categorical, built from the last three variables (3 categories):
# cat1 when var4 is the largest, cat2 for var5, cat3 for var6.
true_vars2 <- names(dat)[(n_num - 2):n_num]
dat$obs1 <- obs1
dat$obs2 <- factor(
  paste0("cat", max.col(dat[, true_vars2])),
  levels = paste0("cat", seq_along(true_vars2))
)
