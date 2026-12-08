#### SUMMARIZE MEAN DIFFERENCE AND MEAN RATIO (90% CREDIBLE INTERVALS) INTO A TABLE ####
# reads: analysis/*_regression_analysis/artifacts/posterior_draws.rds (9 sibling folders)
# writes: output/diff_ratio_table.csv, output/diff_ratio_table.md

# Row order and labels as specified by the user: full name + abbreviation.
table_measures <- tibble(
  folder = c("wurs_regression_analysis", "asrs_regression_analysis", "bdi_regression_analysis",
             "pqb_regression_analysis", "stai_trait_regression_analysis",
             "stai_state_regression_analysis", "ocir_regression_analysis",
             "aq_regression_analysis", "icar_regression_analysis"),
  label  = c("Childhood ADHD symptoms (WURS)", "Adult ADHD symptoms (ASRS)",
             "Depressive symptoms (BDI)", "Psychotic-like experiences (PQ-B)",
             "Trait anxiety (STAI-Trait)", "State anxiety (STAI-State)",
             "Obsessive-compulsive symptoms (OCI-R)", "Autistic traits (AQ)",
             "General cognitive ability (ICAR)")
)

table_rows <- vector("list", nrow(table_measures))

for (i in seq_len(nrow(table_measures))) {
  posterior_draws <- readRDS(file.path(project_root, "analysis", table_measures$folder[i],
                                       "artifacts", "posterior_draws.rds"))

  # diff = with ADHD mean - without ADHD mean (raw score points);
  # ratio = with ADHD mean / without ADHD mean. Both are per-draw quantities.
  # 90% equal-tailed credible interval = 5th and 95th percentiles of the draws.
  table_rows[[i]] <- tibble(
    Measure                      = table_measures$label[i],
    `Median difference`          = round(median(posterior_draws$diff), 2),
    `Difference 90% CrI lower`   = round(quantile(posterior_draws$diff, 0.05, names = FALSE), 2),
    `Difference 90% CrI upper`   = round(quantile(posterior_draws$diff, 0.95, names = FALSE), 2),
    `Median ratio`               = round(median(posterior_draws$ratio), 3),
    `Ratio 90% CrI lower`        = round(quantile(posterior_draws$ratio, 0.05, names = FALSE), 3),
    `Ratio 90% CrI upper`        = round(quantile(posterior_draws$ratio, 0.95, names = FALSE), 3)
  )
}

diff_ratio_table <- list_rbind(table_rows)

print(diff_ratio_table)

write_csv(diff_ratio_table, file.path(output_dir, "diff_ratio_table.csv"))
writeLines(kable(diff_ratio_table, format = "markdown"),
           file.path(output_dir, "diff_ratio_table.md"))
