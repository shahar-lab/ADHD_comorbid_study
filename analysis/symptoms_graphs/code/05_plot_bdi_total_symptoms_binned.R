#### PLOT: BDI vs DIVA IA + HI SYMPTOMS, BINNED IN PAIRS ####
# reads: artifacts/df_symptoms_total.rds · writes: artifacts/bdi_summary_binned.rds, output/05_bdi_total_symptoms_binned_scatter.pdf and .png

df_symptoms_total <- readRDS(file.path(artifacts_dir, "df_symptoms_total.rds"))

# Pair adjacent totals: 0-1 -> bin 0, 2-3 -> bin 1, ..., 16-17 -> bin 8; the total 18 falls in bin 9 (18-18)
bin_labels <- c(paste(seq(0, 16, 2), seq(1, 17, 2), sep = "-"), "18")

df_binned <- df_symptoms_total |>
  mutate(symptom_bin = pmin(diva_total_symptoms %/% 2, 9))

# Mean BDI per bin, with a 90% CI of the mean (t-based)
bdi_summary_binned <- df_binned |>
  group_by(symptom_bin) |>
  summarise(
    n         = n(),
    mean_bdi  = mean(bdi),
    se_bdi    = sd(bdi) / sqrt(n),
    lower90   = mean_bdi - qt(0.95, df = n - 1) * se_bdi,
    upper90   = mean_bdi + qt(0.95, df = n - 1) * se_bdi,
    .groups   = "drop"
  )

print(bdi_summary_binned)

saveRDS(bdi_summary_binned, file.path(artifacts_dir, "bdi_summary_binned.rds"))

group_colors <- c(ADHD = "#0072B2", TD = "#D55E00")

p_scatter_binned <- ggplot(df_binned, aes(x = symptom_bin, y = bdi, colour = diva_group)) +
  # Horizontal jitter only: bins are integer positions, so points would otherwise overlap
  geom_jitter(width = 0.2, height = 0, alpha = 0.6, size = 2) +
  # 90% CI of the mean BDI per bin (whiskers), then the mean (black bold dot)
  geom_errorbar(data = bdi_summary_binned,
                aes(x = symptom_bin, ymin = lower90, ymax = upper90),
                inherit.aes = FALSE, width = 0.3, linewidth = 0.9, colour = "black") +
  geom_point(data = bdi_summary_binned,
             aes(x = symptom_bin, y = mean_bdi),
             inherit.aes = FALSE, shape = 19, size = 4, colour = "black") +
  scale_colour_manual(values = group_colors, name = NULL) +
  scale_x_continuous(breaks = 0:9, labels = bin_labels) +
  labs(
    x = "DIVA inattention + hyperactivity-impulsivity symptoms (count, binned in pairs)",
    y = "BDI depression score"
  ) +
  theme_classic(base_size = 12) +
  theme(legend.position = "top")

plot_name <- "05_bdi_total_symptoms_binned_scatter"

ggsave(
  file.path(bdi_output_dir, paste0(plot_name, ".pdf")),
  plot = p_scatter_binned, width = 10, height = 8, bg = "white"
)

ggsave(
  file.path(bdi_output_dir, paste0(plot_name, ".png")),
  plot = p_scatter_binned, width = 10, height = 8, dpi = 300, bg = "white"
)
