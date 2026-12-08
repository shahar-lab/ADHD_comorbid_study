#### PLOT: BDI vs DIVA HI SYMPTOMS ####
# reads: artifacts/df_symptoms.rds · writes: output/02_bdi_hi_symptoms_scatter.pdf and .png

df_symptoms <- readRDS(file.path(artifacts_dir, "df_symptoms.rds"))

group_colors <- c(ADHD = "#0072B2", TD = "#D55E00")

p_scatter <- ggplot(df_symptoms, aes(x = diva_HI_symptoms, y = bdi, colour = diva_group)) +
  # Horizontal jitter only: diva_HI_symptoms is an integer count, so points would otherwise overlap
  geom_jitter(width = 0.2, height = 0, alpha = 0.6, size = 2) +
  scale_colour_manual(values = group_colors, name = NULL) +
  scale_x_continuous(breaks = 0:9) +
  labs(
    x = "DIVA hyperactivity-impulsivity symptoms (count)",
    y = "BDI depression score"
  ) +
  theme_classic(base_size = 12) +
  theme(legend.position = "top")

plot_name <- "02_bdi_hi_symptoms_scatter"

ggsave(
  file.path(bdi_output_dir, paste0(plot_name, ".pdf")),
  plot = p_scatter, width = 10, height = 8, bg = "white"
)

ggsave(
  file.path(bdi_output_dir, paste0(plot_name, ".png")),
  plot = p_scatter, width = 10, height = 8, dpi = 300, bg = "white"
)
