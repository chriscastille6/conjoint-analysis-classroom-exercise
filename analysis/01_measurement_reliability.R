# /Users/ccastille/Documents/GitHub/Website/cnjoint analysis/analysis/01_measurement_reliability.R
# Compute Cronbach's alpha and reliability diagnostics for all multi-item scales
# This script evaluates measurement quality for the learning and reaction composites
# RELEVANT FILES: utils/item_keys.R, 02_descriptives_correlations.R, 03_bayesian_sex_test.R

# ============================================================================
# SETUP
# ============================================================================

# Set seed for reproducibility
set.seed(20251017)

# Load required packages
library(psych)      # For alpha() reliability analysis
library(dplyr)      # For data manipulation
library(readr)      # For CSV I/O
library(tibble)     # For tibble data structures

# Source the item keys
source("/Users/ccastille/Documents/GitHub/Website/cnjoint analysis/analysis/utils/item_keys.R")

# ============================================================================
# LOAD DATA
# ============================================================================

# TODO: Update this path when real data is available
# For now, we'll create a function that can be called with any data file
load_survey_data <- function(data_path) {
  if (!file.exists(data_path)) {
    stop(sprintf("Data file not found: %s", data_path))
  }
  
  data <- read_csv(data_path, show_col_types = FALSE)
  message(sprintf("Loaded %d observations from %s", nrow(data), basename(data_path)))
  
  return(data)
}

# ============================================================================
# RELIABILITY ANALYSIS FUNCTIONS
# ============================================================================

#' Compute Cronbach's alpha with diagnostics for a scale
#' @param data Data frame with item responses
#' @param items Vector of item names in the scale
#' @param scale_name Name of the scale for reporting
#' @return List with alpha results and diagnostics
compute_scale_reliability <- function(data, items, scale_name) {
  message(sprintf("\n=== Analyzing %s ===", scale_name))
  
  # Extract scale items
  scale_data <- data[, items, drop = FALSE]
  
  # Remove rows with all missing
  scale_data_clean <- scale_data[rowSums(!is.na(scale_data)) > 0, ]
  n_complete <- nrow(scale_data_clean)
  n_dropped <- nrow(scale_data) - n_complete
  
  if (n_dropped > 0) {
    message(sprintf("Dropped %d participants with all missing items", n_dropped))
  }
  
  # Compute Cronbach's alpha using psych::alpha
  alpha_result <- psych::alpha(scale_data_clean, check.keys = FALSE)
  
  # Extract key statistics
  alpha_value <- alpha_result$total$raw_alpha
  alpha_std <- alpha_result$total$std.alpha
  alpha_ci_lower <- alpha_result$feldt$lower.ci[1]
  alpha_ci_upper <- alpha_result$feldt$upper.ci[1]
  
  # Item-total correlations
  item_total_cor <- alpha_result$item.stats$r.drop
  
  # Alpha if item deleted
  alpha_if_deleted <- alpha_result$alpha.drop$raw_alpha
  
  # Create summary data frame
  summary_df <- data.frame(
    scale = scale_name,
    n_items = length(items),
    n_observations = n_complete,
    alpha = round(alpha_value, 3),
    alpha_std = round(alpha_std, 3),
    alpha_ci_lower = round(alpha_ci_lower, 3),
    alpha_ci_upper = round(alpha_ci_upper, 3),
    stringsAsFactors = FALSE
  )
  
  # Create item-level diagnostics
  item_diagnostics <- data.frame(
    scale = scale_name,
    item = items,
    item_total_cor = round(item_total_cor, 3),
    alpha_if_deleted = round(alpha_if_deleted, 3),
    stringsAsFactors = FALSE
  )
  
  # Print results
  message(sprintf("Alpha = %.3f [95%% CI: %.3f, %.3f]", 
                  alpha_value, alpha_ci_lower, alpha_ci_upper))
  message(sprintf("Standardized alpha = %.3f", alpha_std))
  message(sprintf("N = %d", n_complete))
  
  # Interpretation
  if (alpha_value >= 0.90) {
    interpretation <- "Excellent"
  } else if (alpha_value >= 0.80) {
    interpretation <- "Good"
  } else if (alpha_value >= 0.70) {
    interpretation <- "Acceptable"
  } else if (alpha_value >= 0.60) {
    interpretation <- "Questionable"
  } else {
    interpretation <- "Poor"
  }
  message(sprintf("Interpretation: %s reliability", interpretation))
  
  return(list(
    summary = summary_df,
    diagnostics = item_diagnostics,
    alpha_object = alpha_result,
    interpretation = interpretation
  ))
}

#' Compute reliability separately by sex (Female vs Male)
#' @param data Data frame with item responses and sex variable
#' @param items Vector of item names in the scale
#' @param scale_name Name of the scale for reporting
#' @param sex_var Name of sex variable (default "gender")
#' @return List with alpha results by sex
compute_reliability_by_sex <- function(data, items, scale_name, sex_var = "gender") {
  message(sprintf("\n=== Analyzing %s by Sex ===", scale_name))
  
  # Filter to Female and Male only
  data_sex <- data %>%
    filter(!!sym(sex_var) %in% c("Female", "Male"))
  
  if (nrow(data_sex) == 0) {
    warning("No Female or Male participants in data")
    return(NULL)
  }
  
  # Compute for Female
  data_female <- data_sex %>% filter(!!sym(sex_var) == "Female")
  if (nrow(data_female) >= 10) {  # Minimum sample size
    female_result <- compute_scale_reliability(data_female, items, 
                                                paste0(scale_name, " (Female)"))
  } else {
    message("Insufficient Female participants for reliability analysis")
    female_result <- NULL
  }
  
  # Compute for Male
  data_male <- data_sex %>% filter(!!sym(sex_var) == "Male")
  if (nrow(data_male) >= 10) {  # Minimum sample size
    male_result <- compute_scale_reliability(data_male, items, 
                                              paste0(scale_name, " (Male)"))
  } else {
    message("Insufficient Male participants for reliability analysis")
    male_result <- NULL
  }
  
  return(list(
    female = female_result,
    male = male_result
  ))
}

