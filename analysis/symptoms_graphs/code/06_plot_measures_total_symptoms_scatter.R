#### PLOT: OCIR, AQ, PQB vs DIVA IA + HI SYMPTOMS (TOTAL), SAME AS GRAPH 04 ####
# reads: data/processed_data · writes: artifacts/<measure>_summary_total.rds, output/<measure>/06_<measure>_total_symptoms_scatter.pdf and .png

load(file.path(data_path, "df_remove_diagnosis_contradiction.Rdata"))
df <- df_remove_diagnosis_contradiction |>
  mutate(diva_total_symptoms = diva_IA_symptoms + diva_HI_symptoms)

group_colors <- c(ADHD = "#0072B2", TD = "#D55E00")
measures     <- c("ocir", "aq", "pqb", "stai_state", "stai_trait")

# Axis labels per measure. STAI scores are rescaled from the file's 0-60 scoring to 20-80 (+20).
measure_labels <- c(ocir = "OCI-R score", aq = "AQ score", pqb = "PQ-B score",
                    stai_state = "STAI-State score (20-80)", stai_trait = "STAI-Trait score (20-80)")

for (measure in measures) {

  measure_dir <- file.path(output_dir, measure)
  dir.create(measure_dir, showWarnings = FALSE, recursive = TRUE)

  # Complete cases only: each participant has both the measure and the total symptom count
  df_measure <- df |>
    select(subjectid, diva_group, diva_total_symptoms, score = all_of(measure)) |>
    mutate(score = if (startsWith(measure, "stai")) score + 20 else score) |>
    filter(!is.na(score), !is.na(diva_total_symptoms))

  print(measure)
  print(nrow(df_measure))
  print(table(df_measure$diva_group))

  # Mean score per total-symptom value, with a 90% CI of the mean (t-based)
  summary_total <- df_measure |>
    group_by(diva_total_symptoms) |>
    summarise(
      n        = n(),
      mean_score = mean(score),
      se_score = sd(score) / sqrt(n),
      lower90  = mean_score - qt(0.95, df = n - 1) * se_score,
      upper90  = mean_score + qt(0.95, df = n - 1) * se_score,
      .groups  = "drop"
    )

  saveRDS(summary_total, file.path(artifacts_dir, paste0(measure, "_summary_total.rds")))

  p_measure <- ggplot(df_measure, aes(x = diva_total_symptoms, y = score, colour = diva_group)) +
    # Horizontal jitter only: the total is an integer count, so points would otherwise overlap
    geom_jitter(width = 0.2, height = 0, alpha = 0.6, size = 2) +
    # Linear regression line across all participants (no group split, no confidence band)
    geom_smooth(data = df_measure, aes(x = diva_total_symptoms, y = score),
                inherit.aes = FALSE, method = "lm", se = FALSE,
                colour = "black", linetype = "dashed", linewidth = 1) +
    # 90% CI of the mean score at each total-symptom value (whiskers), then the mean (black bold dot)
    geom_errorbar(data = summary_total,
                  aes(x = diva_total_symptoms, ymin = lower90, ymax = upper90),
                  inherit.aes = FALSE, width = 0.3, linewidth = 0.9, colour = "black") +
    geom_point(data = summary_total,
               aes(x = diva_total_symptoms, y = mean_score),
               inherit.aes = FALSE, shape = 19, size = 4, colour = "black") +
    scale_colour_manual(values = group_colors, name = NULL) +
    scale_x_continuous(breaks = 0:18) +
    labs(
      x = "DIVA inattention + hyperactivity-impulsivity symptoms (count)",
      y = measure_labels[[measure]]
    ) +
    theme_classic(base_size = 12) +
    theme(legend.position = "top")

  plot_name <- paste0("06_", measure, "_total_symptoms_scatter")

  ggsave(
    file.path(measure_dir, paste0(plot_name, ".pdf")),
    plot = p_measure, width = 10, height = 8, bg = "white"
  )

  ggsave(
    file.path(measure_dir, paste0(plot_name, ".png")),
    plot = p_measure, width = 10, height = 8, dpi = 300, bg = "white"
  )

  # Panel version for the combined grid: exported at the size it is shown, so text stays readable
  ggsave(
    file.path(measure_dir, paste0("panel_06_", measure, "_total_symptoms.png")),
    plot = p_measure + labs(x = "DIVA IA + HI symptoms (count)") +
      theme(text = element_text(size = 10), axis.text = element_text(size = 9),
            legend.text = element_text(size = 9)),
    width = 4, height = 3.2, dpi = 300, bg = "white"
  )
}
