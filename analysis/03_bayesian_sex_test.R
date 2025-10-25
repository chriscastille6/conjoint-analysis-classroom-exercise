# /Users/ccastille/Documents/GitHub/Website/cnjoint analysis/analysis/03_bayesian_sex_test.R
# Perform Bayesian independent-samples t-test for sex differences in learning outcomes
# Primary hypothesis: No difference between Female and Male students (BF01 evidence for null)
# RELEVANT FILES: utils/item_keys.R, 01_measurement_reliability.R, 02_descriptives_correlations.R

# ============================================================================
# SETUP
# ============================================================================

# Set seed for reproducibility
set.seed(20251017)

# Load required packages
library(BayesFactor)    # For Bayesian t-test
library(dplyr)          # For data manipulation
library(readr)          # For CSV I/O
library(tibble)         # For tibble data structures
library(effectsize)     # For effect size calculations

# Source the item keys
source("/Users/ccastille/Documents/GitHub/Website/cnjoint analysis/analysis/utils/item_keys.R")

# ============================================================================
# PREREGISTERED HYPOTHESIS
# ============================================================================

# Based on Johnson & Meder (2020), we expect NO REAL DIFFERENCE between
# female and male students' self-reported learning outcomes.
# 
# H0: μ_Female - μ_Male = 0 (no difference)
# H1: μ_Female - μ_Male ≠ 0 (two-sided difference)
#
# Decision thresholds:
# BF01 >= 10:  Strong evidence for H0 (no difference)
# BF01 >= 3:   Moderate evidence for H0
# 1/3 < BF01 < 3: Inconclusive
# BF01 <= 1/3: Moderate evidence for H1 (difference exists)
# BF01 <= 1/10: Strong evidence for H1

# ============================================================================
# BAYESIAN T-TEST FUNCTIONS
# ============================================================================

