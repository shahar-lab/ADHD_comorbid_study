#### CLES (P(ADHD > NON-ADHD)): TWO PANELS IN THE STYLE OF THE CUTOFF AND RATIO FIGURES ####
# reads: analysis/cles_posterior/artifacts/posterior_cles_draws.rds, observed_cles.rds
# writes: artifacts/cles_panels.rds

# Redrawn from the existing cles_posterior draws (nothing refit; that folder is
# not changed) so the CLES row of the combined figure matches the other two:
# full names, 90% intervals, same order and colours.
cles_artifacts <- file.path(project_root, "analysis", "cles_posterior", "artifacts")
cles_draws     <- readRDS(file.path(cles_artifacts, "posterior_cles_draws.rds"))
observed_cles  <- readRDS(file.path(cles_artifacts, "observed_cles.rds"))

cles_measures <- tibble(
  outcome = c("wurs", "asrs", "bdi", "pqb", "stai_trait", "stai_state", "ocir", "aq", "icar"),
  label   = c("Childhood ADHD symptoms (WURS)", "Adult ADHD symptoms (ASRS)",
              "Depressive symptoms (BDI)", "Psychotic-like experiences (PQ-B)",
              "Trait anxiety (STAI-Trait)", "State anxiety (STAI-State)",
              "Obsessive-compulsive symptoms (OCI-R)", "Autistic traits (AQ)",
              "General cognitive ability (ICAR)"),
  colour  = c("#44AA99", "#117733", "#88CCEE", "#CC6677", "#882255", "#AA4499", "#DDCC77",
              "#332288", "#999933")
)

cles_draws <- cles_draws |>
  inner_join(cles_measures |> select(outcome, label), by = "outcome")

# Median + 90% equal-tailed credible interval (5th and 95th percentiles);
# observed CLES = share of all ADHD x non-ADHD pairs where the ADHD
# participant scored higher (ties = 0.5), from cles_posterior.
cles_summary <- cles_draws |>
  group_by(label) |>
  summarise(median = median(CLES),
            lower  = quantile(CLES, 0.05, names = FALSE),
            upper  = quantile(CLES, 0.95, names = FALSE), .groups = "drop") |>
  left_join(cles_measures |> select(outcome, label), by = "label") |>
  left_join(observed_cles |> select(outcome, observed = cles_observed), by = "outcome")

print(cles_summary)

#### PANEL A: POSTERIOR DISTRIBUTION PER MEASURE ####
measure_colours <- setNames(cles_measures$colour, cles_measures$label)

density_df <- cles_draws |>
  group_by(label) |>
  group_modify(~ {
    d <- density(.x$CLES, n = 512)
    tibble(x = d$x, y = d$y)
  }) |>
  ungroup() |>
  mutate(label = factor(label, levels = cles_measures$label))

panel_a_df   <- cles_summary |> mutate(label = factor(label, levels = cles_measures$label))
y_max        <- max(density_df$y)
# ASSUMED[no padding given]: shared x-axis = range of all draws plus 5% of
# that span on each side, always including 0.5, kept within [0, 1].
cles_range   <- range(c(cles_draws$CLES, 0.5))
xlim_panel_a <- pmin(pmax(cles_range + c(-1, 1) * 0.05 * diff(cles_range), 0), 1)

panel_a_df <- panel_a_df |>
  mutate(label_x = xlim_panel_a[2], label_y = y_max * 1.3,
         label_text = sprintf("%.2f [%.2f-%.2f]", median, lower, upper))

p_panel_a <- ggplot(panel_a_df) +
  geom_vline(xintercept = 0.5, linetype = "dashed", colour = "grey40", linewidth = 0.6) +
  geom_area(data = density_df, aes(x = x, y = y, fill = label, colour = label),
            alpha = 0.60, linewidth = 0.3, show.legend = FALSE) +
  geom_segment(aes(x = lower, xend = upper, y = 0, yend = 0, colour = label),
               linewidth = 1.2, show.legend = FALSE) +
  geom_point(aes(x = median, y = 0, colour = label), size = 2, show.legend = FALSE) +
  # Label in the top-right corner of every facet, above the tallest peak and
  # clear of the 0.5 line.
  # Label position stored in the data (not looked up when drawn), so the
  # saved panel keeps its own labels when reused in the combined figure.
  geom_text(aes(x = label_x, y = label_y, label = label_text),
            hjust = 1, size = 2.8, colour = "grey30") +
  scale_fill_manual(values = measure_colours) +
  scale_colour_manual(values = measure_colours) +
  facet_wrap(~ label, ncol = 3, labeller = label_wrap_gen(width = 24)) +
  theme_minimal(base_size = 12) +
  theme(
    panel.grid   = element_blank(),
    axis.title.y = element_blank(),
    axis.text.y  = element_blank(),
    axis.ticks.y = element_blank(),
    axis.line.x  = element_line(colour = "grey30"),
    strip.text   = element_text(face = "bold", size = 9)
  ) +
  labs(x = "Posterior CLES [P(with ADHD > without ADHD)]") +
  coord_cartesian(xlim = xlim_panel_a, ylim = c(0, y_max * 1.4), clip = "off")

#### PANEL B: POSTERIOR VS. OBSERVED (FOREST PLOT) ####
panel_b_df <- bind_rows(
  cles_summary |> transmute(label, type = "Posterior median", value = median, lower, upper),
  cles_summary |> transmute(label, type = "Observed", value = observed, lower = NA_real_, upper = NA_real_)
) |>
  mutate(label = factor(label, levels = rev(cles_measures$label)),
         type  = factor(type, levels = c("Posterior median", "Observed")))

type_colours <- c(`Posterior median` = "#4477AA", `Observed` = "#EE6677")
type_shapes  <- c(`Posterior median` = 16, `Observed` = 17)

p_panel_b <- ggplot(panel_b_df, aes(y = label, x = value, colour = type, shape = type)) +
  geom_vline(xintercept = 0.5, linetype = "dashed", colour = "grey40", linewidth = 0.6) +
  geom_linerange(aes(xmin = lower, xmax = upper), orientation = "y", linewidth = 1, na.rm = TRUE) +
  geom_point(size = 3) +
  scale_colour_manual(values = type_colours) +
  scale_shape_manual(values = type_shapes) +
  theme_minimal(base_size = 13) +
  theme(
    panel.grid.minor       = element_blank(),
    panel.grid.major.y     = element_blank(),
    axis.title.y           = element_blank(),
    axis.line.x            = element_line(colour = "grey30"),
    legend.position        = "inside",
    legend.position.inside = c(0.98, 0.02),
    legend.justification   = c("right", "bottom"),
    legend.background      = element_blank(),
    legend.key             = element_blank(),
    legend.title           = element_blank()
  ) +
  labs(x = "CLES [P(with ADHD > without ADHD)]")

saveRDS(list(panel_a = p_panel_a, panel_b = p_panel_b), file.path(artifacts_dir, "cles_panels.rds"))
