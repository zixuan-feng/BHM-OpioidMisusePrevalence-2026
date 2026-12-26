# ------------------------------------------------------------------------------
# Purpose:   Fit the Bayesian hierarchical model and save the base case results:
#            the model parameters (Table 1) and the estimated prevalence of
#            opioid misuse by county and by state
# Input:     code_1_model.stan
#            data_1_county_input_data.csv
#            data_2_state_input_data.csv
# Output:    output_1_parameters.csv
#            output_2_county_estimates.csv
#            output_5_state_estimates.csv
# Sampler:   4 chains of 2,000 iterations (1,000 burn-in), seed 11478
# Run time:  about 40 minutes with 4 cores
# ------------------------------------------------------------------------------

library(rstan)
options(mc.cores = 4)

# 1. Input data ----------------------------------------------------------------

county <- read.csv("data_1_county_input_data.csv")
state  <- read.csv("data_2_state_input_data.csv")

covariates <- c("opioid_dispensing_rate", "adult_smoking", "some_college",
                "unemployment", "primary_care_physicians")

# States with existing county-level estimates, in the order used by the model
reference <- match(c("MA", "KY"), state$state)

stan_data <- list(
  nc           = nrow(county),
  S            = nrow(state),
  state_id     = match(county$state, state$state),
  N_i          = county$population,
  X            = scale(county[, covariates]),
  D_i          = ifelse(is.na(county$overdose_deaths), 0, county$overdose_deaths),
  source       = ifelse(is.na(county$oud_estimate), 0, match(county$state, c("MA", "KY"))),
  hat_O_i_co   = ifelse(is.na(county$oud_estimate), 0, county$oud_estimate),
  epsilon_i_co = ifelse(is.na(county$oud_sd), 0, county$oud_sd),
  hat_O_s_st   = state$misuse_estimate,
  epsilon_s_st = state$misuse_sd,
  Q_OUD        = state$count_oud[reference],
  Q_misuse     = state$count_misuse[reference]
)

# 2. Model fit -----------------------------------------------------------------

init_values <- list(
  beta_0_p = -2, alpha_p_intercept = rep(0, nrow(state)), sigma_p_intercept = 1,
  beta_0_m = -5, alpha_m_intercept = rep(0, nrow(state)), sigma_m_intercept = 1,
  u_p = rep(0, 5), lambda_raw_p = rep(1, 5), nu_p = rep(1, 5), tau_p = 1,
  u_m = rep(0, 5), lambda_raw_m = rep(1, 5), nu_m = rep(1, 5), tau_m = 1,
  gamma = 0.1, r_co = c(0.63, 0.95), sd_ky_est = 0.1
)

# The paper used iter = 50000, warmup = 25000, thin = 10
fit <- stan(
  file = "code_1_model.stan", data = stan_data,
  init = list(init_values, init_values, init_values, init_values),
  chains = 4, iter = 2000, warmup = 1000, thin = 1,
  seed = 11478, control = list(adapt_delta = 0.95)
)

# 3. Model parameters, Table 1 -------------------------------------------------

posterior <- summary(fit, probs = c(0.025, 0.975), pars = c(
  "beta_0_p", "beta_p", "sigma_p_intercept",
  "beta_0_m", "beta_m", "sigma_m_intercept",
  "gamma", "r_co", "sd_ky_est"))$summary

rate_parameters <- c(
  "Fixed-effect intercept",
  "Coefficient for opioid dispensing",
  "Coefficient for adult smoking",
  "Coefficient for some college education",
  "Coefficient for unemployment",
  "Coefficient for primary care physicians",
  "Standard deviation of the random-effect intercept")

parameters <- data.frame(
  group = rep(c("Prevalence rate", "Mortality rate",
                "Existing prevalence estimates"), c(7, 7, 4)),
  parameter = c(
    rate_parameters, rate_parameters,
    "Scaling coefficient for NSDUH estimates",
    "Proportion of OUD among opioid misuse in MA",
    "Proportion of OUD among opioid misuse in KY",
    "Estimated standard deviation of KY estimates"),
  name_in_code   = rownames(posterior),
  posterior_mean = posterior[, "mean"],
  lower_95CrI    = posterior[, "2.5%"],
  upper_95CrI    = posterior[, "97.5%"],
  excludes_zero  = ifelse(posterior[, "2.5%"] > 0 | posterior[, "97.5%"] < 0, "*", ""),
  n_eff          = posterior[, "n_eff"],
  Rhat           = posterior[, "Rhat"]
)
print(parameters[, c("name_in_code", "posterior_mean", "lower_95CrI",
                     "upper_95CrI", "n_eff", "Rhat")],
      digits = 3, row.names = FALSE)
write.csv(parameters, "output_1_parameters.csv", row.names = FALSE)

# 4. Prevalence of opioid misuse by county and by state ------------------------

# Posterior draws: rows are draws, columns are counties or states
draws_county <- extract(fit, pars = "p_arr")$p_arr
draws_state  <- extract(fit, pars = "p_state")$p_state

county_estimates <- data.frame(
  county[, c("state", "fips_code", "county", "population")],
  prevalence_mean        = colMeans(draws_county),
  prevalence_median      = apply(draws_county, 2, median),
  prevalence_sd          = apply(draws_county, 2, sd),
  prevalence_lower_95CrI = apply(draws_county, 2, quantile, 0.025),
  prevalence_upper_95CrI = apply(draws_county, 2, quantile, 0.975)
)
write.csv(county_estimates, "output_2_county_estimates.csv", row.names = FALSE)

state_estimates <- data.frame(
  state = state$state,
  prevalence_mean        = colMeans(draws_state),
  prevalence_median      = apply(draws_state, 2, median),
  prevalence_sd          = apply(draws_state, 2, sd),
  prevalence_lower_95CrI = apply(draws_state, 2, quantile, 0.025),
  prevalence_upper_95CrI = apply(draws_state, 2, quantile, 0.975)
)
write.csv(state_estimates, "output_5_state_estimates.csv", row.names = FALSE)
