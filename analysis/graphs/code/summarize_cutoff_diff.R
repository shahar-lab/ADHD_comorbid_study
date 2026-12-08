#### DIFFERENCE IN % ABOVE CLINICAL CUTOFF (WITH ADHD - WITHOUT ADHD): TABLE + TWO-PANEL FIGURE ####
# reads: analysis/*_regression_analysis/artifacts/posterior_draws.rds, model_fit.rds, df_regression.rds (8 sibling folders)
# writes: artifacts/cutoff_diff_panels.rds, output/cutoff_diff_table.csv, output/cutoff_diff_table.md, output/forest_cutoff_diff.pdf/.png

# Order (top to bottom) and labels as specified by the user. Cutoffs match each
# sibling's code/summarize_cutoff_proportions.R; ICAR has no cutoff. Colours are
# the per-measure colours of cles_posterior/code/plot_panel_a.R.
cutoff_measures <- tibble(
  folder = c("wurs_regression_analysis", "asrs_regression_analysis", "bdi_regression_analysis",
             "pqb_regression_analysis", "stai_trait_regression_analysis",
             "stai_state_regression_analysis", "ocir_regression_analysis",
             "aq_regression_analysis"),
  score  = c("wurs", "asrs", "bdi", "pqb", "stai_trait", "stai_state", "ocir", "aq"),
  label  = c("Childhood ADHD symptoms (WURS)", "Adult ADHD symptoms (ASRS)",
             "Depressive symptoms (BDI)", "Psychotic-like experiences (PQ-B)",
             "Trait anxiety (STAI-Trait)", "State anxiety (STAI-State)",
             "Obsessive-compulsive symptoms (OCI-R)", "Autistic traits (AQ)"),
  cutoff = c(36, 40, 14, 7, 44, 40, 21, 32),
  colour = c("#44AA99", "#117733", "#88CCEE", "#CC6677", "#882255", "#AA4499", "#DDCC77", "#332288")
)

summary_rows <- vector("list", nrow(cutoff_measures))
draw_rows    <- vector("list", nrow(cutoff_measures))

for (i in seq_len(nrow(cutoff_measures))) {
  sibling_artifacts <- file.path(project_root, "analysis", cutoff_measures$folder[i], "artifacts")
  posterior_draws   <- readRDS(file.path(sibling_artifacts, "posterior_draws.rds"))
  sigma_draws       <- as_draws_df(readRDS(file.path(sibling_artifacts, "model_fit.rds")))$sigma   # same draw order as posterior_draws
  df_regression     <- readRDS(file.path(sibling_artifacts, "df_regression.rds"))
  cutoff_raw        <- cutoff_measures$cutoff[i]

  # Model-implied % of each group above the cutoff, per draw (same calculation
  # as the sibling cutoff panels), then their difference in percentage points.
  pct_above_adhd <- 100 * (1 - pnorm(cutoff_raw, mean = posterior_draws$adhd, sd = sigma_draws))
  pct_above_td   <- 100 * (1 - pnorm(cutoff_raw, mean = posterior_draws$td,   sd = sigma_draws))
  pct_diff       <- pct_above_adhd - pct_above_td

  # Observed: actual % of participants scoring >= cutoff in each group, in the
  # same participants the model was fit on.
  scores        <- df_regression[[cutoff_measures$score[i]]]
  observed_diff <- 100 * (mean(scores[df_regression$group_declared == "ADHD"] >= cutoff_raw) -
                          mean(scores[df_regression$group_declared == "TD"]   >= cutoff_raw))

  # 90% equal-tailed credible interval = 5th and 95th percentiles of the draws.
  summary_rows[[i]] <- tibble(
    label           = cutoff_measures$label[i],
    cutoff          = cutoff_raw,
    median_pct_adhd = median(pct_above_adhd),
    median_pct_td   = median(pct_above_td),
    median          = median(pct_diff),
    lower           = quantile(pct_diff, 0.05, names = FALSE),
    upper           = quantile(pct_diff, 0.95, names = FALSE),
    observed        = observed_diff
  )
  draw_rows[[i]] <- tibble(label = cutoff_measures$label[i], pct_diff = pct_diff)
}

cutoff_diff       <- list_rbind(summary_rows)
cutoff_diff_draws <- list_rbind(draw_rows)

#### TABLE ####
cutoff_diff_table <- cutoff_diff |>
  transmute(
    Measure                      = label,
    Cutoff                       = cutoff,
    `With ADHD % (median)`       = round(median_pct_adhd, 1),
    `Without ADHD % (median)`    = round(median_pct_td, 1),
    `Median difference (pp)`     = round(median, 1),
    `90% CrI lower`              = round(lower, 1),
    `90% CrI upper`              = round(upper, 1)
  )

print(cutoff_diff_table)

write_csv(cutoff_diff_table, file.path(output_dir, "cutoff_diff_table.csv"))
writeLines(kable(cutoff_diff_table, format = "markdown"),
           file.path(output_dir, "cutoff_diff_table.md"))

#### PANEL A: POSTERIOR DISTRIBUTION PER MEASURE ####
# Densities computed with stats::density() and drawn with plain ggplot2 geoms
# (no ggdist, as in build_ratio_plot.R). One shared, un-rescaled density
# scale, so a narrower posterior gets a taller peak.
measure_colours <- setNames(cutoff_measures$colour, cutoff_measures$label)

