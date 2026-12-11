# Run 1 of the same prompt, Claude Opus 5.5 via Claude Code, 2026-12-04. Not run; shown on the slide 'A model's answer cannot be reproduced'.
library(MASS)   # glm.nb
library(lme4)   # glmer

# Richness is a count, so use a Poisson GLM (log link)
m_pois <- glm(richness ~ temp, family = poisson, data = sites)

# Check for overdispersion (ratio >> 1 means overdispersed)
sum(residuals(m_pois, type = "pearson")^2) / df.residual(m_pois)

# Negative binomial if overdispersed; quadratic term allows a hump-shaped response
m_nb  <- glm.nb(richness ~ temp, data = sites)
m_nb2 <- glm.nb(richness ~ temp + I(temp^2), data = sites)
AIC(m_pois, m_nb, m_nb2)

# Account for non-independence of sites within regions (random intercept)
m_mix <- glmer(richness ~ scale(temp) + (1 | region),
               family = poisson, data = sites)
summary(m_mix)

# Plot predicted richness across the temperature gradient
nd <- data.frame(temp = seq(min(sites$temp), max(sites$temp), length.out = 100))
nd$fit <- predict(m_nb, newdata = nd, type = "response")
plot(richness ~ temp, data = sites, xlab = "Mean annual temperature (°C)",
     ylab = "Species richness")
lines(fit ~ temp, data = nd, lwd = 2)
