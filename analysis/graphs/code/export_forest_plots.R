#### EXPORT THREE FOREST PLOTS ####
# reads: artifacts/forest_plots.rds · writes: output/forest_ratio, forest_pct_above_cutoff_adhd, forest_pct_above_cutoff_td (.pdf + .png)

forest_plots <- readRDS(file.path(artifacts_dir, "forest_plots.rds"))

for (plot_name in names(forest_plots)) {
  ggsave(file.path(output_dir, paste0(plot_name, ".pdf")),
         plot = forest_plots[[plot_name]], width = 10, height = 8, bg = "white")

  ggsave(file.path(output_dir, paste0(plot_name, ".png")),
         plot = forest_plots[[plot_name]], width = 10, height = 8, dpi = 300, bg = "white")
}