density_df <- cutoff_diff_draws |>
  group_by(label) |>
  group_modify(~ {
    d <- density(.x$pct_diff, n = 512)
    tibble(x = d$x, y = d$y)
  }) |>
  ungroup()

panel_a_df   <- cutoff_diff |> mutate(label = factor(label, levels = cutoff_measures$label))
density_df   <- density_df  |> mutate(label = factor(label, levels = cutoff_measures$label))
y_max        <- max(density_df$y)
# ASSUMED[no padding given]: shared x-axis = range of all draws plus 5% of
# that span on each side, always including 0.
diff_range   <- range(c(cutoff_diff_draws$pct_diff, 0))
xlim_panel_a <- diff_range + c(-1, 1) * 0.05 * diff(diff_range)

panel_a_df <- panel_a_df |>
  mutate(label_x = xlim_panel_a[2], label_y = y_max * 1.3,
         label_text = sprintf("%.1f [%.1f-%.1f]", median, lower, upper))

p_panel_a <- ggplot(panel_a_df) +
  geom_vline(xintercept = 0, linetype = "dashed", colour = "grey40", linewidth = 0.6) +
  geom_area(data = density_df, aes(x = x, y = y, fill = label, colour = label),
            alpha = 0.60, linewidth = 0.3, show.legend = FALSE) +
  geom_segment(aes(x = lower, xend = upper, y = 0, yend = 0, colour = label),
               linewidth = 1.2, show.legend = FALSE) +
  geom_point(aes(x = median, y = 0, colour = label), size = 2, show.legend = FALSE) +
  # Label in the top-right corner of every facet, clear of the 0 line.
  # Label position stored in the data (not looked up when drawn), so the
  # saved panel keeps its own labels when reused in the combined figure.
  geom_text(aes(x = label_x, y = label_y, label = label_text),
            hjust = 1, size = 2.8, colour = "grey30") +
  scale_fill_manual(values = measure_colours) +
  scale_colour_manual(values = measure_colours) +
  facet_wrap(~ label, nrow = 2, labeller = label_wrap_gen(width = 20)) +
  theme_minimal(base_size = 12) +
  theme(
    panel.grid   = element_blank(),
    axis.title.y = element_blank(),
    axis.text.y  = element_blank(),
    axis.ticks.y = element_blank(),
    axis.line.x  = element_line(colour = "grey30"),
    strip.text   = element_text(face = "bold", size = 9)
  ) +
  labs(x = "Posterior difference in % above clinical cutoff (with ADHD - without ADHD)") +
  coord_cartesian(xlim = xlim_panel_a, ylim = c(0, y_max * 1.4), clip = "off")

#### PANEL B: POSTERIOR VS. OBSERVED (FOREST PLOT) ####
# Layout and colours as in cles_posterior/code/plot_panel_b.R. Reversed factor
# levels put WURS on top.
panel_b_df <- bind_rows(
  cutoff_diff |> transmute(label, type = "Posterior median", value = median, lower, upper),
  cutoff_diff |> transmute(label, type = "Observed", value = observed, lower = NA_real_, upper = NA_real_)
) |>
  mutate(label = factor(label, levels = rev(cutoff_measures$label)),
         type  = factor(type, levels = c("Posterior median", "Observed")))

type_colours <- c(`Posterior median` = "#4477AA", `Observed` = "#EE6677")
type_shapes  <- c(`Posterior median` = 16, `Observed` = 17)

p_panel_b <- ggplot(panel_b_df, aes(y = label, x = value, colour = type, shape = type)) +
  geom_vline(xintercept = 0, linetype = "dashed", colour = "grey40", linewidth = 0.6) +
  geom_linerange(aes(xmin = lower, xmax = upper), orientation = "y", linewidth = 1, na.rm = TRUE) +
  geom_point(size = 3) +
  scale_colour_manual(values = type_colours) +
  scale_shape_manual(values = type_shapes) +
  theme_minimal(base_size = 13) +
  theme(
    panel.grid.minor      = element_blank(),
    panel.grid.major.y    = element_blank(),
    axis.title.y          = element_blank(),
    axis.line.x           = element_line(colour = "grey30"),
    legend.position       = "inside",
    legend.position.inside = c(0.98, 0.02),
    legend.justification  = c("right", "bottom"),
    legend.background     = element_blank(),
    legend.key            = element_blank(),
    legend.title          = element_blank()
  ) +
  labs(x = "Difference in % above clinical cutoff (with ADHD - without ADHD)")

# Both panels are also saved for the combined figure (assemble_combined_diagnostics.R).
saveRDS(list(panel_a = p_panel_a, panel_b = p_panel_b), file.path(artifacts_dir, "cutoff_diff_panels.rds"))

#### ASSEMBLE AND EXPORT ####
# free() lets panel A use the full width instead of aligning with panel B's
# long measure labels.
p_final <- (free(p_panel_a) / p_panel_b) +
  plot_layout(heights = c(1.2, 1)) +
  plot_annotation(tag_levels = "A") &
  theme(plot.tag = element_text(face = "bold", size = 14))

plot_name <- "forest_cutoff_diff"

ggsave(file.path(output_dir, paste0(plot_name, ".pdf")),
       plot = p_final, width = 10, height = 8, bg = "white")

ggsave(file.path(output_dir, paste0(plot_name, ".png")),
       plot = p_final, width = 10, height = 8, dpi = 300, bg = "white")
