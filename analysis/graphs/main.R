rm(list = ls())

#### SETUP ####

library(here)
library(tidyverse)
# No ggdist: the density curves are computed with stats::density() and the
# point/credible-interval marks with plain ggplot2 geoms (see
# code/build_ratio_plot.R for why ggdist's stat_pointinterval was dropped).
# brms + posterior: the forest-plot steps read sibling model_fit.rds files and
# call as_draws_df() on them for the sigma draws.
library(brms)
library(posterior)
# knitr: kable() writes the Markdown copy of the mean-ratio table.
library(knitr)
# png + gridExtra: readPNG() and arrangeGrob() tile the nine sibling
# regression_results.png figures into one grid (step 11).
library(png)
library(gridExtra)
# grid: textGrob(), rasterGrob() and gpar() for the grid figure (step 11) and
# the row titles of the combined figure (step 15).
library(grid)
# patchwork: stacks the two panels of the cutoff-difference figure (step 12).
library(patchwork)

# here::here() anchors to the .Rproj root regardless of the working directory,
# so paths resolve identically on any machine without setwd() gymnastics.
project_root  <- here::here()
code_dir      <- file.path(project_root, "analysis", "graphs", "code")
artifacts_dir <- file.path(project_root, "analysis", "graphs", "artifacts")
output_dir    <- file.path(project_root, "analysis", "graphs", "output")
# This folder is a cross-analysis comparison, not a model fit on data/: it
# reads already-computed posterior draws from nine sibling analysis/ folders'
# artifacts/, so it defines no data_path (project-rules.md's Artifacts Rule
# bounds WRITING to this folder, not reading sibling artifacts).



#### EXECUTE PIPELINE ####

# 1. Read $ratio posterior draws from the 9 sibling regression analyses'
# artifacts/posterior_draws.rds and combine into one long tibble (saves to artifacts/)
source(file.path(code_dir, "load_ratio_draws.R"))

# 2. Fix the legend order/colours and compute the shared x-axis window
# (saves to artifacts/)
source(file.path(code_dir, "prep_ratio_plot_layout.R"))

# 3. Build the overlaid comparison of the ratio posteriors across all 9
# measures, all sharing one y = 0 baseline (saves to artifacts/)
source(file.path(code_dir, "build_ratio_plot.R"))

# 4. Export the overlaid comparison as PDF + PNG (saves to output/)
source(file.path(code_dir, "export_ratio_plot.R"))

# 5. Median + 95% equal-tailed interval per measure, read straight from each
# sibling's posterior_draws.rds / model_fit.rds: mean ratio (9 measures) and
# proportion above clinical cutoff for with-ADHD and without-ADHD groups
# (8 measures, no ICAR) (saves to artifacts/)
source(file.path(code_dir, "summarize_forest_intervals.R"))

# 6. Build the three forest plots: mean ratio, % above cutoff with ADHD,
# % above cutoff without ADHD (saves to artifacts/)
source(file.path(code_dir, "build_forest_plots.R"))

# 7. Export the three forest plots as PDF + PNG (saves to output/)
source(file.path(code_dir, "export_forest_plots.R"))

# 8. Table of the mean ratio (median + 90% credible interval) for all 9
# measures, read straight from each sibling's posterior_draws.rds (the forest
# plots keep 95%); CSV + Markdown copy (saves to output/)
source(file.path(code_dir, "summarize_ratio_table.R"))

# 9. Copies of all four plots with full measure names (e.g. "Depressive
# symptoms" instead of "BDI") on the y-axis / legend, read from the plot
# artifacts above (saves to output/full_names/)
source(file.path(code_dir, "export_full_name_plots.R"))

# 10. Table of the mean difference and mean ratio (median + 90% credible
# interval) for all 9 measures, read straight from each sibling's
# posterior_draws.rds; CSV + Markdown copy (saves to output/)
source(file.path(code_dir, "summarize_diff_ratio_table.R"))

# 11. One 3 x 3 grid of all nine sibling regression_results.png figures, with a
# full-name title above each (saves to output/regression_results_combined.pdf/.png)
source(file.path(code_dir, "combine_regression_results.R"))

# 12. Difference in % above clinical cutoff (with ADHD - without ADHD), per
# posterior draw, for the 8 measures with a cutoff: table (median + 90% CrI)
# and two-panel figure - A: posterior distributions, B: posterior vs. observed
# (saves to output/cutoff_diff_table.csv/.md, forest_cutoff_diff.pdf/.png)
source(file.path(code_dir, "summarize_cutoff_diff.R"))

# 13. Mean ratio (with ADHD / without ADHD), two-panel figure - A: posterior
# distribution per measure, B: posterior median + 90% CrI vs. observed ratio of
# raw group means (saves to output/ratio_diagnostics.pdf/.png)
source(file.path(code_dir, "plot_ratio_diagnostics.R"))

# 14. CLES panels redrawn in the style of steps 12-13 (full names, 90% CrI),
# from cles_posterior's existing draws (saves to artifacts/)
source(file.path(code_dir, "plot_cles_panels.R"))

# 15. Combined figure: three rows (CLES, % above cutoff difference, mean
# ratio), each distributions | posterior vs. observed, tagged A-F (saves to
# output/combined_diagnostics.pdf/.png)
source(file.path(code_dir, "assemble_combined_diagnostics.R"))

# 16. The two full-name "% above cutoff" forest plots (with ADHD | without
# ADHD) side by side with 90% credible intervals, recomputed from the sibling
# draws, tagged A-B (saves to output/full_names/)
source(file.path(code_dir, "combine_cutoff_forest_plots.R"))
