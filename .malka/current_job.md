Job Card
JOB
Difference in % above clinical cutoff (with ADHD - without ADHD): table + forest plot
FOLDER
analysis/graphs/ (existing)
ROUTED READS
- visualization/plot-types/plot-posterior.md
- visualization/standards/EXPORT_STANDARD.md
CHECKS
- Which parameters or effects: per-draw % above cutoff difference, 8 measures (no ICAR)
- Effect vs bounded vs other: effect (null = 0)
- Single figure or composite: single forest plot
SPECIFICATION
- Per draw: 100*(1-pnorm(cutoff, adhd, sigma)) - 100*(1-pnorm(cutoff, td, sigma)); sigma from model_fit.rds
- Cutoffs: WURS 36, ASRS 40, BDI 14, PQ-B 7, STAI-Trait 44, STAI-State 40, OCI-R 21, AQ 32
- Median + 90% equal-tailed CrI; 1 dp
- Forest plot, existing forest style, dashed line at 0, labels "Full name (ABBR)", WURS top -> AQ bottom; 10x8, 300 dpi
- Outputs: output/forest_cutoff_diff.pdf/.png, output/cutoff_diff_table.csv/.md; step 12

Job Card (revision)
JOB
Turn forest_cutoff_diff into a two-panel figure like cles_posterior/output/cles_diagnostics
FOLDER
analysis/graphs/ (existing)
SPECIFICATION
- A: 8 facets (2x4) of per-draw pp difference, shared x, slab + median + 90% CrI, dashed 0, "median [lo-hi]" label, CLES per-measure colours, wrapped "Full name (ABBR)" titles
- B: forest, posterior median + 90% CrI (blue dot) and observed % >= cutoff ADHD - TD (red triangle) from sibling df_regression.rds
- Replace output/forest_cutoff_diff.pdf/.png; 10x8, 300 dpi, A/B tags; table unchanged; needs patchwork

Job Card
JOB
Two-panel mean-ratio figure (posterior distributions + posterior vs observed)
FOLDER
analysis/graphs/ (existing)
SPECIFICATION
- 9 measures incl. ICAR; A: 3x3 facets, shared x, density + median + 90% CrI, dashed 1, top-right "median [lo-hi]" label, per-measure colours (ICAR #999933)
- B: forest, posterior median + 90% CrI vs observed ratio of raw group means (df_regression.rds); dashed 1
- output/ratio_diagnostics.pdf/.png, 10x8, 300 dpi, A/B tags; step 13

Job Card
JOB
Combined figure: 3 rows (CLES, cutoff difference, ratio), each distributions | posterior vs observed
FOLDER
analysis/graphs/ (existing)
SPECIFICATION
- Steps 12/13 also save panels to artifacts/cutoff_diff_panels.rds, ratio_diagnostics_panels.rds
- Step 14 plot_cles_panels.R: from cles_posterior/artifacts posterior_cles_draws.rds + observed_cles.rds; full names, 90% CrI, same order/colours, null 0.5; saves artifacts/cles_panels.rds
- Step 15 assemble_combined_diagnostics.R: row titles, A-F tags, ~16x18 in, 300 dpi; output/combined_diagnostics.pdf/.png

Job Card
JOB
Full-name "% above cutoff" forest plots (with ADHD | without ADHD) side by side
FOLDER
analysis/graphs/ (existing)
SPECIFICATION
- From artifacts/forest_plots.rds, relabelled exactly as export_full_name_plots.R; unchanged otherwise (95%, 0-1 axes)
- A = with ADHD, B = without ADHD; 16x8 in, 300 dpi; output/full_names/forest_pct_above_cutoff_side_by_side.pdf/.png; step 16

Job Card (revision)
JOB
Side-by-side "% above cutoff" forest plots with 90% intervals
FOLDER
analysis/graphs/ (existing)
SPECIFICATION
- step 16 computes per-draw proportions from sibling posterior_draws/model_fit (same as summarize_forest_intervals.R), median + 90% ET CrI
- styling/labels/order unchanged; overwrite output/full_names/forest_pct_above_cutoff_side_by_side.*; forest_intervals.rds and single plots stay 95%
