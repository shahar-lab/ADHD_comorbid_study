#### PREP DATA ####
# reads: data/processed_data · writes: artifacts/df_symptoms.rds

load(file.path(data_path, "df_remove_diagnosis_contradiction.Rdata"))
df <- df_remove_diagnosis_contradiction

# Complete cases only: each participant has both bdi and diva_HI_symptoms
df_symptoms <- df |>
  select(subjectid, diva_group, bdi, diva_HI_symptoms) |>
  filter(!is.na(bdi), !is.na(diva_HI_symptoms))

print(nrow(df_symptoms))
print(table(df_symptoms$diva_group))

saveRDS(df_symptoms, file.path(artifacts_dir, "df_symptoms.rds"))
