#### PLOT: BDI vs DIVA IA + HI SYMPTOMS (TOTAL) ####
# reads: data/processed_data · writes: artifacts/df_symptoms_total.rds, output/04_bdi_total_symptoms_scatter.pdf and .png

load(file.path(data_path, "df_remove_diagnosis_contradiction.Rdata"))
df <- df_remove_diagnosis_contradiction

# Complete cases only; total = IA + HI symptom counts (range 0-18)
df_symptoms_total <- df |>
  mutate(diva_total_symptoms = diva_IA_symptoms + diva_HI_symptoms) |>
  select(subjectid, diva_group, bdi, diva_total_symptoms) |>
  filter(!is.na(bdi), !is.na(diva_total_symptoms))

print(nrow(df_symptoms_total))
print(table(df_symptoms_total$diva_group))

saveRDS(df_symptoms_total, file.path(artifacts_dir, "df_symptoms_total.rds"))

group_colors <- c(ADHD = "#0072B2", TD = "#D55E00")

# Mean BDI per total-symptom value, with a 90% CI of the mean (t-based)
bdi_summary_total <- df_symptoms_total |>
  group_by(diva_total_symptoms) |>
  summarise(
    n         = n(),
    mean_bdi  = mean(bdi),
    se_bdi    = sd(bdi) / sqrt(n),
    lower90   = mean_bdi - qt(0.95, df = n - 1) * se_bdi,
    upper90   = mean_bdi + qt(0.95, df = n - 1) * se_bdi,
    .groups   = "drop"
  )

print(bdi_summary_total)

saveRDS(bdi_summary_total, file.path(artifacts_dir, "bdi_summary_total.rds"))

p_scatter_total <- ggplot(df_symptoms_total, aes(x = diva_total_symptoms, y = bdi, colour = diva_group)) +
  # Horizontal jitter only: the total is an integer count, so points would otherwise overlap
  geom_jitter(width = 0.2, height = 0, alpha = 0.6, size = 2) +
  # Linear regression line across all participants (no group split, no confidence band)
  geom_smooth(data = df_symptoms_total, aes(x = diva_total_symptoms, y = bdi),
              inherit.aes = FALSE, method = "lm", se = FALSE,
              colour = "black", linetype = "dashed", linewidth = 1) +
  # 90% CI of the mean BDI at each total-symptom value (whiskers), then the mean (black bold dot)
  geom_errorbar(data = bdi_summary_total,
                aes(x = diva_total_symptoms, ymin = lower90, ymax = upper90),
                inherit.aes = FALSE, width = 0.3, linewidth = 0.9, colour = "black") +
  geom_point(data = bdi_summary_total,
             aes(x = diva_total_symptoms, y = mean_bdi),
             inherit.aes = FALSE, shape = 19, size = 4, colour = "black") +
  scale_colour_manual(values = group_colors, name = NULL) +
  scale_x_continuous(breaks = 0:18) +
  labs(
    x = "DIVA inattention + hyperactivity-impulsivity symptoms (count)",
    y = "BDI depression score"
  ) +
  theme_classic(base_size = 12) +
  theme(legend.position = "top")

plot_name <- "04_bdi_total_symptoms_scatter"

ggsave(
  file.path(bdi_output_dir, paste0(plot_name, ".pdf")),
  plot = p_scatter_total, width = 10, height = 8, bg = "white"
)

ggsave(
  file.path(bdi_output_dir, paste0(plot_name, ".png")),
  plot = p_scatter_total, width = 10, height = 8, dpi = 300, bg = "white"
)

# Panel version for the combined grid: exported at the size it is shown, so text stays readable
ggsave(
  file.path(bdi_output_dir, "panel_04_bdi_total_symptoms.png"),
  plot = p_scatter_total + labs(x = "DIVA IA + HI symptoms (count)") +
    theme(text = element_text(size = 10), axis.text = element_text(size = 9),
          legend.text = element_text(size = 9)),
  width = 4, height = 3.2, dpi = 300, bg = "white"
)
