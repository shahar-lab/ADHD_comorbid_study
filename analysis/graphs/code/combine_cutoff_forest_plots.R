#### "% ABOVE CUTOFF" FOREST PLOTS SIDE BY SIDE (FULL NAMES, 90% CREDIBLE INTERVALS) ####
# reads: analysis/*_regression_analysis/artifacts/posterior_draws.rds, model_fit.rds (8 sibling folders)
# writes: output/full_names/forest_pct_above_cutoff_side_by_side.pdf/.png

# 90% intervals requested by the user, so the proportions are recomputed here
# from the sibling draws (same calculation as summarize_forest_intervals.R)
# instead of read from artifacts/forest_intervals.rds, which keeps 95% for the
# single forest plots. Order (top to bottom) and labels match the single
# full-name plots; ICAR has no cutoff.
cutoff_measures <- tibble(
  folder = c("aq_regression_analysis", "asrs_regression_analysis", "wurs_regression_analysis",
             "bdi_regression_analysis", "ocir_regression_analysis", "pqb_regression_analysis",
             "stai_state_regression_analysis", "stai_trait_regression_analysis"),
  label  = c("Autistic traits", "Adult ADHD symptoms", "Childhood ADHD symptoms",
             "Depressive symptoms", "Obsessive-compulsive symptoms", "Psychotic-like experiences",
             "State anxiety", "Trait anxiety"),
  cutoff = c(32, 40, 36, 14, 21, 7, 40, 44)
)

interval_rows <- vector("list", nrow(cutoff_measures))

for (i in seq_len(nrow(cutoff_measures))) {
  sibling_artifacts <- file.path(project_root, "analysis", cutoff_measures$folder[i], "artifacts")
  posterior_draws   <- readRDS(file.path(sibling_artifacts, "posterior_draws.rds"))
  sigma_draws       <- as_draws_df(readRDS(file.path(sibling_artifacts, "model_fit.rds")))$sigma   # same draw order as posterior_draws
  cutoff_raw        <- cutoff_measures$cutoff[i]

  prop_above <- list(
    adhd = 1 - pnorm(cutoff_raw, mean = posterior_draws$adhd, sd = sigma_draws),
    td   = 1 - pnorm(cutoff_raw, mean = posterior_draws$td,   sd = sigma_draws)
  )

  # Median + 90% equal-tailed credible interval (5th and 95th percentiles).
  interval_rows[[i]] <- tibble(
    label  = cutoff_measures$label[i],
    group  = names(prop_above),
    median = map_dbl(prop_above, median),
    lower  = map_dbl(prop_above, ~ quantile(.x, 0.05, names = FALSE)),
    upper  = map_dbl(prop_above, ~ quantile(.x, 0.95, names = FALSE))
  )
}

# Reversed factor levels put the first measure on top.
cutoff_intervals <- list_rbind(interval_rows) |>
  mutate(label = factor(label, levels = rev(cutoff_measures$label)))

print(cutoff_intervals)

# Styling copied from build_forest_plots.R.
forest_theme <- theme_minimal(base_size = 13) +
  theme(
    panel.grid.minor   = element_blank(),
    panel.grid.major.y = element_blank(),
    axis.title.y       = element_blank(),
    axis.line.x        = element_line(colour = "grey30"),
    legend.position    = "none"
  )

build_cutoff_forest <- function(group_name, x_label) {
  ggplot(filter(cutoff_intervals, group == group_name), aes(y = label, x = median)) +
    geom_linerange(aes(xmin = lower, xmax = upper), orientation = "y", colour = "#4477AA", linewidth = 1) +
    geom_point(colour = "#4477AA", shape = 16, size = 3) +
    forest_theme +
    labs(x = x_label) +
    coord_cartesian(xlim = c(0, 1))
}

p_adhd <- build_cutoff_forest("adhd", "Proportion above clinical cutoff (with ADHD)")
p_td   <- build_cutoff_forest("td",   "Proportion above clinical cutoff (without ADHD)")

p_side_by_side <- (p_adhd | p_td) +
  plot_annotation(tag_levels = "A") &
  theme(plot.tag = element_text(face = "bold", size = 14))

full_names_dir <- file.path(output_dir, "full_names")
dir.create(full_names_dir, showWarnings = FALSE)

plot_name <- "forest_pct_above_cutoff_side_by_side"

# ASSUMED[two 10 x 8 plots side by side, approved on the Summary Card]: 16 x 8 in.
ggsave(file.path(full_names_dir, paste0(plot_name, ".pdf")),
       plot = p_side_by_side, width = 16, height = 8, bg = "white")

ggsave(file.path(full_names_dir, paste0(plot_name, ".png")),
       plot = p_side_by_side, width = 16, height = 8, dpi = 300, bg = "white")
