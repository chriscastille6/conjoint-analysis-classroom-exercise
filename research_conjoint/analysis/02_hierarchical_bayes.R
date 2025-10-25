# Hierarchical Bayesian Multinomial Logit Model
# Uses RStan for Bayesian estimation of conjoint analysis

library(tidyverse)
library(rstan)
library(mlogit)
library(yaml)

# Load analysis utilities
source("analysis/analysis_utils.R")

# Load configuration
config <- load_config("config")
study_config <- config$study
attributes_config <- config$attributes

cat("Running Hierarchical Bayesian Multinomial Logit Model...\n")

# Install and load required packages
required_packages <- c("rstan", "loo", "bayesplot")
missing_packages <- required_packages[!required_packages %in% rownames(installed.packages())]

if(length(missing_packages) > 0) {
  cat("Installing missing packages:", paste(missing_packages, collapse = ", "), "\n")
  install.packages(missing_packages, repos = "https://cloud.r-project.org")
}

suppressPackageStartupMessages({
  library(rstan)
  library(loo)
  library(bayesplot)
})

# Set Stan options
options(mc.cores = parallel::detectCores())
rstan_options(auto_write = TRUE)

# Load data
if (!file.exists("analysis/analysis_data.csv")) {
  stop("Analysis data not found. Please run 01_data_preparation.R first.")
}

analysis_data <- read_csv("analysis/analysis_data.csv")
choice_data <- read_csv("analysis/choice_data.csv")

cat("Loaded analysis data with", nrow(analysis_data), "observations\n")
cat("Number of respondents:", length(unique(analysis_data$respondent_id)), "\n")
cat("Number of tasks:", length(unique(analysis_data$task_id)), "\n")

# Prepare data for Stan
prepare_stan_data <- function(analysis_data, attributes_config) {
  # Get attribute names
  attr_names <- names(attributes_config$attributes)
  
  # Create design matrix (effects-coded)
  design_vars <- c()
  
  for (attr_name in attr_names) {
    attr_config <- attributes_config$attributes[[attr_name]]
    
    if (attr_config$type == "continuous") {
      design_vars <- c(design_vars, attr_name)
    } else if (attr_config$type == "categorical") {
      levels <- attr_config$levels
      if (length(levels) == 2) {
        # Binary coding
        design_vars <- c(design_vars, paste0(attr_name, "_", levels[2]))
      } else {
        # Effects coding
        for (i in 1:(length(levels) - 1)) {
          design_vars <- c(design_vars, paste0(attr_name, "_", levels[i]))
        }
      }
    }
  }
  
  # Create design matrix
  X <- analysis_data %>%
    select(all_of(design_vars)) %>%
    as.matrix()
  
  # Add intercept
  X <- cbind(1, X)
  colnames(X)[1] <- "intercept"
  
  # Create choice vector
  y <- analysis_data$choice_indicator
  
  # Create respondent indices
  respondent_ids <- as.numeric(factor(analysis_data$respondent_id))
  
  # Create task indices
  task_ids <- as.numeric(factor(analysis_data$resp_task_id))
  
  # Create alternative indices
  alt_ids <- analysis_data$alternative_id
  
  # Get dimensions
  N <- nrow(analysis_data)  # Total observations
  J <- length(unique(analysis_data$respondent_id))  # Number of respondents
  K <- ncol(X)  # Number of parameters
  T <- length(unique(analysis_data$resp_task_id))  # Number of choice tasks
  
  # Create choice sets (which alternatives are in each task)
  choice_sets <- analysis_data %>%
    group_by(resp_task_id) %>%
    summarise(
      n_alternatives = n(),
      alternatives = list(alternative_id),
      .groups = "drop"
    )
  
  # Create choice set matrix
  max_alts <- max(choice_sets$n_alternatives)
  choice_set_matrix <- matrix(0, nrow = T, ncol = max_alts)
  
  for (i in 1:nrow(choice_sets)) {
    task_id <- choice_sets$resp_task_id[i]
    alts <- choice_sets$alternatives[[i]]
    choice_set_matrix[i, 1:length(alts)] <- alts
  }
  
  # Create choice matrix (which alternative was chosen in each task)
  choice_matrix <- analysis_data %>%
    filter(choice_indicator == 1) %>%
    select(resp_task_id, alternative_id) %>%
    arrange(resp_task_id)
  
  # Fill choice matrix
  chosen_alt <- rep(0, T)
  for (i in 1:nrow(choice_matrix)) {
    task_id <- choice_matrix$resp_task_id[i]
    alt_id <- choice_matrix$alternative_id[i]
    chosen_alt[task_id] <- alt_id
  }
  
  # Stan data list
  stan_data <- list(
    N = N,
    J = J,
    K = K,
    T = T,
    max_alts = max_alts,
    X = X,
    y = y,
    respondent_id = respondent_ids,
    task_id = task_ids,
    alt_id = alt_ids,
    choice_set = choice_set_matrix,
    chosen_alt = chosen_alt,
    n_alts_per_task = choice_sets$n_alternatives
  )
  
  return(stan_data)
}

