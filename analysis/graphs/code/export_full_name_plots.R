#### EXPORT COPIES OF ALL FOUR PLOTS WITH FULL MEASURE NAMES ####
# reads: artifacts/forest_plots.rds, artifacts/ratio_comparison_plot.rds, artifacts/ratio_plot_layout.rds
# writes: output/full_names/forest_ratio, forest_pct_above_cutoff_adhd, forest_pct_above_cutoff_td, ratio_comparison (.pdf + .png)

forest_plots       <- readRDS(file.path(artifacts_dir, "forest_plots.rds"))
p_ratio_comparison <- readRDS(file.path(artifacts_dir, "ratio_comparison_plot.rds"))
measure_colours    <- readRDS(file.path(artifacts_dir, "ratio_plot_layout.rds"))$measure_colours

# Abbreviation -> full name, as specified by the user. Names only (no
# abbreviation in brackets). Only the displayed labels change; the factor
# levels, order and colours of every plot are untouched.
measure_labels <- c(
  "WURS"       = "Childhood ADHD symptoms",
  "ASRS"       = "Adult ADHD symptoms",
  "BDI"        = "Depressive symptoms",
  "PQ-B"       = "Psychotic-like experiences",
  "STAI-Trait" = "Trait anxiety",
  "STAI-State" = "State anxiety",
  "OCI-R"      = "Obsessive-compulsive symptoms",
  "AQ"         = "Autistic traits",
  "ICAR"       = "General cognitive ability"
)

# User-approved exception to the no-subfolders-in-output/ rule.
full_names_dir <- file.path(output_dir, "full_names")
dir.create(full_names_dir, showWarnings = FALSE)

#### RELABEL ####
# Forest plots: the measures sit on the y-axis.
full_name_plots <- lapply(forest_plots, function(p) p + scale_y_discrete(labels = measure_labels))

# Ratio comparison: the measures sit in the colour legend. Re-adding the colour
# scale with the same values keeps the colours and only swaps the legend text.
full_name_plots$ratio_comparison <- p_ratio_comparison +
  scale_colour_manual(values = measure_colours, labels = measure_labels)

#### EXPORT ####
for (plot_name in names(full_name_plots)) {
  ggsave(file.path(full_names_dir, paste0(plot_name, ".pdf")),
         plot = full_name_plots[[plot_name]], width = 10, height = 8, bg = "white")

  ggsave(file.path(full_names_dir, paste0(plot_name, ".png")),
         plot = full_name_plots[[plot_name]], width = 10, height = 8, dpi = 300, bg = "white")
}
