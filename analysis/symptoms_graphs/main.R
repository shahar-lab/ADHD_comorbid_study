rm(list = ls())

#### SETUP ####

library(here)
library(tidyverse)

project_root  <- here::here()
code_dir      <- file.path(project_root, "analysis", "symptoms_graphs", "code")
artifacts_dir <- file.path(project_root, "analysis", "symptoms_graphs", "artifacts")
output_dir    <- file.path(project_root, "analysis", "symptoms_graphs", "output")
bdi_output_dir <- file.path(output_dir, "bdi")
data_path     <- file.path(project_root, "data", "processed_data")

#### EXECUTE PIPELINE ####

# 1. Load the processed dataframe, keep participants with both scores (saves to artifacts/)
source(file.path(code_dir, "01_prep_data.R"))

# 2. Scatter plot of BDI vs diva_HI_symptoms, coloured by group (saves to output/)
source(file.path(code_dir, "02_plot_bdi_hi_scatter.R"))

# 3. Scatter plot of BDI vs diva_IA_symptoms, coloured by group (saves to artifacts/ and output/)
source(file.path(code_dir, "03_plot_bdi_ia_scatter.R"))

# 4. Scatter plot of BDI vs total DIVA symptoms (IA + HI, 0-18), coloured by group (saves to artifacts/ and output/)
source(file.path(code_dir, "04_plot_bdi_total_symptoms_scatter.R"))

# 5. Same as step 4, with total symptoms binned in pairs (0-1, 2-3, ..., 18), mean and 90% CI per bin (saves to artifacts/ and output/)
source(file.path(code_dir, "05_plot_bdi_total_symptoms_binned.R"))

# 6. Same as step 4 for OCIR, AQ and PQB, one folder per measure (saves to artifacts/ and output/<measure>/)
source(file.path(code_dir, "06_plot_measures_total_symptoms_scatter.R"))