# Create Stan model
create_stan_model <- function() {
  stan_model_code <- "
  data {
    int<lower=1> N;  // Total observations
    int<lower=1> J;  // Number of respondents
    int<lower=1> K;  // Number of parameters
    int<lower=1> T;  // Number of choice tasks
    int<lower=1> max_alts;  // Maximum alternatives per task
    
    matrix[N, K] X;  // Design matrix
    vector[N] y;  // Choice indicator
    
    array[N] int<lower=1, upper=J> respondent_id;  // Respondent indices
    array[N] int<lower=1, upper=T> task_id;  // Task indices
    array[N] int<lower=1, upper=max_alts> alt_id;  // Alternative indices
    
    array[T, max_alts] int<lower=0, upper=max_alts> choice_set;  // Choice sets
    array[T] int<lower=1, upper=max_alts> chosen_alt;  // Chosen alternatives
    array[T] int<lower=1, upper=max_alts> n_alts_per_task;  // Number of alternatives per task
  }
  
  parameters {
    matrix[J, K] beta;  // Individual-level parameters
    vector[K] mu;  // Population mean
    cov_matrix[K] Sigma;  // Population covariance
  }
  
  model {
    // Priors
    mu ~ normal(0, 10);
    Sigma ~ inv_wishart(K + 1, diag_matrix(rep_vector(1, K)));
    
    // Hierarchical structure
    for (j in 1:J) {
      beta[j] ~ multi_normal(mu, Sigma);
    }
    
    // Likelihood
    for (n in 1:N) {
      y[n] ~ bernoulli_logit(X[n] * beta[respondent_id[n]]);
    }
  }
  
  generated quantities {
    vector[T] log_lik;  // Log-likelihood for model comparison
    vector[J] respondent_log_lik;  // Respondent-level log-likelihood
    
    // Calculate log-likelihood
    for (t in 1:T) {
      vector[n_alts_per_task[t]] utilities;
      vector[n_alts_per_task[t]] choice_probs;
      
      for (a in 1:n_alts_per_task[t]) {
        int alt_idx = choice_set[t, a];
        if (alt_idx > 0) {
          // Find observation for this task-alternative
          int obs_idx = 0;
          for (n in 1:N) {
            if (task_id[n] == t && alt_id[n] == a) {
              obs_idx = n;
              break;
            }
          }
          if (obs_idx > 0) {
            utilities[a] = X[obs_idx] * beta[respondent_id[obs_idx]];
          } else {
            utilities[a] = 0;
          }
        } else {
          utilities[a] = 0;
        }
      }
      
      choice_probs = softmax(utilities);
      log_lik[t] = log(choice_probs[chosen_alt[t]]);
    }
    
    // Respondent-level log-likelihood
    for (j in 1:J) {
      respondent_log_lik[j] = 0;
      for (n in 1:N) {
        if (respondent_id[n] == j) {
          respondent_log_lik[j] += bernoulli_logit_lpmf(y[n] | X[n] * beta[j]);
        }
      }
    }
  }
  "
  
  return(stan_model_code)
}

