#### COMBINE SIX SYMPTOM GRAPHS INTO A 3 x 2 GRID, LAYOUT OF regression_results_6_AD ####
# reads: output/bdi/04, output/stai_trait/06, output/stai_state/06, output/ocir/06, output/pqb/06, output/aq/06 (PNG)
# writes: output/combined_6/symptoms_combined_6.pdf, output/combined_6/symptoms_combined_6.png

library(grid)
library(png)

# Standalone setup, so this script runs on its own (same roots as main.R).
if (!exists("project_root")) project_root <- here::here()
if (!exists("output_dir"))   output_dir   <- file.path(project_root, "analysis", "symptoms_graphs", "output")

combined_dir <- file.path(output_dir, "combined_6")
dir.create(combined_dir, showWarnings = FALSE, recursive = TRUE)

# Same order as regression_results_6_AD: row by row, 2 per row.
grid_graphs <- tibble::tibble(
  file = c(file.path(output_dir, "bdi",        "panel_04_bdi_total_symptoms.png"),
           file.path(output_dir, "stai_trait", "panel_06_stai_trait_total_symptoms.png"),
           file.path(output_dir, "stai_state", "panel_06_stai_state_total_symptoms.png"),
           file.path(output_dir, "ocir",       "panel_06_ocir_total_symptoms.png"),
           file.path(output_dir, "pqb",        "panel_06_pqb_total_symptoms.png"),
           file.path(output_dir, "aq",         "panel_06_aq_total_symptoms.png")),
  title = c("Depressive symptoms", "Trait anxiety", "State anxiety",
            "Obsessive-compulsive symptoms", "Psychotic-like experiences", "Autistic traits")
)

# Page layout in inches: 10 wide x 12 tall, 3 rows x 2 columns of 5 x 4 in cells.
fig_width  <- 10
fig_height <- 12
gap_in     <- 0.2    # space kept between each section and the grid lines
title_in   <- 0.55   # height reserved for each section's title

graph_imgs <- lapply(grid_graphs$file, readPNG)
img_aspect <- dim(graph_imgs[[1]])[2] / dim(graph_imgs[[1]])[1]

draw_page <- function() {
  for (i in seq_len(nrow(grid_graphs))) {
    col_i <- (i - 1) %% 2
    row_i <- (i - 1) %/% 2
    # Cell origin in inches from the top-left of the page
    cell_left <- col_i * fig_width / 2
    cell_top  <- row_i * fig_height / 3

    # Title, sitting below the section's top grid line
    title_y_in <- cell_top + gap_in + 0.25
    grid.text(grid_graphs$title[i],
              x = unit((cell_left + fig_width / 4), "in"),
              y = unit(fig_height - title_y_in, "in"),
              gp = gpar(fontsize = 14, fontface = "bold"))

    # Graph, fitted into the space below the title, keeping its own aspect ratio
    avail_w <- fig_width / 2 - 2 * gap_in - 0.4
    avail_h <- fig_height / 3 - 2 * gap_in - title_in
    w_in <- min(avail_w, avail_h * img_aspect)
    h_in <- w_in / img_aspect
    img_centre_top <- cell_top + gap_in + title_in + avail_h / 2
    grid.raster(graph_imgs[[i]],
                x = unit(cell_left + fig_width / 4, "in"),
                y = unit(fig_height - img_centre_top, "in"),
                width = unit(w_in, "in"), height = unit(h_in, "in"),
                interpolate = TRUE)
  }

  # Thin grey grid: outer frame plus dividers through the gaps between sections
  grey_line <- gpar(col = "grey60", lwd = 0.5)
  edge_x <- (gap_in / 2) / fig_width
  edge_y <- (gap_in / 2) / fig_height
  grid.rect(x = 0.5, y = 0.5, width = 1 - 2 * edge_x, height = 1 - 2 * edge_y, gp = gpar(col = "grey60", fill = NA, lwd = 0.5))
  grid.lines(x = c(0.5, 0.5), y = c(edge_y, 1 - edge_y), gp = grey_line)
  grid.lines(x = c(edge_x, 1 - edge_x), y = c(1 / 3, 1 / 3), gp = grey_line)
  grid.lines(x = c(edge_x, 1 - edge_x), y = c(2 / 3, 2 / 3), gp = grey_line)
}

plot_name <- "symptoms_combined_6"
pdf_file  <- file.path(combined_dir, paste0(plot_name, ".pdf"))
png_file  <- file.path(combined_dir, paste0(plot_name, ".png"))

pdf(pdf_file, width = fig_width, height = fig_height, bg = "white")
grid.newpage()
draw_page()
invisible(dev.off())

png(png_file, width = fig_width, height = fig_height, units = "in", res = 300, bg = "white")
grid.newpage()
draw_page()
invisible(dev.off())

cat("Saved:", png_file, "\n")
