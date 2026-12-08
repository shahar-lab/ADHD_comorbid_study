# Analysis Notebook: Cross-Analysis Ratio Comparison (with-ADHD / without-ADHD)

**Type:** Cross-analysis comparison figure - not a model fit. Reads already-computed
posterior draws from nine sibling `analysis/` folders; fits nothing itself.
**Date Created:** 2026-08-28
**Redesigned (overlay):** 2026-09-01
**Refined (Y-axis + ICAR annotation removed):** 2026-09-02
**Refined (Y-axis de-emphasized as secondary scale):** 2026-09-03
**Fixed (stray legend numbers - root cause was ggdist, not our aes mapping):** 2026-09-03

## 1. Hypotheses
* Not a hypothesis-testing analysis. Produces a single figure comparing the posterior
  "with ADHD mean / without ADHD mean" ratio across all nine already-fit regression
  analyses, so the size and certainty of the ADHD-group effect can be read off a shared
  axis across measures.
* **Redesigned from a stacked ridgeline (one row per measure) into a single overlay**:
  every distribution now sits at the same y = 0 baseline, distinguished only by colour
  and transparency, so each measure's x-position - the actual result being compared - is
  directly comparable rather than separated by row. The underlying draws, medians, and
  credible intervals are unchanged from the ridgeline version; only the layering/display
  changed, per the user's explicit request.

## 2. Variables
* **Outcome:** `ratio` - each sibling's posterior draws of (with-ADHD group mean /
  without-ADHD group mean), read from that sibling's `artifacts/posterior_draws.rds$ratio`.
* **Grouping variable / legend:** `measure` - the 9 source instruments, in the exact order
  and colour the user specified (ICAR first, black; the other 8 each a distinct
  colorblind-safe Okabe-Ito colour):

  | Measure label | Source folder | Colour |
  |---|---|---|
  | ICAR | `analysis/icar_regression_analysis/` | black (`#000000`) |
  | WURS | `analysis/wurs_regression_analysis/` | `#332288` |
  | ASRS | `analysis/asrs_regression_analysis/` | `#117733` |
  | BDI | `analysis/bdi_regression_analysis/` | `#44AA99` |
  | PQ-B | `analysis/pqb_regression_analysis/` | `#88CCEE` |
  | STAI-Trait | `analysis/stai_trait_regression_analysis/` | `#DDCC77` |
  | OCI-R | `analysis/ocir_regression_analysis/` | `#CC6677` |
  | STAI-State | `analysis/stai_state_regression_analysis/` | `#AA4499` |
  | AQ | `analysis/aq_regression_analysis/` | `#882255` |

* **Excluded:** PATAS was originally planned as a 10th measure, but its analysis folder
  (`analysis/patas_regression_analysis/`) has since been deleted from disk (confirmed
  deliberate by the user), so it is not read and does not appear in the comparison.

