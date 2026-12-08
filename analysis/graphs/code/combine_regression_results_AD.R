#### COMBINE SIX REGRESSION-RESULTS PANELS (A AND D ONLY) INTO ONE 3 x 2 GRID ####
# reads: analysis/<measure>_regression_analysis/artifacts/panel_a.rds, panel_d.rds (6 sibling folders)
# writes: output/regression_results_6_AD.pdf, output/regression_results_6_AD.png

library(ggplot2)
library(patchwork)
library(grid)

# Standalone setup, so this script runs on its own (same roots as main.R).
if (!exists("project_root")) project_root <- here::here()
if (!exists("output_dir"))   output_dir   <- file.path(project_root, "analysis", "graphs", "output")

# Order (row by row, 2 per row) and titles, as in combine_regression_results.R.
grid_measures <- tibble::tibble(
  folder = c("bdi_regression_analysis", "stai_trait_regression_analysis",
             "stai_state_regression_analysis", "ocir_regression_analysis",
             "pqb_regression_analysis", "aq_regression_analysis"),
  title  = c("Depressive symptoms", "Trait anxiety",
             "State anxiety", "Obsessive-compulsive symptoms",
             "Psychotic-like experiences", "Autistic traits")
)

# Text sizes for the composite (pt, print-size; EXPORT_STANDARD asks for 10-12 pt).
small_text <- theme(
  axis.title   = element_text(size = 11),
  axis.text    = element_text(size = 9),
  legend.title = element_text(size = 9.5),
  legend.text  = element_text(size = 9)
)

# Each measure cell: panel A (left) and panel D (right), side by side, with a
# title above. Panels are tagged A-L in reading order (PANEL_TAGGING_STANDARD).
cell_list <- vector("list", nrow(grid_measures))
for (i in seq_len(nrow(grid_measures))) {
  artifacts <- file.path(project_root, "analysis", grid_measures$folder[i], "artifacts")
  p_a <- readRDS(file.path(artifacts, "panel_a.rds"))
  p_d <- readRDS(file.path(artifacts, "panel_d.rds"))
  # The 10 in canvas is narrower than the panels' original 12 in cells, so their
  # text is set explicitly here to keep axis titles and ticks from colliding.
  # Points panels (A, C, E, ...) drop their with/without ADHD legend; the density panels keep theirs.
  # Inner padding so the panel content sits inside the section outline (drawn inset below).
  p_a <- p_a + small_text + theme(legend.position = "none",
                                  plot.margin = margin(12, 10, 28, 16))
  p_d <- p_d + small_text
  # Density-panel x-axis titles: "Proportion of group above" becomes "%", kept on one
  # line at a larger font (the other panels keep their sizes).
  p_d <- p_d + labs(x = sub(" \\(BDI ≥ 14\\)$", "",
                            sub("^Proportion of group above ", "% above ", p_d$labels$x))) +
    theme(axis.title.x = element_text(size = 11))
  # Second graph of each section: x-axis fixed at 0 to 1 (proportions), same y-range as before.
  p_d <- p_d + scale_x_continuous(limits = c(0, 1), breaks = seq(0, 1, 0.25),
                                  labels = c("0", "0.25", "0.5", "0.75", "1")) +
    coord_cartesian(xlim = c(0, 1), ylim = c(0, 1.3))
  # Right margin so the last x-tick is not clipped; padding keeps content inside the outline.
  p_d <- p_d + theme(plot.margin = margin(12, 16, 28, 10))
  pair <- wrap_plots(p_a, p_d, ncol = 2)
  # Title sits below the top outline (y = 0.35 of its row), not against it.
  title_el <- wrap_elements(
    full = textGrob(grid_measures$title[i], x = 0.5, y = 0.38, hjust = 0.5, vjust = 0.5,
                    gp = gpar(fontsize = 14, fontface = "bold")),
    ignore_tag = TRUE)
  cell_list[[i]] <- (title_el / pair) + plot_layout(heights = c(0.14, 1))
}

combined_6 <- wrap_plots(cell_list, ncol = 2, nrow = 3)

plot_name   <- "regression_results_6_AD"
# Standard export width (EXPORT_STANDARD: 10 in), kept square to match the
# previous 24 x 24 in grid's proportions.
fig_width  <- 10
fig_height <- 12

# Thin grey outline around each section (A+B, C+D, ...), drawn over the finished grid.
# The 3 x 2 grid has equal cells, so each section sits at a known npc position.
# Each outline is inset by a fixed gap (0.12 in per side), so neighbouring sections
# are separated by about 0.24 in instead of touching.
gap_in  <- 0.2
inset_x <- gap_in / fig_width   # npc of the whole device
inset_y <- gap_in / fig_height
draw_section_outlines <- function() {
  grey_line <- gpar(col = "grey60", lwd = 0.5)
  # Lines sit in the middle of the gaps between sections, forming one grid across the page.
  edge_x <- (gap_in / 2) / fig_width
  edge_y <- (gap_in / 2) / fig_height
  grid.rect(x = 0.5, y = 0.5, width = 1 - 2 * edge_x, height = 1 - 2 * edge_y,
            gp = gpar(col = "grey60", fill = NA, lwd = 0.5))
  grid.lines(x = c(0.5, 0.5), y = c(edge_y, 1 - edge_y), gp = grey_line)
  grid.lines(x = c(edge_x, 1 - edge_x), y = c(1 / 3, 1 / 3), gp = grey_line)
  grid.lines(x = c(edge_x, 1 - edge_x), y = c(2 / 3, 2 / 3), gp = grey_line)
}

pdf_file <- file.path(output_dir, paste0(plot_name, ".pdf"))
png_file <- file.path(output_dir, paste0(plot_name, ".png"))

pdf(pdf_file, width = fig_width, height = fig_height, bg = "white")
print(combined_6)
draw_section_outlines()
invisible(dev.off())

png(png_file, width = fig_width, height = fig_height, units = "in", res = 300, bg = "white")
print(combined_6)
draw_section_outlines()
invisible(dev.off())

cat("Saved:", png_file, "\n")
