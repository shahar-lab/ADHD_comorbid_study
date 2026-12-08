#### REFERENCE-STYLE REGRESSION SUMMARY FIGURE (A ADHD symptoms | B Psychopathology | C Cognitive ability) ####
# reads: data/processed_data/df_remove_diagnosis_contradiction.Rdata,
#        analysis/<measure>_regression_analysis/artifacts/{df_regression,model_fit,posterior_draws}.rds
# writes: analysis/graphs/output/regression_summary_figure.pdf / .png
# Run from anywhere: Rscript analysis/graphs/code/build_reference_style_figure.R

rm(list = ls())

#### SETUP ####

library(here)
library(tidyverse)
library(brms)
library(posterior)

project_root <- here::here()
output_dir   <- file.path(project_root, "analysis", "graphs", "output")
data_path    <- file.path(project_root, "data", "processed_data")

# Group colours follow the existing regression figures (ADHD blue, without-ADHD orange)
col_adhd <- "#0072B2"
col_td   <- "#D55E00"

# 90% equal-tailed interval, the same interval used in cutoff_proportion_summary.csv
ci_lo <- 0.05
ci_hi <- 0.95

# Horizontal layout: raw scores on x = 0-100 (% of scale range); posterior
# proportions above cutoff on x = 130-230 (0% to 100%)
prop_x0    <- 130
prop_scale <- 100



#### MEASURE SPECIFICATION ####

# max     = top of the scale as shown in the source regression figures
# cutoff  = value used in analysis/<folder>/code/plot_panel_a.R and plot_panel_d.R
#           (ICAR has no clinical cutoff, so it is NA and no cutoff is drawn)
measures <- tribble(
  ~key,          ~label,   ~folder,                            ~max, ~cutoff, ~section,
  "wurs",        "WURS",   "wurs_regression_analysis",          100,      36, "A",
  "asrs",        "ASRS",   "asrs_regression_analysis",           72,      40, "A",
  "bdi",         "BDI",    "bdi_regression_analysis",            63,      14, "B",
  "pqb",         "PQ-B",   "pqb_regression_analysis",            21,       7, "B",
  "stai_trait",  "STAI-T", "stai_trait_regression_analysis",     60,      44, "B",
  "stai_state",  "STAI-S", "stai_state_regression_analysis",     60,      40, "B",
  "ocir",        "OCI-R",  "ocir_regression_analysis",           72,      21, "B",
  "aq",          "AQ",     "aq_regression_analysis",             50,      32, "B",
  "icar",        "ICAR",   "icar_regression_analysis",           16,      NA, "C"
)

section_titles <- c(A = "ADHD symptoms", B = "Psychopathology", C = "Cognitive Ability")

# Vertical position of each measure block: blocks stack downward, with extra
# space before each new section
measures <- measures |>
  mutate(i       = row_number(),
         sec_idx = match(section, unique(section)),
         centre  = -(i - 1) * 2.2 - (sec_idx - 1) * 1.8)



#### LOAD SOURCE DATA ####

load(file.path(data_path, "df_remove_diagnosis_contradiction.Rdata"))
df <- df_remove_diagnosis_contradiction



#### BUILD PLOT LAYERS FOR ONE MEASURE ####