## 3. Note on ICAR
ICAR's ratio posterior has pd (probability of direction) = 73.58% - weak, inconclusive
evidence, versus pd = 100% for every other measure here. ICAR is also a cognitive-ability
score (higher = better), unlike the other eight symptom-severity scores. In the overlay
redesign it gets identical treatment to the other 8 measures (same alpha, same layer
type) except its colour (black, per the user's request). The `pd` text annotation from
the ridgeline version was removed at the user's request (2026-09-02) - it was a leftover
from the stacked-row layout and no longer belonged on the combined overlay figure. The
underlying `pd`/median computation for ICAR was removed from `prep_ratio_plot_layout.R`
along with it, since nothing else in this figure uses it.

## 4. Legend
* A small solid colored dot per measure (not a shaded density-swatch key), built from a
  dedicated invisible legend-only layer so the automatic ggplot legend doesn't merge the
  density fill/outline with the interval-segment glyphs into a cluttered key.

## 5. Axis
* **X-axis:** shared window across all 9 measures - central 98% mass of the pooled draws
  (with modest padding), always keeping x = 1 (the ratio's null value) visible with a
  margin. Replaces the ridgeline's ~20%-of-full-range padding, now computed once jointly
  rather than needing the wider ridgeline layout compression.
* **Y-axis (added 2026-09-02):** each measure's density curve is computed directly with
  `stats::density()` rather than `ggdist::stat_slab`'s internal thickness aesthetic, which
  by default normalizes each group's peak height independently - that would have hidden
  real information (a narrower posterior legitimately has a taller peak) and was producing
  a stray, incorrectly-positioned numeric axis under the legend. Plotting the raw density
  values directly gives one shared, un-rescaled y-axis ("Posterior density") on the left,
  with a small number of clean `pretty()`-generated tick breaks sized to the tallest curve
  actually present across all 9 measures.
* **Visual hierarchy (2026-09-03):** the y-axis is mathematically correct and unaltered,
  but deliberately styled smaller/lighter/thinner (`grey50`-`grey65`, small text) than the
  x-axis (`grey20`-`grey30`, larger text), so it reads as a secondary reference scale
  rather than implying that a taller peak means a "larger" or "more important" Mean Ratio.
  The x-axis - the actual variable of interest - and its x = 1 dashed reference line
  remain the figure's primary visual anchor.

## 6. Note on a fixed rendering bug
A stray, incorrectly-positioned small guide box ("-0.900" to "-0.800", 0.025 apart, with
its own micro-title) kept appearing under the legend across three rounds of fixes, each
confirmed against a user screenshot.
* Round 1 hypothesis (wrong): `ggdist::stat_slab`'s internal per-group normalization -
  fixed by switching to `stats::density()` for the slab layer, which was a legitimate
  improvement (see §5) but did not remove the stray box.
* Round 2 hypothesis (wrong): `linewidth` mapped as a *continuous* aesthetic via
  `aes(linewidth = after_stat(.width))` on `ggdist::stat_pointinterval` (needed with 9
  groups, since a fixed `linewidth = c(2, 1)` vector recycles incorrectly against 9
  measures x 2 CI widths) - `.width`'s range, `c(0.80, 0.90)`, matched the stray numbers
  exactly, but passing `linewidth` as a fixed parameter instead did not remove the box.
* Round 3, confirmed fix: `ggdist`'s point-interval geoms scale linewidth by interval
  width **internally**, as a built-in feature independent of whatever `aes()`/parameter
  values are supplied from the outside - so no external `guide = "none"` or `guides(...)`
  call could reliably suppress it. Fixed by dropping `ggdist::stat_pointinterval` (and the
  `ggdist` library entirely - no longer used anywhere in this folder) and drawing the
  point + both credible intervals with plain `geom_point()`/`geom_segment()` instead,
  using the exact same equal-tailed quantile values ggdist would have computed. No ggdist
  geom remains in the plot, so no such internal mapping can exist to leak a guide.
  Underlying medians and credible interval values are numerically identical to before;
  only the rendering mechanism changed.

## 7. Findings / Summary
* (Leave this section blank until the figure is reviewed.)

## 8. Added 2026-09-20: three forest plots (median + 95% credible interval)
Three separate figures (PDF + PNG each in `output/`, no panel tags, no legend, no observed
markers), styled after panel B of `analysis/cles_posterior/` (blue `#4477AA` dot, shape 16,
horizontal interval bar, minimal theme, dashed reference line where one applies). Each shows
the posterior median with an equal-tailed 95% credible interval (2.5%-97.5% quantiles). Draws
are read directly from each domain's `artifacts/` (not from the combined-ratio outputs above).
Row order, top to bottom: AQ, ASRS, WURS, BDI, OCI-R, PQ-B, STAI-State, STAI-Trait, ICAR.

| Figure | Files | Measures | Quantity | Axis |
|---|---|---|---|---|
| Mean ratio | `forest_ratio` | 9 | `posterior_draws.rds$ratio` (with-ADHD mean / without-ADHD mean) | sized to medians + intervals, always includes 1 (5% padding); dashed line at 1; label "with ADHD mean / without ADHD mean" |
| % above cutoff, with ADHD | `forest_pct_above_cutoff_adhd` | 8 (ICAR has no cutoff) | `1 - pnorm(cutoff, mean = draws$adhd, sd = sigma)` | 0 to 1 (proportion); no reference line |
| % above cutoff, without ADHD | `forest_pct_above_cutoff_td` | 8 | same, with `draws$td` | 0 to 1 (proportion); no reference line |

* **Cutoffs** (confirmed identical to each domain's `code/summarize_cutoff_proportions.R`):
  AQ 32, ASRS 40, WURS 36, BDI 14, OCI-R 21, PQ-B 7, STAI-State 40, STAI-Trait 44.
* **Model-implied proportion:** Gaussian, using `sigma` from `as_draws_df(model_fit)$sigma`,
  paired index-for-index with the `posterior_draws.rds` group draws, exactly as in the sibling
  scripts.
* **Scripts:** `summarize_forest_intervals.R` -> `artifacts/forest_intervals.rds`;
  `build_forest_plots.R` -> `artifacts/forest_plots.rds`; `export_forest_plots.R` -> `output/`.
  `main.R` gained `library(brms)` and `library(posterior)` for the sigma draws.
* **Assumptions tagged in code:** 5% x-axis padding on the ratio plot; x-labels of the two
  cutoff plots.

## 9. Added 2026-09-20: mean-ratio summary table
Table of the mean ratio (with-ADHD mean / without-ADHD mean) for all 9 measures, filtered to
`quantity == "ratio"` from `artifacts/forest_intervals.rds` (no draws recomputed). Columns:
Measure, Median ratio, 95% CrI Lower, 95% CrI Upper (2.5%-97.5% quantiles), rounded to 3
decimals. Rows follow the forest-plot order: AQ, ASRS, WURS, BDI, OCI-R, PQ-B, STAI-State,
STAI-Trait, ICAR. Saved as `output/ratio_summary_table.csv` and a Markdown copy
`output/ratio_summary_table.md`; script `summarize_ratio_table.R` (step 8 in `main.R`, which
gained `library(knitr)` for `kable()`).

## 10. Added 2026-10-28: full-name copies of all four plots

Step 9 (`code/export_full_name_plots.R`) reloads the four finished plots from
`artifacts/` and writes relabelled copies to `output/full_names/` (same file
names, PDF + PNG, 10 x 8 in, 300 dpi). Only the displayed measure labels change.
The forest plots change on the y-axis and `ratio_comparison` changes in its
legend. Data, order and colours are unchanged, and the originals in `output/`
are not touched. `output/full_names/` is a researcher-approved exception to the
no-subfolders-in-output rule.

| Abbreviation | Full name |
|---|---|
| WURS | Childhood ADHD symptoms |
| ASRS | Adult ADHD symptoms |
| BDI | Depressive symptoms |
| PQ-B | Psychotic-like experiences |
| STAI-Trait | Trait anxiety |
| STAI-State | State anxiety |
| OCI-R | Obsessive-compulsive symptoms |
| AQ | Autistic traits |
| ICAR | General cognitive ability |

## 11. Added 2026-11-10: mean difference and mean ratio table (90% credible intervals)

Step 10 (`code/summarize_diff_ratio_table.R`) reads the 4,000 posterior draws of the mean difference (with ADHD − without ADHD, raw score points) and the mean ratio (with ADHD / without ADHD) from each of the 9 sibling `*_regression_analysis/artifacts/posterior_draws.rds` files. For each measure it reports the median and the 90% equal-tailed credible interval (5th and 95th percentiles), labelled "Full name (abbreviation)", and writes `output/diff_ratio_table.csv` and `.md`. Nothing is refit. Its ratio columns are identical to `ratio_summary_table`. Differences are on each measure's own scale and are not comparable across measures.

## 12. Changed 2026-11-10: `ratio_summary_table` now uses 90% credible intervals

At the user's request, `code/summarize_ratio_table.R` (step 8) now reads the ratio draws straight from each sibling's `posterior_draws.rds` and reports the median with a 90% equal-tailed credible interval (5th and 95th percentiles), in columns `90% CrI Lower` / `90% CrI Upper`. This replaces the 95% intervals described in section 9. Labels, row order and rounding are unchanged. The forest plots still use 95% intervals from `artifacts/forest_intervals.rds`, which is no longer read by the table.

## 13. Added 2026-11-10: combined grid of all nine regression-results figures

Step 11 (`code/combine_regression_results.R`) places the nine finished `output/regression_results.png` figures from the sibling `*_regression_analysis/` folders into one 3 x 3 grid, each with a bold full-name title, e.g. "Depressive symptoms (BDI)". Order by row: WURS, ASRS, BDI / PQ-B, STAI-Trait, STAI-State / OCI-R, AQ, ICAR. The figures are copied as images and not redrawn, so each keeps its own A-D panel tags (ICAR has A-C only, with no cutoff panel). Each cell is 10 x 8 in plus a 0.5 in title strip, so the grid is 30 x 25.5 in at 300 dpi; the PDF holds the figures as 300-dpi images. It is saved as `output/regression_results_combined.pdf` and `.png`. It needs the `png` package (`install.packages("png")`). If a sibling figure is regenerated, rerun this step to update the grid.

## 14. Added 2026-11-10: difference in % above clinical cutoff (with ADHD − without ADHD)

Step 12 (`code/summarize_cutoff_diff.R`) computes, for each of the 4,000 posterior draws, the model-implied % of each group above the clinical cutoff (`1 - pnorm(cutoff, group mean, sigma)`, as in the sibling cutoff panels), and their difference in percentage points. Measures and cutoffs: WURS 36, ASRS 40, BDI 14, PQ-B 7, STAI-Trait 44, STAI-State 40, OCI-R 21, AQ 32 (ICAR has no cutoff). The AQ cutoff of 32 follows `aq_regression_analysis`; note that `analysis/auc/` lists AQ as having no established literature cutoff. The table (`output/cutoff_diff_table.csv`/`.md`) reports each group's median %, the median difference and its 90% equal-tailed credible interval, rounded to 1 decimal. The forest plot (`output/forest_cutoff_diff.pdf`/`.png`) shows the median and 90% interval per measure, with a dashed line at 0.

## 15. Changed 2026-11-10: cutoff-difference figure now has two panels

At the user's request, `output/forest_cutoff_diff.pdf`/`.png` (step 12) now follows the layout of `cles_posterior/output/cles_diagnostics`. Panel A shows the posterior distribution of the difference for each of the 8 measures (2 rows of 4, shared x-axis, per-measure colours from the CLES figure), with the median, 90% credible interval, a "median [lower-upper]" label and a dashed line at 0. Panel B is a forest plot of the posterior median with its 90% interval (blue dot) next to the observed difference (red triangle): the actual % of participants scoring at or above the cutoff in each group, with ADHD minus without ADHD, in the same participants each model was fit on (`df_regression.rds`). The table is unchanged. The step needs the `patchwork` package.

## 16. Added 2026-11-10: two-panel mean-ratio figure

Step 13 (`code/plot_ratio_diagnostics.R`) builds `output/ratio_diagnostics.pdf`/`.png` in the same layout as the cutoff-difference figure (section 15), for all 9 measures. Panel A shows the posterior distribution of the mean ratio (with ADHD mean / without ADHD mean) per measure (3 x 3, shared x-axis, per-measure colours, ICAR in #999933), with the median, 90% equal-tailed credible interval, a "median [lower-upper]" label and a dashed line at 1. Panel B is a forest plot of the posterior median with its 90% interval (blue dot) next to the observed ratio of the raw group means (red triangle), in the same participants each model was fit on (`df_regression.rds`).

## 17. Added 2026-11-10: combined figure (CLES, % above cutoff difference, mean ratio)

Step 14 (`code/plot_cles_panels.R`) redraws the two CLES panels from `analysis/cles_posterior/artifacts/` (`posterior_cles_draws.rds`, `observed_cles.rds`; nothing refit, that folder unchanged) in the style of steps 12-13: full names, 90% equal-tailed credible intervals, the same order and colours, dashed line at 0.5. Its medians match `cles_posterior/output/cles_summary.csv`, whose intervals are 95%. Steps 12 and 13 now also save their panels to `artifacts/cutoff_diff_panels.rds` and `artifacts/ratio_diagnostics_panels.rds`. Step 15 (`code/assemble_combined_diagnostics.R`) combines the six panels into `output/combined_diagnostics.pdf`/`.png` (16 x 18 in, 300 dpi): three rows titled "Common language effect size (CLES)", "Difference in % above clinical cutoff" and "Mean ratio", each with the distributions on the left and posterior vs. observed on the right, tagged A-F. Label positions in panel A are stored in each panel's data so the panels keep their own labels when reused. `main.R` now also loads `grid`, which step 11 already needed.

## 18. Added 2026-11-10: "% above cutoff" forest plots side by side

Step 16 (`code/combine_cutoff_forest_plots.R`) places the two full-name forest plots of the proportion above the clinical cutoff side by side: A = with ADHD, B = without ADHD. They are taken from `artifacts/forest_plots.rds` and relabelled exactly as in step 9, so they look the same as the single plots in `output/full_names/` (95% equal-tailed credible intervals, x-axis 0-1). Saved as `output/full_names/forest_pct_above_cutoff_side_by_side.pdf`/`.png`, 16 x 8 in, 300 dpi.

## 19. Changed 2026-11-10: side-by-side "% above cutoff" plots now use 90% intervals

At the user's request, step 16 now recomputes the proportion above the cutoff per draw from the 8 sibling folders' `posterior_draws.rds` and `model_fit.rds` (same calculation as `summarize_forest_intervals.R`), and shows the median with a 90% equal-tailed credible interval. Styling, labels (names only), order and size are unchanged. The single forest plots and `artifacts/forest_intervals.rds` keep their 95% intervals.
