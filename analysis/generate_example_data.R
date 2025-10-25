# /Users/ccastille/Documents/GitHub/Website/cnjoint analysis/analysis/generate_example_data.R
# Generate simulated example data for testing the analysis pipeline
# This creates synthetic data matching the expected structure from the survey
# RELEVANT FILES: run_all_analyses.R, utils/item_keys.R, student_survey.html

# ============================================================================
# SETUP
# ============================================================================

set.seed(20251017)
library(dplyr)
library(readr)

# ============================================================================
# GENERATE SIMULATED DATA
# ============================================================================

#' Generate example survey data with realistic patterns
#' @param n_female Number of female participants
#' @param n_male Number of male participants
#' @param effect_size Cohen's d for sex difference (0 = no difference)
#' @return Data frame with simulated survey responses
generate_example_data <- function(n_female = 30, n_male = 30, effect_size = 0) {
  
  message("Generating example data...")
  message(sprintf("  Female: %d", n_female))
  message(sprintf("  Male: %d", n_male))
  message(sprintf("  Effect size (d): %.2f", effect_size))
  
  n_total <- n_female + n_male
  
  # Generate demographics
  data <- data.frame(
    participant_id = 1:n_total,
    age = sample(18:35, n_total, replace = TRUE, 
                 prob = c(rep(0.3, 4), rep(0.15, 14))),
    gender = c(rep("Female", n_female), rep("Male", n_male))
  )
  
  # Parameters for learning items (on 1-5 scale)
  # Simulate high agreement (mean ~ 4.0) with moderate variability
  learning_mean_female <- 4.0
  learning_mean_male <- 4.0 - effect_size * 0.7  # d scaled to Likert metric
  learning_sd <- 0.7
  
  # Parameters for reaction items (on 1-5 scale)
  # Simulate high satisfaction (mean ~ 4.2) with low variability
  reaction_mean <- 4.2
  reaction_sd <- 0.6
  
  # Generate learning items for females
  learning_female <- matrix(
    rnorm(n_female * 5, mean = learning_mean_female, sd = learning_sd),
    nrow = n_female, ncol = 5
  )
  
  # Generate learning items for males
  learning_male <- matrix(
    rnorm(n_male * 5, mean = learning_mean_male, sd = learning_sd),
    nrow = n_male, ncol = 5
  )
  
  # Combine and bound to 1-5 scale
  learning_all <- rbind(learning_female, learning_male)
  learning_all <- pmax(1, pmin(5, round(learning_all)))
  
  # Add learning items to data
  data$economic_concepts <- learning_all[, 1]
  data$labor_economics_business <- learning_all[, 2]
  data$discussion_economic <- learning_all[, 3]
  data$discussion_labor_business <- learning_all[, 4]
  data$cross_teaching <- learning_all[, 5]
  
  # Generate reaction items (no sex difference)
  reaction_all <- matrix(
    rnorm(n_total * 3, mean = reaction_mean, sd = reaction_sd),
    nrow = n_total, ncol = 3
  )
  reaction_all <- pmax(1, pmin(5, round(reaction_all)))
  
  data$interesting <- reaction_all[, 1]
  data$useful <- reaction_all[, 2]
  data$recommend <- reaction_all[, 3]
  
  # Add some missing data (5% missing at random)
  missing_prob <- 0.05
  item_cols <- c("interesting", "useful", "recommend", 
                 "economic_concepts", "labor_economics_business",
                 "discussion_economic", "discussion_labor_business", "cross_teaching")
  
  for (col in item_cols) {
    missing_idx <- sample(1:n_total, size = round(n_total * missing_prob))
    data[[col]][missing_idx] <- NA
  }
  
  # Generate some open-ended comments (sparse)
  comment_pool <- c(
    "Very helpful exercise!",
    "I learned a lot about employee preferences.",
    "The discussion was the most valuable part.",
    "Would like to see more exercises like this.",
    "Helped me understand conjoint analysis.",
    NA, NA, NA, NA, NA  # Most people don't leave comments
  )
  
  data$comments <- sample(comment_pool, n_total, replace = TRUE)
  
  message(sprintf("Generated %d observations with %d items", 
                  n_total, length(item_cols)))
  
  return(data)
}

# ============================================================================
# GENERATE AND SAVE EXAMPLE DATA
# ============================================================================

# Scenario 1: No sex difference (matches our hypothesis)
data_null <- generate_example_data(n_female = 30, n_male = 30, effect_size = 0)

output_dir <- "/Users/ccastille/Documents/GitHub/Website/cnjoint analysis/data"
if (!dir.exists(output_dir)) {
  dir.create(output_dir, recursive = TRUE)
}

output_file <- file.path(output_dir, "example_survey_data.csv")
write_csv(data_null, output_file)

message(sprintf("\nExample data saved to: %s", output_file))
message("You can now test the analysis pipeline with this data.")

# ============================================================================
# QUICK SUMMARY
# ============================================================================

message("\n=== DATA SUMMARY ===")
message(sprintf("Total N: %d", nrow(data_null)))
message(sprintf("Female: %d", sum(data_null$gender == "Female")))
message(sprintf("Male: %d", sum(data_null$gender == "Male")))
message(sprintf("Age range: %d to %d", min(data_null$age), max(data_null$age)))
message(sprintf("Mean age: %.1f", mean(data_null$age)))

message("\nItem completion rates:")
item_cols <- c("interesting", "useful", "recommend", 
               "economic_concepts", "labor_economics_business",
               "discussion_economic", "discussion_labor_business", "cross_teaching")

for (col in item_cols) {
  completion_rate <- sum(!is.na(data_null[[col]])) / nrow(data_null) * 100
  message(sprintf("  %s: %.1f%%", col, completion_rate))
}

message("\n=== NEXT STEPS ===")
message("1. Update DATA_PATH in run_all_analyses.R to point to this file")
message("2. Run: source('run_all_analyses.R')")
message("3. Check the outputs/ directory for results")


