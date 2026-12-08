#### SUMMARIZE MEAN-RATIO CREDIBLE INTERVALS (90%) INTO A TABLE ####
# reads: analysis/*_regression_analysis/artifacts/posterior_draws.rds (9 sibling folders)
# writes: output/ratio_summary_table.csv, output/ratio_summary_table.md

# 90% interval requested by the user (2026-11-10). Read straight from the
# sibling draws, not from artifacts/forest_intervals.rds, so the forest plots
# keep their 95% intervals. Rows keep the forest-plot order.
ratio_measures <- tibble(
  folder  = c("aq_regression_analysis", "asrs_regression_analysis", "wurs_regression_analysis",
              "bdi_regression_analysis", "ocir_regression_analysis", "pqb_regression_analysis",
              "stai_state_regression_analysis", "stai_trait_regression_analysis",
              "icar_regression_analysis"),
  measure = c("AQ", "ASRS", "WURS", "BDI", "OCI-R", "PQ-B", "STAI-State", "STAI-Trait", "ICAR")
)

ratio_rows <- vector("list", nrow(ratio_measures))

for (i in seq_len(nrow(ratio_measures))) {
  posterior_draws <- readRDS(file.path(project_root, "analysis", ratio_measures$folder[i],
                                       "artifacts", "posterior_draws.rds"))

  # 90% equal-tailed credible interval = 5th and 95th percentiles of the draws.
  ratio_rows[[i]] <- tibble(
    Measure         = ratio_measures$measure[i],
    `Median ratio`  = round(median(posterior_draws$ratio), 3),
    `90% CrI Lower` = round(quantile(posterior_draws$ratio, 0.05, names = FALSE), 3),
    `90% CrI Upper` = round(quantile(posterior_draws$ratio, 0.95, names = FALSE), 3)
  )
}

ratio_summary_table <- list_rbind(ratio_rows)

write_csv(ratio_summary_table, file.path(output_dir, "ratio_summary_table.csv"))
writeLines(kable(ratio_summary_table, format = "markdown", digits = 3),
           file.path(output_dir, "ratio_summary_table.md"))