# Fit Stan model
fit_stan_model <- function(stan_data, stan_model_code) {
  cat("Compiling Stan model...\n")
  
  # Compile model
  stan_model <- stan_model(model_code = stan_model_code)
  
  cat("Sampling from posterior...\n")
  
  # Set sampling parameters
  n_chains <- study_config$bayesian$n_chains
  n_iter <- study_config$bayesian$n_iter
  n_warmup <- study_config$bayesian$n_warmup
  adapt_delta <- study_config$bayesian$adapt_delta
  max_treedepth <- study_config$bayesian$max_treedepth
  
  # Fit model
  stan_fit <- sampling(
    stan_model,
    data = stan_data,
    chains = n_chains,
    iter = n_iter,
    warmup = n_warmup,
    cores = n_chains,
    control = list(
      adapt_delta = adapt_delta,
      max_treedepth = max_treedepth
    ),
    refresh = 100
  )
  
  return(stan_fit)
}

# Extract results from Stan fit
extract_stan_results <- function(stan_fit, stan_data, attributes_config) {
  cat("Extracting results from Stan fit...\n")
  
  # Extract posterior samples
  posterior_samples <- extract(stan_fit)
  
  # Get parameter names
  param_names <- names(posterior_samples)
  
  # Extract individual-level parameters
  beta_samples <- posterior_samples$beta
  mu_samples <- posterior_samples$mu
  Sigma_samples <- posterior_samples$Sigma
  
  # Get dimensions
  n_iterations <- dim(beta_samples)[1]
  n_respondents <- dim(beta_samples)[2]
  n_params <- dim(beta_samples)[3]
  
  # Create parameter names
  param_names <- c("intercept")
  for (attr_name in names(attributes_config$attributes)) {
    attr_config <- attributes_config$attributes[[attr_name]]
    
    if (attr_config$type == "continuous") {
      param_names <- c(param_names, attr_name)
    } else if (attr_config$type == "categorical") {
      levels <- attr_config$levels
      if (length(levels) == 2) {
        param_names <- c(param_names, paste0(attr_name, "_", levels[2]))
      } else {
        for (i in 1:(length(levels) - 1)) {
          param_names <- c(param_names, paste0(attr_name, "_", levels[i]))
        }
      }
    }
  }
  
  # Calculate posterior means and credible intervals
  beta_means <- apply(beta_samples, c(2, 3), mean)
  beta_lower <- apply(beta_samples, c(2, 3), quantile, 0.025)
  beta_upper <- apply(beta_samples, c(2, 3), quantile, 0.975)
  
  mu_means <- apply(mu_samples, 2, mean)
  mu_lower <- apply(mu_samples, 2, quantile, 0.025)
  mu_upper <- apply(mu_samples, 2, quantile, 0.975)
  
  # Create results data frames
  individual_results <- data.frame(
    respondent_id = rep(1:n_respondents, each = n_params),
    parameter = rep(param_names, n_respondents),
    mean = as.vector(beta_means),
    lower = as.vector(beta_lower),
    upper = as.vector(beta_upper)
  )
  
  population_results <- data.frame(
    parameter = param_names,
    mean = mu_means,
    lower = mu_lower,
    upper = mu_upper
  )
  
  # Calculate convergence diagnostics
  rhat_values <- rhat(stan_fit)
  ess_values <- ess_bulk(stan_fit)
  
  convergence_diagnostics <- data.frame(
    parameter = names(rhat_values),
    rhat = as.vector(rhat_values),
    ess_bulk = as.vector(ess_values)
  )
  
  # Check convergence
  max_rhat <- max(rhat_values, na.rm = TRUE)
  min_ess <- min(ess_values, na.rm = TRUE)
  
  convergence_status <- list(
    converged = max_rhat < study_config$bayesian$rhat_threshold && 
                min_ess > study_config$bayesian$ess_threshold,
    max_rhat = max_rhat,
    min_ess = min_ess,
    rhat_threshold = study_config$bayesian$rhat_threshold,
    ess_threshold = study_config$bayesian$ess_threshold
  )
  
  return(list(
    individual_results = individual_results,
    population_results = population_results,
    convergence_diagnostics = convergence_diagnostics,
    convergence_status = convergence_status,
    posterior_samples = posterior_samples,
    stan_fit = stan_fit
  ))
}

