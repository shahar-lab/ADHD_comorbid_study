#### SUMMARIZE MEAN-RATIO CREDIBLE INTERVALS INTO A TABLE ####
# reads: artifacts/forest_intervals.rds · writes: output/ratio_summary_table.csv, output/ratio_summary_table.md

forest_intervals <- readRDS(file.path(artifacts_dir, "forest_intervals.rds"))

# Rows keep the stored order = top-to-bottom order of the forest plots
ratio_summary_table <- forest_intervals |>
  filter(quantity == "ratio") |>
  transmute(
    Measure            = measure,
    `Median ratio`     = round(median, 3),
    `95% CrI Lower`    = round(lower, 3),
    `95% CrI Upper`    = round(upper, 3)
  )

write_csv(ratio_summary_table, file.path(output_dir, "ratio_summary_table.csv"))
writeLines(kable(ratio_summary_table, format = "markdown", digits = 3),
           file.path(output_dir, "ratio_summary_table.md"))
