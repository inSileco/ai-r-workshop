# Run 3 of the same prompt, Claude Opus 5.5 via Claude Code, 2026-12-04. Not run; shown on the slide 'A model's answer cannot be reproduced'.
library(MASS)

# Richness is a count: start with a Poisson GLM, region as a covariate
m_pois <- glm(richness ~ temp + region, family = poisson, data = sites)

# Check for overdispersion (ratio >> 1 suggests negative binomial)
sum(residuals(m_pois, type = "pearson")^2) / df.residual(m_pois)

# Negative binomial alternative for overdispersed counts
m_nb <- glm.nb(richness ~ temp + region, data = sites)
AIC(m_pois, m_nb)

# Allow a hump-shaped response to temperature
m_nb2 <- glm.nb(richness ~ temp + I(temp^2) + region, data = sites)
anova(m_nb, m_nb2)
summary(m_nb2)

# Predicted richness across temperatures, by region
newd <- expand.grid(temp = seq(min(sites$temp), max(sites$temp), length.out = 100),
                    region = unique(sites$region))
newd$fit <- predict(m_nb2, newdata = newd, type = "response")
plot(richness ~ temp, data = sites, col = factor(region), pch = 19)
for (r in unique(newd$region)) with(subset(newd, region == r), lines(temp, fit))