# ============================================================================
# MAIN ANALYSIS FUNCTION
# ============================================================================

#' Run complete reliability analysis
#' @param data Data frame with survey responses
#' @return List with all reliability results
run_reliability_analysis <- function(data) {
  message("\n" ,"=" %>% rep(70) %>% paste(collapse = ""))
  message("MEASUREMENT RELIABILITY ANALYSIS")
  message("=" %>% rep(70) %>% paste(collapse = ""))
  
  # Validate items
  if (!validate_items(data, all_assessment_items)) {
    stop("Required items missing from data")
  }
  
  # Apply reverse coding (though none needed per IRB)
  data <- apply_reverse_coding(data)
  
  # Overall reliability analyses
  message("\n### OVERALL RELIABILITY ###")
  
  learning_rel <- compute_scale_reliability(data, learning_composite_items, 
                                             "Learning Composite")
  
  reaction_rel <- compute_scale_reliability(data, reaction_composite_items, 
                                             "Reaction Composite")
  
  # Reliability by sex
  message("\n### RELIABILITY BY SEX ###")
  
  learning_by_sex <- compute_reliability_by_sex(data, learning_composite_items, 
                                                 "Learning Composite")
  
  reaction_by_sex <- compute_reliability_by_sex(data, reaction_composite_items, 
                                                 "Reaction Composite")
  
  # Combine summary results
  summary_overall <- bind_rows(
    learning_rel$summary,
    reaction_rel$summary
  )
  
  summary_by_sex <- NULL
  if (!is.null(learning_by_sex)) {
    summary_by_sex <- bind_rows(
      if (!is.null(learning_by_sex$female)) learning_by_sex$female$summary else NULL,
      if (!is.null(learning_by_sex$male)) learning_by_sex$male$summary else NULL,
      if (!is.null(reaction_by_sex$female)) reaction_by_sex$female$summary else NULL,
      if (!is.null(reaction_by_sex$male)) reaction_by_sex$male$summary else NULL
    )
  }
  
  # Combine item diagnostics
  diagnostics_overall <- bind_rows(
    learning_rel$diagnostics,
    reaction_rel$diagnostics
  )
  
  diagnostics_by_sex <- NULL
  if (!is.null(learning_by_sex)) {
    diagnostics_by_sex <- bind_rows(
      if (!is.null(learning_by_sex$female)) learning_by_sex$female$diagnostics else NULL,
      if (!is.null(learning_by_sex$male)) learning_by_sex$male$diagnostics else NULL,
      if (!is.null(reaction_by_sex$female)) reaction_by_sex$female$diagnostics else NULL,
      if (!is.null(reaction_by_sex$male)) reaction_by_sex$male$diagnostics else NULL
    )
  }
  
  return(list(
    summary_overall = summary_overall,
    summary_by_sex = summary_by_sex,
    diagnostics_overall = diagnostics_overall,
    diagnostics_by_sex = diagnostics_by_sex,
    learning_rel = learning_rel,
    reaction_rel = reaction_rel,
    learning_by_sex = learning_by_sex,
    reaction_by_sex = reaction_by_sex
  ))
}

# ============================================================================
# EXPORT RESULTS
# ============================================================================

#' Export reliability results to CSV
#' @param results List of reliability results from run_reliability_analysis
#' @param output_dir Directory to save results
export_reliability_results <- function(results, output_dir) {
  if (!dir.exists(output_dir)) {
    dir.create(output_dir, recursive = TRUE)
  }
  
  # Export summary tables
  write_csv(results$summary_overall, 
            file.path(output_dir, "reliability_summary_overall.csv"))
  message(sprintf("\nSaved: %s", file.path(output_dir, "reliability_summary_overall.csv")))
  
  if (!is.null(results$summary_by_sex)) {
    write_csv(results$summary_by_sex, 
              file.path(output_dir, "reliability_summary_by_sex.csv"))
    message(sprintf("Saved: %s", file.path(output_dir, "reliability_summary_by_sex.csv")))
  }
  
  # Export item diagnostics
  write_csv(results$diagnostics_overall, 
            file.path(output_dir, "reliability_diagnostics_overall.csv"))
  message(sprintf("Saved: %s", file.path(output_dir, "reliability_diagnostics_overall.csv")))
  
  if (!is.null(results$diagnostics_by_sex)) {
    write_csv(results$diagnostics_by_sex, 
              file.path(output_dir, "reliability_diagnostics_by_sex.csv"))
    message(sprintf("Saved: %s", file.path(output_dir, "reliability_diagnostics_by_sex.csv")))
  }
  
  message("\nReliability analysis complete!")
}

# ============================================================================
# EXAMPLE USAGE (commented out until real data available)
# ============================================================================

# # Load data
# data <- load_survey_data("/path/to/survey_data.csv")
# 
# # Run analysis
# reliability_results <- run_reliability_analysis(data)
# 
# # Export results
# export_reliability_results(reliability_results, 
#                            "/Users/ccastille/Documents/GitHub/Website/cnjoint analysis/outputs")

message("\n01_measurement_reliability.R loaded successfully.")
message("Ready to analyze survey data.")
message("Usage: reliability_results <- run_reliability_analysis(your_data)")


