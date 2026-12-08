#### COMBINED ROC PLOT: FULL MEASURE NAMES, WITHOUT PATAS ####
# reads: artifacts/roc_objects.rds, artifacts/roc_stats.rds · writes: output/full_names/roc_combined.pdf/.png

roc_objects <- readRDS(file.path(artifacts_dir, "roc_objects.rds"))
roc_stats   <- readRDS(file.path(artifacts_dir, "roc_stats.rds"))

# Same palette as plot_roc_combined.R, assigned before PATAS is dropped so every
# remaining measure keeps the colour it has in the original graph.
tol_muted <- c("#332288", "#117733", "#44AA99", "#88CCEE", "#DDCC77",
               "#CC6677", "#AA4499", "#882255", "#999933", "#44BB99")
measure_colours <- setNames(tol_muted, roc_stats$label)

# Abbreviation -> full name, as specified by the user.
full_names <- c(
  "WURS"       = "Childhood ADHD symptoms",
  "ASRS"       = "Adult ADHD symptoms",
  "BDI"        = "Depressive symptoms",
  "PQ-B"       = "Psychotic-like experiences",
  "STAI-Trait" = "Trait anxiety",
  "STAI-State" = "State anxiety",
  "OCI-R"      = "Obsessive-compulsive symptoms",
  "AQ"         = "Autistic traits",
  "ICAR"       = "General cognitive ability"
)

roc_stats_kept <- roc_stats |> filter(label != "PATAS")

legend_labels <- setNames(sprintf("%s (AUC = %.3f)", full_names[roc_stats_kept$label], roc_stats_kept$auc),
                          roc_stats_kept$questionnaire)

combined_rows <- list()
for (q_name in roc_stats_kept$questionnaire) {
  roc_obj <- roc_objects[[q_name]]
  combined_rows[[q_name]] <- tibble(questionnaire = q_name,
                                    fpr = 1 - roc_obj$specificities,
                                    tpr = roc_obj$sensitivities) |>
    arrange(fpr, tpr)
}

combined_df <- bind_rows(combined_rows) |>
  mutate(questionnaire_label = factor(legend_labels[questionnaire], levels = legend_labels))

p_combined <- ggplot(combined_df, aes(x = fpr, y = tpr, colour = questionnaire_label)) +
  geom_abline(intercept = 0, slope = 1, linetype = "dashed", colour = "grey60") +
  geom_line(linewidth = 1) +
  scale_colour_manual(values = setNames(measure_colours[roc_stats_kept$label], legend_labels)) +
  coord_equal(xlim = c(0, 1), ylim = c(0, 1)) +
  labs(x = "1 − Specificity (False Positive Rate)", y = "Sensitivity (True Positive Rate)",
       colour = "Questionnaire (AUC)") +
  theme_minimal(base_size = 12) +
  theme(axis.title.x = element_text(size = 12, margin = margin(t = 12)),
        axis.title.y = element_text(size = 12, margin = margin(r = 12)),
        axis.text    = element_text(size = 11),
        legend.title = element_text(size = 12),
        legend.text  = element_text(size = 11))

# User-approved exception to the no-subfolders-in-output/ rule.
full_names_dir <- file.path(output_dir, "full_names")
dir.create(full_names_dir, showWarnings = FALSE)

ggsave(file.path(full_names_dir, "roc_combined.pdf"), plot = p_combined, width = 10, height = 8, bg = "white")
ggsave(file.path(full_names_dir, "roc_combined.png"), plot = p_combined, width = 10, height = 8, dpi = 300, bg = "white")
