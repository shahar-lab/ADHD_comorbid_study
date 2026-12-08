#### COMBINED POSTERIOR-ONLY FIGURE WITH SYMMETRIC X-AXES: CLES, CUTOFF DIFFERENCE, MEAN RATIO ####
# Same three measures and posterior medians/intervals as combined_diagnostics.png, but:
#  - no "Observed" triangles and no legend;
#  - each x-axis is centred on its null line (CLES 0.5, cutoff difference 0, ratio 1)
#    and runs the same distance either side of it, wide enough for that panel's intervals.
# reads: artifacts/cles_panels.rds, cutoff_diff_panels.rds, ratio_diagnostics_panels.rds
# writes: output/combined_posterior_symmetric.pdf/.png

library(ggplot2)
library(patchwork)
library(grid)

if (!exists("project_root")) project_root <- here::here()
if (!exists("artifacts_dir")) artifacts_dir <- file.path(project_root, "analysis", "graphs", "artifacts")
if (!exists("output_dir"))   output_dir   <- file.path(project_root, "analysis", "graphs", "output")

posterior_colour <- "#4477AA"
null_colour      <- "grey40"

# Build one posterior-only panel from the stored panel-B data.
make_panel <- function(stored_panel, null_value, x_label, digits, pad = 1.1) {
  d <- stored_panel$data
  d <- d[d$type == "Posterior median", c("label", "value", "lower", "upper")]
  d$label <- droplevels(d$label)
  d$label <- factor(d$label, levels = levels(stored_panel$data$label))

  half_width <- pad * max(abs(c(d$lower, d$upper) - null_value))
  xlim <- null_value + c(-1, 1) * half_width

  # Numeric label "median [lower-upper]" in a column just outside the right edge
  # of the axis, so it never overlaps the intervals and the axis stays symmetric.
  fmt <- paste0("%.", digits, "f")
  d$text <- sprintf(paste0(fmt, " [", fmt, "-", fmt, "]"), d$value, d$lower, d$upper)

  ggplot(d, aes(y = label, x = value)) +
    geom_vline(xintercept = null_value, linetype = "dashed", colour = null_colour, linewidth = 0.6) +
    geom_linerange(aes(xmin = lower, xmax = upper), orientation = "y",
                   linewidth = 1, colour = posterior_colour) +
    geom_point(size = 1.6, colour = posterior_colour) +
    geom_text(aes(x = xlim[2] + 0.04 * diff(xlim), label = text),
              hjust = 0, size = 3, colour = "grey30") +
    coord_cartesian(xlim = xlim, clip = "off") +
    theme_minimal(base_size = 13) +
    theme(
      panel.grid.minor   = element_blank(),
      panel.grid.major.y = element_blank(),
      axis.title.y      = element_blank(),
      axis.line.x       = element_line(colour = "grey30"),
      legend.position   = "none",
      plot.margin       = margin(5, 95, 5, 5)   # room on the right for the labels (pt)
    ) +
    labs(x = x_label)
}

cles_stored  <- readRDS(file.path(artifacts_dir, "cles_panels.rds"))$panel_b
cutoff_stored <- readRDS(file.path(artifacts_dir, "cutoff_diff_panels.rds"))$panel_b
ratio_stored <- readRDS(file.path(artifacts_dir, "ratio_diagnostics_panels.rds"))$panel_b

p_cles   <- make_panel(cles_stored,   0.5, "CLES [P(with ADHD > without ADHD)]", digits = 2)
p_cutoff <- make_panel(cutoff_stored, 0,   "Difference in % above clinical cutoff (with ADHD - without ADHD)", digits = 1)
p_ratio  <- make_panel(ratio_stored,  1,   "Mean ratio (with ADHD mean / without ADHD mean)", digits = 2)

row_title <- function(text) {
  wrap_elements(full = textGrob(text, x = 0, hjust = 0, gp = gpar(fontsize = 14, fontface = "bold")),
                ignore_tag = TRUE)
}

p_combined <- wrap_plots(
  row_title("Common language effect size (CLES)"),
  p_cles,
  row_title("Difference in % above clinical cutoff"),
  p_cutoff,
  row_title("Mean ratio"),
  p_ratio,
  ncol = 1
) +
  plot_layout(heights = c(0.08, 1, 0.08, 1, 0.08, 1)) +
  plot_annotation(tag_levels = list(c("A", "B", "C"))) &
  theme(plot.tag = element_text(face = "bold", size = 12))

plot_name <- "combined_posterior_symmetric"
ggsave(file.path(output_dir, paste0(plot_name, ".pdf")),
       plot = p_combined, width = 8.27, height = 11.69, units = "in", bg = "white")
ggsave(file.path(output_dir, paste0(plot_name, ".png")),
       plot = p_combined, width = 8.27, height = 11.69, units = "in", dpi = 300, bg = "white")
cat("Saved:", file.path(output_dir, paste0(plot_name, ".png")), "\n")