build_measure <- function(m) {

  # Raw scores: same rows as the sibling regression sample (ADHD/TD, non-missing)
  raw <- df |>
    filter(group_declared %in% c("ADHD", "TD"), !is.na(.data[[m$key]])) |>
    transmute(group = group_declared, score = .data[[m$key]])

  artifacts_dir <- file.path(project_root, "analysis", m$folder, "artifacts")
  reg    <- readRDS(file.path(artifacts_dir, "df_regression.rds"))
  draws  <- readRDS(file.path(artifacts_dir, "posterior_draws.rds"))
  fit    <- readRDS(file.path(artifacts_dir, "model_fit.rds"))
  stopifnot(nrow(reg) == nrow(raw))

  y_adhd <- m$centre + 0.45
  y_td   <- m$centre - 0.45

  points <- raw |>
    mutate(x = score / m$max * 100,
           y = ifelse(group == "ADHD", y_adhd, y_td) + runif(n(), -0.15, 0.15),
           measure = m$label)

  # Group summary: posterior group mean on the raw scale, as % of scale range
  est <- function(v) quantile(v / m$max * 100, c(ci_lo, 0.5, ci_hi))
  e_td   <- est(draws$td)
  e_adhd <- est(draws$adhd)
  means <- tibble(group = c("TD", "ADHD"),
                  y     = c(y_td, y_adhd),
                  lo    = c(e_td[1], e_adhd[1]),
                  med   = c(e_td[2], e_adhd[2]),
                  hi    = c(e_td[3], e_adhd[3]),
                  measure = m$label)

  out <- list(points = points, means = means,
              bands = NULL, cutoff_lines = NULL,
              tiles = NULL, prop_labels = NULL, notes = NULL)

  if (!is.na(m$cutoff)) {
    cut_pct <- m$cutoff / m$max * 100

    out$bands <- tibble(xmin = cut_pct, xmax = 100,
                        ymin = m$centre - 1, ymax = m$centre + 1,
                        measure = m$label)
    out$cutoff_lines <- tibble(x = cut_pct,
                               ymin = m$centre - 1, ymax = m$centre + 1,
                               measure = m$label,
                               label = as.character(m$cutoff))

    # Posterior proportion above cutoff: same formula as summarize_cutoff_proportions.R
    sigma_draws <- as_draws_df(fit)$sigma
    p_td   <- 1 - pnorm(m$cutoff, mean = draws$td,   sd = sigma_draws)
    p_adhd <- 1 - pnorm(m$cutoff, mean = draws$adhd, sd = sigma_draws)

    prop_block <- function(p, group, y, colour) {
      d <- density(p, from = 0, to = 1, n = 200)
      tile <- tibble(x = prop_x0 + prop_scale * d$x,
                     y = y,
                     alpha = d$y / max(d$y),
                     group = group)
      q <- quantile(p, c(ci_lo, 0.5, ci_hi))
      list(
        tile = tile,
        seg = tibble(x = prop_x0 + prop_scale * q[1], xend = prop_x0 + prop_scale * q[3],
                     y = y, group = group),
        pt = tibble(x = prop_x0 + prop_scale * q[2], y = y, group = group),
        label = tibble(x = prop_x0 + prop_scale * q[3] + 3, y = y,
                       text = sprintf("%d%%", round(q[2] * 100)), group = group)
      )
    }

    pr_adhd <- prop_block(p_adhd, "ADHD", y_adhd, col_adhd)
    pr_td   <- prop_block(p_td,   "TD",   y_td,   col_td)

    out$tiles       <- bind_rows(pr_adhd$tile, pr_td$tile)
    out$prop_segs   <- bind_rows(pr_adhd$seg, pr_td$seg)
    out$prop_pts    <- bind_rows(pr_adhd$pt, pr_td$pt)
    out$prop_labels <- bind_rows(pr_adhd$label, pr_td$label)
  } else {
    out$notes <- tibble(x = prop_x0 + prop_scale / 2, y = m$centre,
                        text = "No clinical cutoff applies to ICAR\n(cognitive ability; higher = better)")
  }

  out$measure_label <- tibble(x = -4, y = m$centre, text = m$label)
  out
}

layers <- map(seq_len(nrow(measures)), \(k) build_measure(measures[k, ]))
names(layers) <- measures$label

collect <- function(name) bind_rows(map(layers, name))

points_df    <- collect("points")
means_df     <- collect("means")
bands_df     <- collect("bands")
cutoffs_df   <- collect("cutoff_lines")
tiles_df     <- collect("tiles")
prop_segs_df <- collect("prop_segs")
prop_pts_df  <- collect("prop_pts")
prop_lab_df  <- collect("prop_labels")
notes_df     <- collect("notes")
label_df     <- collect("measure_label")



#### HEADERS, LEGEND, AXES, SECTIONS ####

# Section headings sit above the first block of each section
section_df <- measures |>
  group_by(section) |>
  summarise(y = max(centre) + 1.5, first_centre = max(centre), .groups = "drop") |>
  mutate(text = paste(section, section_titles[section]))

# Divider between sections, midway between the last block of one section and
# the first block of the next (sections after the first only)
divider_df <- section_df |>
  filter(section != "A") |>
  mutate(y = first_centre + 2.0)

y_top    <- max(measures$centre) + 3.2
y_axis   <- min(measures$centre) - 1.6
y_bottom <- min(measures$centre) - 2.4

legend_df <- tibble(group = c("ADHD", "TD"),
                    x = c(0, 58), y = y_top - 0.8,
                    text = c("with ADHD", "without ADHD"),
                    colour = c(col_adhd, col_td))

axis_ticks <- tibble(x = c(0, 25, 50, 75, 100, prop_x0 + prop_scale * c(0, 0.25, 0.5, 0.75, 1)),
                     text = c("0", "25", "50", "75", "100",
                              "0%", "25%", "50%", "75%", "100%"))



#### PLOT ####

