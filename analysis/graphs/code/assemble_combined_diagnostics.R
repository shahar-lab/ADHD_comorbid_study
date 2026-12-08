#### COMBINED FIGURE: CLES, % ABOVE CUTOFF DIFFERENCE, MEAN RATIO ####
# Shows only the posterior-vs-observed panels, one per row, sized to A4 portrait.
# reads: artifacts/cles_panels.rds, artifacts/cutoff_diff_panels.rds, artifacts/ratio_diagnostics_panels.rds
# writes: output/combined_diagnostics.pdf, output/combined_diagnostics.png

cles_panels   <- readRDS(file.path(artifacts_dir, "cles_panels.rds"))
cutoff_panels <- readRDS(file.path(artifacts_dir, "cutoff_diff_panels.rds"))
ratio_panels  <- readRDS(file.path(artifacts_dir, "ratio_diagnostics_panels.rds"))

# One title strip above each row; ignore_tag keeps the titles out of the
# panel tags.
row_title <- function(text) {
  wrap_elements(full = textGrob(text, x = 0, hjust = 0, gp = gpar(fontsize = 14, fontface = "bold")),
                ignore_tag = TRUE)
}

# Single column: title strip + panel for each of the three measures.
# Panels are tagged A, B, C from top to bottom.
p_combined <- wrap_plots(
  row_title("Common language effect size (CLES)"),
  cles_panels$panel_b,
  row_title("Difference in % above clinical cutoff"),
  cutoff_panels$panel_b,
  row_title("Mean ratio"),
  ratio_panels$panel_b,
  ncol = 1
) +
  plot_layout(heights = c(0.08, 1, 0.08, 1, 0.08, 1)) +
  plot_annotation(tag_levels = list(c("A", "B", "C"))) &
  theme(plot.tag = element_text(face = "bold", size = 12))

plot_name <- "combined_diagnostics"

# A4 portrait: 210 x 297 mm (8.27 x 11.69 in).
ggsave(file.path(output_dir, paste0(plot_name, ".pdf")),
       plot = p_combined, width = 8.27, height = 11.69, units = "in", bg = "white")

ggsave(file.path(output_dir, paste0(plot_name, ".png")),
       plot = p_combined, width = 8.27, height = 11.69, units = "in", dpi = 300, bg = "white")
