Code and Data Package Accompanying the Manuscript "A Bayesian Multi-State Data Integration Approach for Estimating County-Level Prevalence of Opioid Misuse in the United States"


Overview
--------
This repository contains the data and code to fit the Bayesian hierarchical model of the manuscript (Statistics in Medicine, 2026; 45: e70707, https://doi.org/10.1002/sim.70707) and to generate its base case results, the estimated prevalence of opioid misuse in 3,132 US counties in 2015. The model is written in Stan and fitted in R with the rstan package. The main components are:

- Processed input data files
- Stan model and R scripts for model fitting and for the maps
- Base case results of the manuscript: model parameters (Table 1), county-level estimates and maps (Figure 3)

To reproduce the results, download all files into one folder and run code_2_fit_model.R and then code_3_maps.R from that folder. The scripts save their results in files that start with "output". The files that start with "result" hold the published results; for example, output_1_parameters.csv corresponds to result_1_parameters.csv.

Data Files
----------
1. data_1_county_input_data.csv
   - Description: This file contains the input data of the 3,132 counties in the 50 states, one row per county.
   - state, fips_code, county: state, county FIPS code and county name.
   - population: population aged 10 years or older, 2011-2015 [1].
   - overdose_deaths: number of opioid overdose deaths in 2015 [2]. Empty if the count is suppressed (9 or fewer).
   - oud_estimate: existing estimate of the number of people with opioid use disorder (OUD) in Massachusetts in 2015 [3] and in Kentucky in 2018 [4]. Empty for all other counties. The Massachusetts source reports one estimate for Dukes and Nantucket counties, which is divided by population. The Kentucky estimates are adjusted for age as described in Section 4.1 of the manuscript.
   - oud_sd: standard deviation of oud_estimate, calculated from the reported 95% confidence interval. Empty for Kentucky, where the model estimates it.
   - opioid_dispensing_rate: opioid prescriptions dispensed per 100 people in 2015 [5]. Counties without a reported rate have the value 0.
   - adult_smoking, some_college, unemployment: proportion of adults who smoke, proportion of adults with some college education and unemployment rate, 2015 release [6]. Missing values are replaced by the state mean.
   - primary_care_physicians: primary care physicians per person, 2015 release [6]. Missing values are replaced by the state mean.

2. data_2_state_input_data.csv
   - Description: This file contains the input data of the 50 states from the National Survey on Drug Use and Health (NSDUH) [7], one row per state.
   - misuse_estimate: number of people with opioid misuse, 2015-2016 (prevalence of pain reliever use disorder plus prevalence of heroin use, multiplied by the population).
   - misuse_sd: standard deviation of misuse_estimate, calculated from the reported 95% confidence intervals (the limits of the two prevalence estimates are added).
   - count_oud, count_misuse: number of people with OUD and number of people with opioid misuse, 2021-2022. Needed only for Massachusetts and Kentucky.

Code Files
----------
1. code_1_model.stan
   - Description: Stan code of the Bayesian hierarchical model, with the equation numbers of the manuscript.

2. code_2_fit_model.R
   - Description: R script that reads the data files, fits the model and saves the model parameters (output_1_parameters.csv) and the estimated prevalence of opioid misuse by county (output_2_county_estimates.csv) and by state (output_5_state_estimates.csv, shown in Figure A.8 of the manuscript). The script takes about 40 minutes with 4 cores (R 4.3.3, rstan 2.32.5). It uses fewer iterations than the manuscript, whose settings are given in the script; the estimated prevalence of every county stays within about 0.2 percentage points of the published estimate.

3. code_3_maps.R
   - Description: R script that draws the maps of the estimated prevalence (output_3_map_prevalence.png) and of its standard deviation (output_4_map_sd.png). The script takes about 1 minute and needs the R packages ggplot2 (3.5.0 or later), ggpattern, scales and urbnmapr, which is installed from GitHub (https://github.com/UrbanInstitute/urbnmapr). It reads output_2_county_estimates.csv. To draw the maps of the manuscript without fitting the model, read result_2_county_estimates.csv instead, as noted in the script.

Result Files
----------
1. result_1_parameters.csv
   - Description: Posterior means and 95% credible intervals (CrI) of the model parameters, Table 1 of the manuscript with more decimals. The column excludes_zero has an asterisk if the 95% CrI does not cover zero.

2. result_2_county_estimates.csv
   - Description: Posterior mean, median, standard deviation and 95% CrI of the prevalence of opioid misuse in each of the 3,132 counties, as provided in the Supporting Information of the manuscript.

3. result_3_map_prevalence.png
   - Description: Map of the posterior mean of the prevalence of opioid misuse, Figure 3a of the manuscript.

4. result_4_map_sd.png
   - Description: Map of the posterior standard deviation of the prevalence, Figure 3b of the manuscript. In both maps, the 32 counties with the highest 1% standard deviation are hatched, and so are 10 areas without an estimate, such as the District of Columbia.

Data Sources
----------
1. US Census Bureau. American Community Survey, 2011-2015 5-year estimates.
2. Centers for Disease Control and Prevention. CDC WONDER, Multiple Cause of Death database.
3. Barocas JA, White LF, Wang J, et al. Estimated prevalence of opioid use disorder in Massachusetts, 2011-2015: a capture-recapture analysis. American Journal of Public Health. 2018;108(12):1675-1681.
4. Thompson K, Barocas JA, Delcher C, et al. The prevalence of opioid use disorder in Kentucky's counties: a two-year multi-sample capture-recapture analysis. Drug and Alcohol Dependence. 2023;242:109710.
5. Centers for Disease Control and Prevention. US Opioid Dispensing Rate Maps.
6. University of Wisconsin Population Health Institute. County Health Rankings & Roadmaps. www.countyhealthrankings.org.
7. Substance Abuse and Mental Health Services Administration. National Survey on Drug Use and Health, state estimates 2015-2016 and 2021-2022.

The license in this repository applies to the code. The data remain under the terms of their sources; County Health Rankings data are for personal or non-profit use. The result files are from the manuscript, which is published under the Creative Commons Attribution License.
