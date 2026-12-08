#### PLOT: BDI vs DIVA IA SYMPTOMS ####
# reads: data/processed_data · writes: artifacts/df_symptoms_ia.rds, output/03_bdi_ia_symptoms_scatter.pdf and .png

load(file.path(data_path, "df_remove_diagnosis_contradiction.Rdata"))
df <- df_remove_diagnosis_contradiction

# Complete cases only: each participant has both bdi and diva_IA_symptoms
df_symptoms_ia <- df |>
  select(subjectid, diva_group, bdi, diva_IA_symptoms) |>
  filter(!is.na(bdi), !is.na(diva_IA_symptoms))

print(nrow(df_symptoms_ia))
print(table(df_symptoms_ia$diva_group))

saveRDS(df_symptoms_ia, file.path(artifacts_dir, "df_symptoms_ia.rds"))

group_colors <- c(ADHD = "#0072B2", TD = "#D55E00")

p_scatter_ia <- ggplot(df_symptoms_ia, aes(x = diva_IA_symptoms, y = bdi, colour = diva_group)) +
  # Horizontal jitter only: diva_IA_symptoms is an integer count, so points would otherwise overlap
  geom_jitter(width = 0.2, height = 0, alpha = 0.6, size = 2) +
  scale_colour_manual(values = group_colors, name = NULL) +
  scale_x_continuous(breaks = 0:9) +
  labs(
    x = "DIVA inattention symptoms (count)",
    y = "BDI depression score"
  ) +
  theme_classic(base_size = 12) +
  theme(legend.position = "top")

plot_name <- "03_bdi_ia_symptoms_scatter"

ggsave(
  file.path(bdi_output_dir, paste0(plot_name, ".pdf")),
  plot = p_scatter_ia, width = 10, height = 8, bg = "white"
)

ggsave(
  file.path(bdi_output_dir, paste0(plot_name, ".png")),
  plot = p_scatter_ia, width = 10, height = 8, dpi = 300, bg = "white"
)
