#### COMBINE SIX REGRESSION-RESULTS MEASURES, DENSITY ABOVE POINTS, INTO A 3 x 2 GRID ####
# reads: analysis/<measure>_regression_analysis/artifacts/panel_a.rds, panel_d.rds (6 sibling folders)
# writes: output/regression_results_6_AD_stacked.pdf, output/regression_results_6_AD_stacked.png
# Variant of combine_regression_results_AD.R: each measure's density panel sits above its
# points panel, laid out as 2 rows x 3 measures. Letters run A-L in reading order.
# The side-by-side script (combine_regression_results_AD.R) is unchanged.

library(ggplot2)
library(patchwork)
library(grid)

# Standalone setup, so this script runs on its own (same roots as main.R).
if (!exists("project_root")) project_root <- here::here()
if (!exists("output_dir"))   output_dir   <- file.path(project_root, "analysis", "graphs", "output")

# Order (row by row, 2 per row) and titles, as in combine_regression_results.R.
grid_measures <- tibble::tibble(
  folder = c("bdi_regression_analysis", "pqb_regression_analysis",
             "stai_trait_regression_analysis", "stai_state_regression_analysis",
             "ocir_regression_analysis", "aq_regression_analysis"),
  title  = c("Depressive symptoms (BDI)", "Psychotic-like experiences (PQ-B)",
             "Trait anxiety (STAI-Trait)", "State anxiety (STAI-State)",
             "Obsessive-compulsive symptoms (OCI-R)", "Autistic traits (AQ)")
)

# Text sizes for the composite (pt, print-size; EXPORT_STANDARD asks for 10-12 pt).
small_text <- theme(
  axis.title   = element_text(size = 9),
  axis.text    = element_text(size = 7.5),
  legend.title = element_text(size = 8),
  legend.text  = element_text(size = 7.5)
)

# Each measure cell: title, then density panel (top) over points panel (bottom).
# Panels are tagged A-L in reading order (PANEL_TAGGING_STANDARD).
cell_list <- vector("list", nrow(grid_measures))
for (i in seq_len(nrow(grid_measures))) {
  artifacts <- file.path(project_root, "analysis", grid_measures$folder[i], "artifacts")
  p_a <- readRDS(file.path(artifacts, "panel_a.rds"))
  p_d <- readRDS(file.path(artifacts, "panel_d.rds"))
  # Tags set on each panel directly, so they survive the panels' own themes.
  p_d <- p_d + labs(tag = LETTERS[2 * i - 1]) + theme(plot.tag = element_text(face = "bold", size = 14))
  p_a <- p_a + labs(tag = LETTERS[2 * i])     + theme(plot.tag = element_text(face = "bold", size = 14))
  p_a <- p_a + small_text
  p_d <- p_d + small_text
  # Long density-panel x-axis titles are wrapped onto two lines so they stay
  # inside the canvas; the wording is unchanged.
  p_d <- p_d + labs(x = stringr::str_wrap(p_d$labels$x, width = 30))
  # Right margin so the last x-tick (e.g. 0.125) is not clipped at the cell edge.
  p_d <- p_d + theme(plot.margin = margin(5, 14, 5, 5))
  # Titles stay on one line at 10.5 pt so they do not run into the next column.
  title_el <- wrap_elements(
    full = textGrob(grid_measures$title[i], x = 0, hjust = 0,
                    gp = gpar(fontsize = 10.5, fontface = "bold")),
    ignore_tag = TRUE)
  cell_list[[i]] <- (title_el / p_d / p_a) + plot_layout(heights = c(0.08, 1, 1))
}

combined_6 <- wrap_plots(cell_list, ncol = 3, nrow = 2)

plot_name <- "regression_results_6_AD_stacked"
# Standard export width (EXPORT_STANDARD: 10 in). Two rows of three measures,
# each measure stacking its density panel over its points panel.
fig_width  <- 10
fig_height <- 10

ggsave(file.path(output_dir, paste0(plot_name, ".pdf")),
       plot = combined_6, width = fig_width, height = fig_height, bg = "white")
ggsave(file.path(output_dir, paste0(plot_name, ".png")),
       plot = combined_6, width = fig_width, height = fig_height, dpi = 300, bg = "white")
cat("Saved:", file.path(output_dir, paste0(plot_name, ".png")), "\n")
