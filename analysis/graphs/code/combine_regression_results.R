#### COMBINE ALL NINE REGRESSION-RESULTS FIGURES INTO ONE 3 x 3 GRID ####
# reads: analysis/*_regression_analysis/output/regression_results.png (9 sibling folders)
# writes: output/regression_results_combined.pdf, output/regression_results_combined.png

# Order (row by row) and titles as specified by the user.
grid_measures <- tibble(
  folder = c("wurs_regression_analysis", "asrs_regression_analysis", "bdi_regression_analysis",
             "pqb_regression_analysis", "stai_trait_regression_analysis",
             "stai_state_regression_analysis", "ocir_regression_analysis",
             "aq_regression_analysis", "icar_regression_analysis"),
  title  = c("Childhood ADHD symptoms (WURS)", "Adult ADHD symptoms (ASRS)",
             "Depressive symptoms (BDI)", "Psychotic-like experiences (PQ-B)",
             "Trait anxiety (STAI-Trait)", "State anxiety (STAI-State)",
             "Obsessive-compulsive symptoms (OCI-R)", "Autistic traits (AQ)",
             "General cognitive ability (ICAR)")
)

# Each sibling figure is placed as-is (its finished 10 x 8 in, 300 dpi PNG),
# so every cell looks exactly like the original, with its own A-D panel tags.
# ASSUMED[no title size given]: 0.5 in title strip, 28 pt bold title.
cell_width   <- 10
cell_height  <- 8
title_height <- 0.5

cell_grobs <- vector("list", nrow(grid_measures))

for (i in seq_len(nrow(grid_measures))) {
  figure_png <- readPNG(file.path(project_root, "analysis", grid_measures$folder[i],
                                  "output", "regression_results.png"))
  cell_grobs[[i]] <- arrangeGrob(
    textGrob(grid_measures$title[i], gp = gpar(fontsize = 28, fontface = "bold")),
    rasterGrob(figure_png, interpolate = TRUE),
    ncol = 1, heights = unit(c(title_height, cell_height), "in")
  )
}

combined_grid <- arrangeGrob(grobs = cell_grobs, ncol = 3, nrow = 3)

plot_name   <- "regression_results_combined"
grid_width  <- 3 * cell_width
grid_height <- 3 * (cell_height + title_height)

ggsave(file.path(output_dir, paste0(plot_name, ".pdf")),
       plot = combined_grid, width = grid_width, height = grid_height, bg = "white")

ggsave(file.path(output_dir, paste0(plot_name, ".png")),
       plot = combined_grid, width = grid_width, height = grid_height, dpi = 300, bg = "white")
