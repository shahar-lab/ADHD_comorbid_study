#### BUILD THREE FOREST PLOTS: RATIO, % ABOVE CUTOFF (WITH ADHD), % ABOVE CUTOFF (WITHOUT ADHD) ####
# reads: artifacts/forest_intervals.rds · writes: artifacts/forest_plots.rds

forest_intervals <- readRDS(file.path(artifacts_dir, "forest_intervals.rds"))

measure_levels <- c("AQ", "ASRS", "WURS", "BDI", "OCI-R", "PQ-B", "STAI-State", "STAI-Trait", "ICAR")

# Styling copied from cles_posterior/code/plot_panel_b.R's posterior-median
# series (#4477AA, shape 16, size 3, linewidth 1, same theme); no observed
# series and no legend. Reversed factor levels put the first measure on top.
forest_intervals <- forest_intervals |>
  mutate(measure = factor(measure, levels = rev(measure_levels)))

forest_theme <- theme_minimal(base_size = 13) +
  theme(
    panel.grid.minor   = element_blank(),
    panel.grid.major.y = element_blank(),
    axis.title.y       = element_blank(),
    axis.line.x        = element_line(colour = "grey30"),
    legend.position    = "none"
  )

#### RATIO ####
ratio_df <- forest_intervals |> filter(quantity == "ratio")

# ASSUMED[no padding given]: x-axis window = range of medians and intervals, plus 5% of that span on each side, with x = 1 always inside
ratio_range <- range(c(ratio_df$lower, ratio_df$upper, 1))
ratio_pad   <- 0.05 * diff(ratio_range)
xlim_ratio  <- c(ratio_range[1] - ratio_pad, ratio_range[2] + ratio_pad)

p_forest_ratio <- ggplot(ratio_df, aes(y = measure, x = median)) +
  geom_vline(xintercept = 1, linetype = "dashed", colour = "grey40", linewidth = 0.6) +
  geom_linerange(aes(xmin = lower, xmax = upper), orientation = "y", colour = "#4477AA", linewidth = 1) +
  geom_point(colour = "#4477AA", shape = 16, size = 3) +
  forest_theme +
  # ASSUMED[label given only for the ratio plot]: x-labels of the two cutoff plots are "Proportion above clinical cutoff (with ADHD)" / "(without ADHD)"
  labs(x = "with ADHD mean / without ADHD mean") +
  coord_cartesian(xlim = xlim_ratio)

#### PERCENT ABOVE CUTOFF ####
# ICAR has no cutoff, so it has no rows here and drops out of the y-axis.
adhd_df <- forest_intervals |>
  filter(quantity == "pct_above_cutoff_adhd") |>
  mutate(measure = droplevels(measure))
td_df   <- forest_intervals |>
  filter(quantity == "pct_above_cutoff_td") |>
  mutate(measure = droplevels(measure))

p_forest_pct_adhd <- ggplot(adhd_df, aes(y = measure, x = median)) +
  geom_linerange(aes(xmin = lower, xmax = upper), orientation = "y", colour = "#4477AA", linewidth = 1) +
  geom_point(colour = "#4477AA", shape = 16, size = 3) +
  forest_theme +
  labs(x = "Proportion above clinical cutoff (with ADHD)") +
  coord_cartesian(xlim = c(0, 1))

p_forest_pct_td <- ggplot(td_df, aes(y = measure, x = median)) +
  geom_linerange(aes(xmin = lower, xmax = upper), orientation = "y", colour = "#4477AA", linewidth = 1) +
  geom_point(colour = "#4477AA", shape = 16, size = 3) +
  forest_theme +
  labs(x = "Proportion above clinical cutoff (without ADHD)") +
  coord_cartesian(xlim = c(0, 1))

forest_plots <- list(
  forest_ratio                 = p_forest_ratio,
  forest_pct_above_cutoff_adhd = p_forest_pct_adhd,
  forest_pct_above_cutoff_td   = p_forest_pct_td
)

saveRDS(forest_plots, file.path(artifacts_dir, "forest_plots.rds"))