# Create diagnostic plots
create_diagnostic_plots <- function(stan_results, output_dir = "outputs/figures") {
  if (!dir.exists(output_dir)) {
    dir.create(output_dir, recursive = TRUE)
  }
  
  plots <- list()
  
  # Trace plots
  trace_plot <- mcmc_trace(stan_results$stan_fit, pars = c("mu", "Sigma"))
  plots$trace_plot <- trace_plot
  
  # Posterior distributions
  posterior_plot <- mcmc_hist(stan_results$stan_fit, pars = c("mu", "Sigma"))
  plots$posterior_plot <- posterior_plot
  
  # Rhat plot
  rhat_plot <- mcmc_rhat(stan_results$stan_fit)
  plots$rhat_plot <- rhat_plot
  
  # ESS plot
  ess_plot <- mcmc_ess(stan_results$stan_fit)
  plots$ess_plot <- ess_plot
  
  # Save plots
  ggsave(file.path(output_dir, "trace_plot.png"), trace_plot, width = 10, height = 8, dpi = 300)
  ggsave(file.path(output_dir, "posterior_plot.png"), posterior_plot, width = 10, height = 8, dpi = 300)
  ggsave(file.path(output_dir, "rhat_plot.png"), rhat_plot, width = 10, height = 6, dpi = 300)
  ggsave(file.path(output_dir, "ess_plot.png"), ess_plot, width = 10, height = 6, dpi = 300)
  
  return(plots)
}

# Main analysis function
run_hierarchical_bayes <- function(output_dir = "outputs") {
  cat("Starting Hierarchical Bayesian Analysis...\n")
  
  # Prepare Stan data
  stan_data <- prepare_stan_data(analysis_data, attributes_config)
  
  # Create Stan model
  stan_model_code <- create_stan_model()
  
  # Fit model
  stan_fit <- fit_stan_model(stan_data, stan_model_code)
  
  # Extract results
  stan_results <- extract_stan_results(stan_fit, stan_data, attributes_config)
  
  # Create diagnostic plots
  diagnostic_plots <- create_diagnostic_plots(stan_results, file.path(output_dir, "figures"))
  
  # Save results
  if (!dir.exists(output_dir)) {
    dir.create(output_dir, recursive = TRUE)
  }
  
  # Save individual results
  write_csv(stan_results$individual_results, file.path(output_dir, "tables", "individual_results.csv"))
  
  # Save population results
  write_csv(stan_results$population_results, file.path(output_dir, "tables", "population_results.csv"))
  
  # Save convergence diagnostics
  write_csv(stan_results$convergence_diagnostics, file.path(output_dir, "tables", "convergence_diagnostics.csv"))
  
  # Save convergence status
  writeLines(jsonlite::toJSON(stan_results$convergence_status, pretty = TRUE, auto_unbox = TRUE),
             file.path(output_dir, "convergence_status.json"))
  
  # Save model summary
  model_summary <- summary(stan_fit)
  writeLines(capture.output(print(model_summary)), file.path(output_dir, "model_summary.txt"))
  
  cat("Hierarchical Bayesian analysis complete!\n")
  cat("Files saved to:", output_dir, "\n")
  cat("  - tables/individual_results.csv: Individual-level parameter estimates\n")
  cat("  - tables/population_results.csv: Population-level parameter estimates\n")
  cat("  - tables/convergence_diagnostics.csv: Convergence diagnostics\n")
  cat("  - figures/: Diagnostic plots\n")
  cat("  - convergence_status.json: Convergence status\n")
  cat("  - model_summary.txt: Model summary\n")
  
  # Print convergence status
  cat("\nConvergence Status:\n")
  cat("  Converged:", stan_results$convergence_status$converged, "\n")
  cat("  Max Rhat:", round(stan_results$convergence_status$max_rhat, 3), "\n")
  cat("  Min ESS:", round(stan_results$convergence_status$min_ess, 0), "\n")
  
  return(stan_results)
}

# Run analysis if called directly
if (interactive()) {
  # Interactive mode - run analysis
  hb_results <- run_hierarchical_bayes()
  
  # Print summary
  cat("\nAnalysis Summary:\n")
  cat("Number of respondents:", length(unique(analysis_data$respondent_id)), "\n")
  cat("Number of parameters:", ncol(hb_results$individual_results) - 2, "\n")
  cat("Convergence status:", hb_results$convergence_status$converged, "\n")
  
  # Show population means
  cat("\nPopulation Parameter Means:\n")
  print(hb_results$population_results[, c("parameter", "mean")])
}