#' Perform Bayesian independent-samples t-test
#' @param data Data frame with learning composite and sex variable
#' @param outcome_var Name of outcome variable (default "learning_composite")
#' @param sex_var Name of sex variable (default "gender")
#' @param rscale Prior scale for effect size (default "medium")
#' @return List with BayesFactor results and summary
perform_bayesian_ttest <- function(data, outcome_var = "learning_composite", 
                                    sex_var = "gender", rscale = "medium") {
  
  message("\n=== Bayesian Independent-Samples t-Test ===")
  message(sprintf("Outcome: %s", outcome_var))
  message(sprintf("Grouping: %s (Female vs Male)", sex_var))
  message(sprintf("Prior scale: %s", rscale))
  
  # Filter to Female and Male only, remove missing on outcome
  data_analysis <- data %>%
    filter(!!sym(sex_var) %in% c("Female", "Male")) %>%
    filter(!is.na(!!sym(outcome_var)))
  
  # Check sample sizes
  n_female <- sum(data_analysis[[sex_var]] == "Female")
  n_male <- sum(data_analysis[[sex_var]] == "Male")
  n_total <- nrow(data_analysis)
  
  message(sprintf("\nSample sizes:"))
  message(sprintf("  Female: %d", n_female))
  message(sprintf("  Male: %d", n_male))
  message(sprintf("  Total: %d", n_total))
  
  if (n_female < 2 || n_male < 2) {
    stop("Insufficient sample size for t-test (need at least 2 per group)")
  }
  
  # Compute descriptive statistics by group
  desc_female <- data_analysis %>%
    filter(!!sym(sex_var) == "Female") %>%
    summarise(
      group = "Female",
      n = n(),
      mean = mean(!!sym(outcome_var), na.rm = TRUE),
      sd = sd(!!sym(outcome_var), na.rm = TRUE),
      se = sd / sqrt(n)
    )
  
  desc_male <- data_analysis %>%
    filter(!!sym(sex_var) == "Male") %>%
    summarise(
      group = "Male",
      n = n(),
      mean = mean(!!sym(outcome_var), na.rm = TRUE),
      sd = sd(!!sym(outcome_var), na.rm = TRUE),
      se = sd / sqrt(n)
    )
  
  desc_combined <- bind_rows(desc_female, desc_male)
  
  message("\nDescriptive statistics by group:")
  print(desc_combined)
  
  # Perform Bayesian t-test
  message("\nRunning Bayesian t-test...")
  
  # Create formula
  formula_str <- paste0(outcome_var, " ~ ", sex_var)
  bf_formula <- as.formula(formula_str)
  
  # Run BayesFactor t-test
  bf_result <- ttestBF(formula = bf_formula, 
                       data = as.data.frame(data_analysis),
                       rscale = rscale)
  
  # Extract BF10 (evidence for H1 vs H0)
  bf10 <- as.vector(bf_result)
  
  # Compute BF01 (evidence for H0 vs H1) - this is what we want!
  bf01 <- 1 / bf10
  
  message(sprintf("\nBayes Factor Results:"))
  message(sprintf("  BF10 (H1 vs H0) = %.3f", bf10))
  message(sprintf("  BF01 (H0 vs H1) = %.3f", bf01))
  
  # Interpret BF01
  if (bf01 >= 10) {
    interpretation <- "Strong evidence for H0 (no difference)"
    conclusion <- "SUPPORTS preregistered hypothesis"
  } else if (bf01 >= 3) {
    interpretation <- "Moderate evidence for H0 (no difference)"
    conclusion <- "SUPPORTS preregistered hypothesis"
  } else if (bf01 > 1/3) {
    interpretation <- "Inconclusive (data insensitive)"
    conclusion <- "INCONCLUSIVE"
  } else if (bf01 >= 1/10) {
    interpretation <- "Moderate evidence for H1 (difference exists)"
    conclusion <- "CONTRADICTS preregistered hypothesis"
  } else {
    interpretation <- "Strong evidence for H1 (difference exists)"
    conclusion <- "CONTRADICTS preregistered hypothesis"
  }
  
  message(sprintf("\nInterpretation: %s", interpretation))
  message(sprintf("Conclusion: %s", conclusion))
  
  # Compute Cohen's d and 95% CI
  message("\nComputing effect size (Cohen's d)...")
  
  cohens_d_result <- cohens_d(
    x = data_analysis[[outcome_var]][data_analysis[[sex_var]] == "Female"],
    y = data_analysis[[outcome_var]][data_analysis[[sex_var]] == "Male"],
    pooled_sd = TRUE,
    ci = 0.95
  )
  
  d_value <- cohens_d_result$Cohens_d
  d_ci_lower <- cohens_d_result$CI_low
  d_ci_upper <- cohens_d_result$CI_high
  
  message(sprintf("Cohen's d = %.3f [95%% CI: %.3f, %.3f]", 
                  d_value, d_ci_lower, d_ci_upper))
  
  # Create summary table
  summary_table <- data.frame(
    outcome = outcome_var,
    prior_scale = rscale,
    n_female = n_female,
    n_male = n_male,
    n_total = n_total,
    mean_female = round(desc_female$mean, 3),
    sd_female = round(desc_female$sd, 3),
    mean_male = round(desc_male$mean, 3),
    sd_male = round(desc_male$sd, 3),
    mean_diff = round(desc_female$mean - desc_male$mean, 3),
    bf10 = round(bf10, 3),
    bf01 = round(bf01, 3),
    cohens_d = round(d_value, 3),
    d_ci_lower = round(d_ci_lower, 3),
    d_ci_upper = round(d_ci_upper, 3),
    interpretation = interpretation,
    conclusion = conclusion,
    stringsAsFactors = FALSE
  )
  
  return(list(
    bf_result = bf_result,
    bf10 = bf10,
    bf01 = bf01,
    descriptives = desc_combined,
    cohens_d = cohens_d_result,
    summary = summary_table,
    interpretation = interpretation,
    conclusion = conclusion
  ))
}

#' Perform sensitivity analysis with different prior scales
#' @param data Data frame with learning composite and sex variable
#' @param outcome_var Name of outcome variable
#' @param sex_var Name of sex variable
#' @return List with results across different priors
perform_sensitivity_analysis <- function(data, outcome_var = "learning_composite", 
                                         sex_var = "gender") {
  
  message("\n", "=" %>% rep(70) %>% paste(collapse = ""))
  message("PRIOR SENSITIVITY ANALYSIS")
  message("=" %>% rep(70) %>% paste(collapse = ""))
  
  priors <- c("medium", "wide", "ultrawide")
  
  sensitivity_results <- list()
  sensitivity_summary <- data.frame()
  
  for (prior in priors) {
    message(sprintf("\n### Testing with prior scale: %s ###", prior))
    
    result <- perform_bayesian_ttest(data, outcome_var, sex_var, rscale = prior)
    
    sensitivity_results[[prior]] <- result
    sensitivity_summary <- bind_rows(sensitivity_summary, result$summary)
  }
  
  # Print summary comparison
  message("\n=== SENSITIVITY SUMMARY ===")
  message(sprintf("%-12s | %8s | %8s | %s", 
                  "Prior Scale", "BF10", "BF01", "Interpretation"))
  message(paste(rep("-", 70), collapse = ""))
  
  for (i in 1:nrow(sensitivity_summary)) {
    message(sprintf("%-12s | %8.3f | %8.3f | %s",
                    sensitivity_summary$prior_scale[i],
                    sensitivity_summary$bf10[i],
                    sensitivity_summary$bf01[i],
                    sensitivity_summary$interpretation[i]))
  }
  
  return(list(
    results = sensitivity_results,
    summary = sensitivity_summary
  ))
}

