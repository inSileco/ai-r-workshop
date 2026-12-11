# Run 2 of the same prompt, Claude Opus 5.5 via Claude Code, 2026-12-04. Not run; shown on the slide 'A model's answer cannot be reproduced'.
library(MASS)
library(lme4)

# Poisson GLM: richness is a count
m_pois <- glm(richness ~ temp, family = poisson, data = sites)
summary(m_pois)

# Check overdispersion; switch to negative binomial if > ~1.5
sum(residuals(m_pois, type = "pearson")^2) / df.residual(m_pois)
m_nb <- glm.nb(richness ~ temp, data = sites)
AIC(m_pois, m_nb)

# Account for non-independence of sites within regions
m_mixed <- glmer.nb(richness ~ scale(temp) + (1 | region), data = sites)
summary(m_mixed)

# Predicted richness across the temperature range
newd <- data.frame(temp = seq(min(sites$temp), max(sites$temp), length.out = 100))
newd$fit <- predict(m_nb, newdata = newd, type = "response")
plot(richness ~ temp, data = sites, pch = 16, col = "grey50",
     xlab = "Mean annual temperature (°C)", ylab = "Species richness")
lines(fit ~ temp, data = newd, lwd = 2)
