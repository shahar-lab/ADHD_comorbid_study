# Symptoms graphs

Scatter plot of the BDI depression score (`bdi`) against the DIVA hyperactivity-impulsivity symptom count (`diva_HI_symptoms`) for all participants with both scores, coloured by `diva_group` (ADHD / TD).

- Data: `data/processed_data/df_remove_diagnosis_contradiction.Rdata`
- Missing data: complete cases only (430 participants; 34 are missing `bdi`)
- Points are jittered horizontally because the symptom count is an integer
- Output: `output/02_bdi_hi_symptoms_scatter.pdf` and `.png`

Second graph: the same scatter plot with `diva_IA_symptoms` (inattention symptom count) in place of `diva_HI_symptoms`, complete cases, coloured by `diva_group`.

- Output: `output/03_bdi_ia_symptoms_scatter.pdf` and `.png`

Third graph: BDI on the y-axis against the total symptom count, `diva_IA_symptoms + diva_HI_symptoms` (range 0–18), complete cases, coloured by `diva_group`.

- Output: `output/04_bdi_total_symptoms_scatter.pdf` and `.png`
- Updated: the mean dot and 90% CI whiskers are added per total-symptom value (t-based CI of the mean).

Fifth graph: the same as graph 04, but the total is binned in pairs on the x-axis (0–1, 2–3, …, 16–17, then 18 alone), giving 10 bins. Mean dot and 90% CI per bin.

- Output: `output/05_bdi_total_symptoms_binned_scatter.pdf` and `.png`

BDI graphs (02–05) are saved in `output/bdi/`.

Sixth set: graph 04 repeated for OCIR, AQ and PQB in place of BDI on the y-axis. Complete cases per measure, coloured by `diva_group`, with the mean dot and 90% CI per total-symptom value.

- Output: `output/ocir/06_ocir_total_symptoms_scatter.pdf` and `.png`
- Output: `output/aq/06_aq_total_symptoms_scatter.pdf` and `.png`
- Output: `output/pqb/06_pqb_total_symptoms_scatter.pdf` and `.png`

Linear regression line: added to graph 04 (BDI) and to all graph 06 versions (OCIR, AQ, PQB). It is one black dashed line fitted across all participants, with no group split and no confidence band.