#' Perform Bayesian t-test for reaction composite (secondary analysis)
#' @param data Data frame with reaction composite and sex variable
#' @return List with BayesFactor results
perform_reaction_analysis <- function(data) {
  
  message("\n", "=" %>% rep(70) %>% paste(collapse = ""))
  message("SECONDARY ANALYSIS: REACTIONS BY SEX")
  message("=" %>% rep(70) %>% paste(collapse = ""))
  
  result <- perform_bayesian_ttest(data, 
                                    outcome_var = "reaction_composite", 
                                    sex_var = "gender", 
                                    rscale = "medium")
  
  return(result)
}

# ============================================================================
# MAIN ANALYSIS FUNCTION
# ============================================================================

#' Run complete Bayesian sex difference analysis
#' @param data Data frame with survey responses
#' @return List with all Bayesian test results
run_bayesian_analysis <- function(data) {
  message("\n", "=" %>% rep(70) %>% paste(collapse = ""))
  message("BAYESIAN HYPOTHESIS TEST: SEX DIFFERENCES IN LEARNING")
  message("=" %>% rep(70) %>% paste(collapse = ""))
  
  # Validate items
  if (!validate_items(data, all_assessment_items)) {
    stop("Required items missing from data")
  }
  
  # Apply reverse coding
  data <- apply_reverse_coding(data)
  
  # Compute scale composites
  message("\n### COMPUTING SCALE COMPOSITES ###")
  
  data$learning_composite <- compute_scale_composite(
    data, learning_composite_items, "Learning Composite"
  )
  
  data$reaction_composite <- compute_scale_composite(
    data, reaction_composite_items, "Reaction Composite"
  )
  
  # Primary analysis: Learning composite
  message("\n### PRIMARY ANALYSIS: LEARNING COMPOSITE ###")
  
  primary_result <- perform_bayesian_ttest(data, 
                                            outcome_var = "learning_composite",
                                            sex_var = "gender",
                                            rscale = "medium")
  
  # Sensitivity analysis
  sensitivity_result <- perform_sensitivity_analysis(data, 
                                                      outcome_var = "learning_composite",
                                                      sex_var = "gender")
  
  # Secondary analysis: Reactions
  reaction_result <- perform_reaction_analysis(data)
  
  return(list(
    primary = primary_result,
    sensitivity = sensitivity_result,
    reaction = reaction_result,
    data_with_composites = data
  ))
}

# ============================================================================
# EXPORT RESULTS
# ============================================================================

#' Export Bayesian test results to CSV
#' @param results List of Bayesian results from run_bayesian_analysis
#' @param output_dir Directory to save results
export_bayesian_results <- function(results, output_dir) {
  if (!dir.exists(output_dir)) {
    dir.create(output_dir, recursive = TRUE)
  }
  
  # Export primary result
  write_csv(results$primary$summary, 
            file.path(output_dir, "bayes_sex_test_primary.csv"))
  message(sprintf("\nSaved: %s", file.path(output_dir, "bayes_sex_test_primary.csv")))
  
  # Export sensitivity analysis
  write_csv(results$sensitivity$summary, 
            file.path(output_dir, "bayes_sex_test_sensitivity.csv"))
  message(sprintf("Saved: %s", file.path(output_dir, "bayes_sex_test_sensitivity.csv")))
  
  # Export reaction analysis
  write_csv(results$reaction$summary, 
            file.path(output_dir, "bayes_sex_test_reactions.csv"))
  message(sprintf("Saved: %s", file.path(output_dir, "bayes_sex_test_reactions.csv")))
  
  # Export descriptives by group
  write_csv(results$primary$descriptives, 
            file.path(output_dir, "bayes_descriptives_by_sex.csv"))
  message(sprintf("Saved: %s", file.path(output_dir, "bayes_descriptives_by_sex.csv")))
  
  message("\nBayesian analysis complete!")
}

# ============================================================================
# EXAMPLE USAGE (commented out until real data available)
# ============================================================================

# # Load data
# data <- read_csv("/path/to/survey_data.csv")
# 
# # Run analysis
# bayesian_results <- run_bayesian_analysis(data)
# 
# # Export results
# export_bayesian_results(bayesian_results, 
#                         "/Users/ccastille/Documents/GitHub/Website/cnjoint analysis/outputs")

message("\n03_bayesian_sex_test.R loaded successfully.")
message("Ready to analyze survey data.")
message("Usage: bayesian_results <- run_bayesian_analysis(your_data)")