p <- ggplot() +
  # Above-cutoff shading, cutoff lines and their values
  geom_rect(data = bands_df,
            aes(xmin = xmin, xmax = xmax, ymin = ymin, ymax = ymax),
            fill = "#F7F0DC", colour = NA) +
  geom_segment(data = cutoffs_df,
               aes(x = x, xend = x, y = ymin, yend = ymax),
               linetype = "dashed", colour = "grey40", linewidth = 0.3) +
  geom_text(data = cutoffs_df,
            aes(x = x + 0.8, y = ymax - 0.2, label = label),
            hjust = 0, size = 2.3, colour = "grey30") +
  # Section divider lines
  geom_segment(data = divider_df,
               aes(x = -30, xend = 230, y = y, yend = y),
               colour = "grey80", linewidth = 0.3) +
  # Raw scores (jittered, % of scale range)
  geom_point(data = points_df,
             aes(x = x, y = y, colour = group),
             alpha = 0.65, size = 1.3, stroke = 0) +
  # Group means with 90% interval
  geom_segment(data = means_df,
               aes(x = lo, xend = hi, y = y, yend = y),
               colour = "black", linewidth = 0.8) +
  geom_point(data = means_df,
             aes(x = med, y = y),
             colour = "black", size = 1.4) +
  # Posterior proportion above cutoff: gradient density, interval, median
  geom_tile(data = tiles_df,
            aes(x = x, y = y, fill = group, alpha = alpha),
            width = prop_scale / 199 * 1.05, height = 0.55) +
  geom_segment(data = prop_segs_df,
               aes(x = x, xend = xend, y = y, yend = y),
               colour = "black", linewidth = 0.5) +
  geom_point(data = prop_pts_df,
             aes(x = x, y = y),
             colour = "black", size = 1.6) +
  geom_text(data = prop_lab_df,
            aes(x = x, y = y, label = text, colour = group),
            hjust = 0, size = 3) +
  # Measure labels and section headings
  geom_text(data = label_df,
            aes(x = x, y = y, label = text),
            hjust = 1, size = 3.5) +
  geom_text(data = section_df,
            aes(x = -30, y = y, label = text),
            hjust = 0, size = 4.6, fontface = "bold") +
  geom_text(data = notes_df,
            aes(x = x, y = y, label = text),
            size = 2.9, colour = "grey30", fontface = "italic") +
  # Legend
  geom_point(data = legend_df,
             aes(x = x, y = y, colour = group),
             size = 2.6) +
  geom_text(data = legend_df,
            aes(x = x + 1.8, y = y, label = text),
            hjust = 0, size = 3.3) +
  annotate("text", x = 0, y = y_top + 0.4, hjust = 0, size = 3.5,
           label = "Raw scores") +
  annotate("text", x = prop_x0 + prop_scale / 2, y = y_top + 0.4, hjust = 0.5, size = 3.5,
           label = "Above clinical cutoff") +
  annotate("text", x = prop_x0 + prop_scale / 2, y = y_top - 0.1, hjust = 0.5, size = 2.9,
           colour = "grey30", label = "posterior proportion, per group") +
  # Axes
  annotate("segment", x = 0, xend = 100, y = y_axis, yend = y_axis, colour = "grey30") +
  annotate("segment", x = prop_x0, xend = prop_x0 + prop_scale, y = y_axis, yend = y_axis,
           colour = "grey30") +
  geom_text(data = axis_ticks,
            aes(x = x, y = y_axis - 0.45, label = text),
            size = 2.8, colour = "grey30") +
  annotate("text", x = 50, y = y_axis - 1.1, size = 3.1,
           label = "% of scale range") +
  annotate("text", x = prop_x0 + prop_scale / 2, y = y_axis - 1.1, size = 3.1,
           label = "Posterior proportion above cutoff") +
  scale_colour_manual(values = c(ADHD = col_adhd, TD = col_td), guide = "none") +
  scale_fill_manual(values = c(ADHD = col_adhd, TD = col_td), guide = "none") +
  scale_alpha_identity() +
  coord_cartesian(xlim = c(-32, 240), ylim = c(y_bottom, y_top + 0.9),
                  clip = "off") +
  theme_void() +
  theme(plot.margin = margin(10, 20, 10, 20),
        plot.background = element_rect(fill = "white", colour = NA))



#### EXPORT ####

# A4 portrait: 210 x 297 mm (8.27 x 11.69 in)
ggsave(file.path(output_dir, "regression_summary_figure.pdf"), p,
       width = 8.27, height = 11.69, units = "in", bg = "white")
ggsave(file.path(output_dir, "regression_summary_figure.png"), p,
       width = 8.27, height = 11.69, units = "in", dpi = 300, bg = "white")

cat("Saved:\n",
    file.path(output_dir, "regression_summary_figure.pdf"), "\n",
    file.path(output_dir, "regression_summary_figure.png"), "\n")
