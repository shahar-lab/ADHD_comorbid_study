#### FIT BAYESIAN REGRESSION: STAI-TRAIT ~ GROUP ####
# reads: artifacts/df_regression.rds · writes: artifacts/model_fit.rds

df <- readRDS(file.path(artifacts_dir, "df_regression.rds"))

# User-approved priors. TD is the reference level, so Intercept = TD mean
# (weakly informative; prior mean shifted +20 from the original 0-60 prior, to the 20-80 scale) and the single "b" coefficient = ADHD - TD
# (raw stai_trait scale, no standardization needed).
regression_priors <- c(
  prior(normal(36, 10), class = "Intercept"),
  prior(normal(0, 12), class = "b"),
  prior(exponential(0.08), class = "sigma")
)

# backend = "rstan", per spec — cmdstanr unavailable on this machine
# (toolchain version-check mismatch, see PROJECT STATE).
# seed = 1234, per spec — for reproducibility.
model_fit <- brm(
  formula = stai_trait ~ group_declared,
  data    = df,
  family  = gaussian(),
  prior   = regression_priors,
  chains  = 4,
  iter    = 2000,
  warmup  = 1000,
  backend = "rstan",
  cores   = 4,
  seed    = 1234
)

saveRDS(model_fit, file.path(artifacts_dir, "model_fit.rds"))
