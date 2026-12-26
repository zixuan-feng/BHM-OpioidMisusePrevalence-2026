# SIM paper repository, version 2: notes before you upload

25 December 2026. For Zixuan only, not for GitHub. The 11 files in `upload_to_github/` are the whole repository. Nothing in `BHM_R1` was changed, and the first version is still in `SIM_paper_repository_2026-12-25/`.

## 1. What is new

| File | Compared with the first version |
|---|---|
| `code_3_maps.R` | New. Draws the two maps of Figure 3 |
| `result_1_parameters.csv` | New. Table 1 with more decimals |
| `result_2_county_estimates.csv` | New. Your `Supplementary File_updated.csv`, unchanged |
| `result_3_map_prevalence.png` | New. Figure 3a, your `map_mean_95cri_v3_update.png`, unchanged |
| `result_4_map_sd.png` | New. Figure 3b, your `map_misuse_sd_v4_update.png`, unchanged |
| `code_2_fit_model.R` | Replaced. Data and model fit are the same; it now saves Table 1 with its labels, and the US estimate is out |
| `README.md` | Replaced |
| `LICENSE`, `code_1_model.stan`, `data_1_county_input_data.csv`, `data_2_state_input_data.csv` | Unchanged |

Drag all 11 files into GitHub's upload page, whether or not the first 6 are already there. Files with the same name are replaced.

The scripts save files that start with `output_`, so the published files that start with `result_` are never overwritten. Files 1 to 4 correspond to each other. `output_5` holds the state estimates, which the paper shows in Figure A.8.

Not included, because you asked for the base case only: cross-validation, leave-one-state-out models, other priors, comparisons with North Carolina and Ohio, and the national estimate. The step from the raw sources to the two data files is described in the README, not included as code.

## 2. Can the data be public?

| Data | What the files hold | Terms of the source |
|---|---|---|
| Massachusetts county estimates, Barocas 2018 | 14 values with standard deviations | Kept by your decision of 25 December ("Keep them, they are public") |
| Kentucky county estimates, Thompson 2023 | 120 values, adjusted for age | The county rates are in Supplemental Table 1 of the article (I did not compare them one by one) |
| Overdose deaths, CDC WONDER | 615 counts of 10 or more; 2517 empty cells | Counts of 9 or fewer may not be published. The file has none |
| Smoking, college, unemployment, physicians, County Health Rankings | 4 columns | Personal or non-profit use, with the citation that is in the README. Your AAAI-25 repository has such columns too |
| Population (Census), dispensing rates (CDC), state survey estimates (NSDUH) | 1 column, 1 column, the state file | US government data, public |
| Table 1, county estimates, maps | 4 result files | Your article, open access under the Creative Commons Attribution License |

I assume that `Supplementary File_updated.csv` is the file that is online with the article. It equals the published fit in all 3132 counties; I did not open the journal's copy.

## 3. Where the repository differs from the paper

The files hold exactly what the published fit used. Readers can now see these points.

| Repository | Paper |
|---|---|
| A dispensing rate of 0 also stands for the 174 counties without a reported rate (README) | Section 4.1: fewer than 0.5% of the counties have missing values, replaced by the state mean |
| Population aged 10 or older; the Census groups start at 10 to 14 years (README) | Section 4.1: 11 or older |
| The single Massachusetts estimate for Dukes and Nantucket is divided by population, 558 and 335 people (README) | Not mentioned |
| 10 areas of the maps have no estimate and are hatched like the uncertain counties, for example the District of Columbia (README, `code_3_maps.R`) | Figure 3 calls all hatched areas "High uncertainty (top 1% SD)" |

The first point is the one that matters. With the state mean in place of the zeros, a refit raises the estimates of these counties by 14% to 43%; every other county changes by at most 0.37 percentage points (`CODE_REVIEW.md` of 23 December, point 3a). The base case in this repository is the published one, with the zeros.

## 4. What I rewrote in the code

- `code_1_model.stan` replaces `full_model_R1_LN_2states_final.stan`. The 6 county groups with 6 copies of the likelihood are now 1 loop with the equation numbers of the paper, the survey counts come from the data file, and the horseshoe+ prior is in an equivalent form that is easier to sample. At 195 random parameter values the difference of the 2 log densities is constant to 2e-9, so the posterior is the same.
- `code_2_fit_model.R` replaces `R2_fit_rescale_KY_data.R`. It reads the 2 data files, which hold the prepared input of the published fit.
- `code_3_maps.R` replaces `R2_plot_map_update.R` and `R1_plotting_sd_v3.R`. It needs 4 packages instead of 7 and leaves out `coord_sf(crs = 5070)`, which has no effect on these layers.

## 5. Test run

I ran `code_2_fit_model.R` once in full, from a folder with only the model and data files (4 chains of 2000 iterations, 38 minutes on 4 cores in the cloud). The largest R-hat is 1.003, the smallest effective sample size is 1044 for the parameters of Table 1 and 1578 for the county and state estimates, and 7 of 4000 draws are divergent (784 of 10,000 in the saved published fit). Afterwards I only changed how the parameter table is printed on the screen. `code_3_maps.R` then drew both maps from the saved county estimates, with R 4.4.3 and ggplot2 3.5.1 and with R 4.6.2 and ggplot2 4.0.5.

| Check | Result |
|---|---|
| Parameters of the test run | The means of all 18 parameters agree with the published fit within 0.09 posterior standard deviations, and the same ones have an asterisk |
| County estimates of the test run | The means differ from the published ones by at most 0.21 percentage points (median 0.01) |
| Maps of the test run | Same pattern as Figure 3; 31 of the 32 most uncertain counties are the same |
| Maps drawn from `result_2_county_estimates.csv` | Same as Figure 3, apart from the font of the legend |
| `result_1_parameters.csv` | Rounds to every number printed in Table 1 |
| `result_3_map_prevalence.png`, `result_4_map_sd.png` | The maps printed in the PDF of the article |
