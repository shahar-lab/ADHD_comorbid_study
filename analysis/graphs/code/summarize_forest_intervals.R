#### SUMMARIZE FOREST-PLOT INTERVALS FROM SIBLING ANALYSES ####
# reads: analysis/*_regression_analysis/artifacts/posterior_draws.rds, model_fit.rds (9 sibling folders)
# writes: artifacts/forest_intervals.rds

# Order = top-to-bottom row order of the forest plots. Cutoffs match each
# sibling's code/summarize_cutoff_proportions.R; ICAR has no cutoff.
forest_measures <- tibble(
  folder  = c("aq_regression_analysis", "asrs_regression_analysis", "wurs_regression_analysis",
              "bdi_regression_analysis", "ocir_regression_analysis", "pqb_regression_analysis",
              "stai_state_regression_analysis", "stai_trait_regression_analysis",
              "icar_regression_analysis"),
  measure = c("AQ", "ASRS", "WURS", "BDI", "OCI-R", "PQ-B", "STAI-State", "STAI-Trait", "ICAR"),
  cutoff  = c(32, 40, 36, 14, 21, 7, 40, 44, NA)
)

interval_rows <- vector("list", nrow(forest_measures))

for (i in seq_len(nrow(forest_measures))) {
  sibling_artifacts <- file.path(project_root, "analysis", forest_measures$folder[i], "artifacts")
  posterior_draws   <- readRDS(file.path(sibling_artifacts, "posterior_draws.rds"))

  ratio_row <- tibble(
    measure  = forest_measures$measure[i],
    quantity = "ratio",
    median   = median(posterior_draws$ratio),
    lower    = quantile(posterior_draws$ratio, 0.025, names = FALSE),
    upper    = quantile(posterior_draws$ratio, 0.975, names = FALSE)
  )
  interval_rows[[i]] <- ratio_row

  if (!is.na(forest_measures$cutoff[i])) {
    model_fit   <- readRDS(file.path(sibling_artifacts, "model_fit.rds"))
    sigma_draws <- as_draws_df(model_fit)$sigma   # same draw order as posterior_draws
    cutoff_raw  <- forest_measures$cutoff[i]

    prop_above_adhd <- 1 - pnorm(cutoff_raw, mean = posterior_draws$adhd, sd = sigma_draws)
    prop_above_td   <- 1 - pnorm(cutoff_raw, mean = posterior_draws$td,   sd = sigma_draws)

    adhd_row <- tibble(
      measure  = forest_measures$measure[i],
      quantity = "pct_above_cutoff_adhd",
      median   = median(prop_above_adhd),
      lower    = quantile(prop_above_adhd, 0.025, names = FALSE),
      upper    = quantile(prop_above_adhd, 0.975, names = FALSE)
    )
    td_row <- tibble(
      measure  = forest_measures$measure[i],
      quantity = "pct_above_cutoff_td",
      median   = median(prop_above_td),
      lower    = quantile(prop_above_td, 0.025, names = FALSE),
      upper    = quantile(prop_above_td, 0.975, names = FALSE)
    )
    interval_rows[[i]] <- bind_rows(ratio_row, adhd_row, td_row)
  }
}

forest_intervals <- list_rbind(interval_rows)

saveRDS(forest_intervals, file.path(artifacts_dir, "forest_intervals.rds"))
