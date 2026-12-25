// -----------------------------------------------------------------------------
// Bayesian hierarchical model for the county-level prevalence of opioid misuse
// Equation and section numbers refer to Feng, Chen, Griffin, Bao.
// Statistics in Medicine 2026; 45: e70707.
// -----------------------------------------------------------------------------

data {
  int<lower=1> nc;                             // number of counties
  int<lower=1> S;                              // number of states
  array[nc] int<lower=1, upper=S> state_id;    // state of each county
  vector<lower=0>[nc] N_i;                     // population
  matrix[nc, 5] X;                             // standardized covariates

  // Opioid overdose deaths; 0 = suppressed (9 or fewer)
  array[nc] int<lower=0> D_i;

  // Existing county-level estimates of the number of people with OUD
  array[nc] int<lower=0, upper=2> source;      // 0 = none, 1 = Massachusetts, 2 = Kentucky
  vector<lower=0>[nc] hat_O_i_co;              // estimate
  vector<lower=0>[nc] epsilon_i_co;            // standard deviation (Massachusetts)

  // State-level NSDUH estimates of the number of people with opioid misuse
  vector<lower=0>[S] hat_O_s_st;               // estimate
  vector<lower=0>[S] epsilon_s_st;             // standard deviation

  // NSDUH counts of people with OUD and with opioid misuse (Massachusetts, Kentucky)
  array[2] int<lower=0> Q_OUD;
  array[2] int<lower=0> Q_misuse;
}

transformed data {
  vector[S] sum_N = rep_vector(0, S);          // population of each state
  for (j in 1:nc) sum_N[state_id[j]] += N_i[j];
}

parameters {
  real beta_0_p;                               // intercepts
  real beta_0_m;

  vector[S] alpha_p_intercept;                 // state-level random intercepts
  vector[S] alpha_m_intercept;
  real<lower=0> sigma_p_intercept;
  real<lower=0> sigma_m_intercept;

  // Horseshoe+ prior of the coefficients, in a rescaled form that is equivalent
  // to Section 3.2 and easier to sample (nu is zeta in the paper)
  vector[5] u_p;
  vector[5] u_m;
  vector<lower=0>[5] lambda_raw_p;
  vector<lower=0>[5] lambda_raw_m;
  vector<lower=0>[5] nu_p;
  vector<lower=0>[5] nu_m;
  real<lower=0> tau_p;
  real<lower=0> tau_m;

  real<lower=0> gamma;                         // multiplier of the NSDUH estimates
  vector<lower=0, upper=1>[2] r_co;            // proportion of opioid misuse that is OUD
  real<lower=0> sd_ky_est;                     // standard deviation of the Kentucky estimates
}

transformed parameters {
  vector[5] lambda_p = tau_p * nu_p .* lambda_raw_p;
  vector[5] lambda_m = tau_m * nu_m .* lambda_raw_m;
  vector[5] beta_p = u_p .* sqrt(lambda_p);    // coefficients
  vector[5] beta_m = u_m .* sqrt(lambda_m);

  // Prevalence of opioid misuse, Equation (9), and overdose mortality rate, Equation (10)
  vector[nc] p_arr = inv_logit(beta_0_p + alpha_p_intercept[state_id] + X * beta_p);
  vector[nc] m_arr = inv_logit(beta_0_m + alpha_m_intercept[state_id] + X * beta_m);

  // Prevalence of opioid misuse in each state
  vector[S] p_state = rep_vector(0, S);
  for (j in 1:nc) p_state[state_id[j]] += p_arr[j] * N_i[j] / sum_N[state_id[j]];
}

model {
  // Priors, Section 3.2
  beta_0_p ~ normal(0, 10);
  beta_0_m ~ normal(0, 10);
  alpha_p_intercept ~ normal(0, sigma_p_intercept);
  alpha_m_intercept ~ normal(0, sigma_m_intercept);
  sigma_p_intercept ~ normal(0, 10);
  sigma_m_intercept ~ normal(0, 10);
  gamma ~ normal(0, 10);
  r_co ~ normal(0, 10);
  sd_ky_est ~ normal(0, 10);

  u_p ~ normal(0, sqrt(lambda_p));             // beta_p ~ normal(0, lambda_p)
  u_m ~ normal(0, sqrt(lambda_m));
  lambda_raw_p ~ cauchy(0, 1);                 // lambda_p ~ half-Cauchy(0, tau_p * nu_p)
  lambda_raw_m ~ cauchy(0, 1);
  nu_p ~ cauchy(0, 1);
  nu_m ~ cauchy(0, 1);
  tau_p ~ cauchy(0, 1);
  tau_m ~ cauchy(0, 1);

  // Proportion of opioid misuse that is OUD, Equation (4)
  Q_OUD ~ binomial(Q_misuse, r_co);

  for (j in 1:nc) {
    // Overdose deaths, Equations (3) and (11)
    real mean_D = N_i[j] * p_arr[j] * m_arr[j];
    if (D_i[j] > 0) {
      D_i[j] ~ poisson(mean_D);
    } else {
      target += poisson_lcdf(9 | mean_D);
    }

    // Existing county-level estimates, Equations (5) and (6)
    if (source[j] > 0) {
      real m = p_arr[j] * r_co[source[j]];
      real s = source[j] == 1 ? epsilon_i_co[j] / N_i[j] : sd_ky_est;
      real log_sigma = sqrt(log(1 + (s / m)^2));
      real log_mu = log(m) - 0.5 * log_sigma^2;
      hat_O_i_co[j] / N_i[j] ~ lognormal(log_mu, log_sigma);
    }
  }

  for (s in 1:S) {
    // State-level NSDUH estimates, Equations (7) and (8)
    real m = gamma * p_state[s];
    real log_sigma = sqrt(log(1 + (epsilon_s_st[s] / sum_N[s] / m)^2));
    real log_mu = log(m) - 0.5 * log_sigma^2;
    hat_O_s_st[s] / sum_N[s] ~ lognormal(log_mu, log_sigma);
  }
}
