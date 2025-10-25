# /Users/ccastille/Documents/GitHub/Website/cnjoint analysis/analysis/run_all_analyses.R
# Master script to run all preregistered analyses in sequence
# This script executes the complete analysis pipeline from data loading to results export
# RELEVANT FILES: 01_measurement_reliability.R, 02_descriptives_correlations.R, 03_bayesian_sex_test.R, utils/item_keys.R

# ============================================================================
# SETUP
# ============================================================================

# Set seed for reproducibility
set.seed(20251017)

# Check for required packages
required_packages <- c("BayesFactor", "psych", "dplyr", "tidyr", "readr", 
                       "tibble", "effectsize")

missing_packages <- required_packages[!required_packages %in% installed.packages()[,"Package"]]

if (length(missing_packages) > 0) {
  message("Installing missing packages: ", paste(missing_packages, collapse = ", "))
  install.packages(missing_packages)
}

# Load all required packages
library(BayesFactor)
library(psych)
library(dplyr)
library(tidyr)
library(readr)
library(tibble)
library(effectsize)

# ============================================================================
# CONFIGURATION
# ============================================================================

# Paths (update these as needed)
DATA_PATH <- "/Users/ccastille/Documents/GitHub/Website/cnjoint analysis/data/survey_data.csv"
OUTPUT_DIR <- "/Users/ccastille/Documents/GitHub/Website/cnjoint analysis/outputs"
ANALYSIS_DIR <- "/Users/ccastille/Documents/GitHub/Website/cnjoint analysis/analysis"

# Create output directory if it doesn't exist
if (!dir.exists(OUTPUT_DIR)) {
  dir.create(OUTPUT_DIR, recursive = TRUE)
  message("Created output directory: ", OUTPUT_DIR)
}

# ============================================================================
# LOAD ANALYSIS SCRIPTS
# ============================================================================

message("\n", "=" %>% rep(70) %>% paste(collapse = ""))
message("LOADING ANALYSIS SCRIPTS")
message("=" %>% rep(70) %>% paste(collapse = ""))

source(file.path(ANALYSIS_DIR, "utils/item_keys.R"))
source(file.path(ANALYSIS_DIR, "01_measurement_reliability.R"))
source(file.path(ANALYSIS_DIR, "02_descriptives_correlations.R"))
source(file.path(ANALYSIS_DIR, "03_bayesian_sex_test.R"))

message("All scripts loaded successfully!")

# ============================================================================
# LOAD DATA
# ============================================================================

message("\n", "=" %>% rep(70) %>% paste(collapse = ""))
message("LOADING DATA")
message("=" %>% rep(70) %>% paste(collapse = ""))

if (!file.exists(DATA_PATH)) {
  stop(sprintf("Data file not found: %s\n\nPlease update DATA_PATH in this script to point to your survey data.", DATA_PATH))
}

data <- read_csv(DATA_PATH, show_col_types = FALSE)
message(sprintf("Loaded %d observations from %s", nrow(data), basename(DATA_PATH)))

# ============================================================================
# RUN ANALYSES
# ============================================================================

message("\n", "=" %>% rep(70) %>% paste(collapse = ""))
message("RUNNING PREREGISTERED ANALYSES")
message("=" %>% rep(70) %>% paste(collapse = ""))

# Analysis 1: Measurement Reliability
message("\n### STEP 1: MEASUREMENT RELIABILITY ###")
reliability_results <- run_reliability_analysis(data)
export_reliability_results(reliability_results, OUTPUT_DIR)

# Analysis 2: Descriptive Statistics & Correlations
message("\n### STEP 2: DESCRIPTIVE STATISTICS & CORRELATIONS ###")
descriptives_results <- run_descriptives_analysis(data)
export_descriptives_results(descriptives_results, OUTPUT_DIR)

# Analysis 3: Bayesian Hypothesis Test
message("\n### STEP 3: BAYESIAN HYPOTHESIS TEST ###")
bayesian_results <- run_bayesian_analysis(data)
export_bayesian_results(bayesian_results, OUTPUT_DIR)

# ============================================================================
# SAVE SESSION INFO
# ============================================================================

message("\n", "=" %>% rep(70) %>% paste(collapse = ""))
message("SAVING SESSION INFO")
message("=" %>% rep(70) %>% paste(collapse = ""))

session_info_file <- file.path(OUTPUT_DIR, "session_info.txt")
sink(session_info_file)
cat("=" %>% rep(70) %>% paste(collapse = ""), "\n")
cat("SESSION INFORMATION\n")
cat("=" %>% rep(70) %>% paste(collapse = ""), "\n\n")
cat("Analysis run date:", format(Sys.time(), "%Y-%m-%d %H:%M:%S"), "\n\n")
cat("=" %>% rep(70) %>% paste(collapse = ""), "\n")
cat("R SESSION INFO\n")
cat("=" %>% rep(70) %>% paste(collapse = ""), "\n\n")
print(sessionInfo())
sink()

message(sprintf("Saved session info: %s", session_info_file))

# ============================================================================
# SUMMARY
# ============================================================================

message("\n", "=" %>% rep(70) %>% paste(collapse = ""))
message("ANALYSIS COMPLETE!")
message("=" %>% rep(70) %>% paste(collapse = ""))

message("\nKey Results:")
message(sprintf("- Learning composite alpha: %.3f", 
                reliability_results$learning_rel$summary$alpha))
message(sprintf("- Reaction composite alpha: %.3f", 
                reliability_results$reaction_rel$summary$alpha))
message(sprintf("- Primary BF01 (learning by sex): %.3f", 
                bayesian_results$primary$bf01))
message(sprintf("- Interpretation: %s", 
                bayesian_results$primary$interpretation))
message(sprintf("- Conclusion: %s", 
                bayesian_results$primary$conclusion))

message("\nAll results saved to:", OUTPUT_DIR)
message("\nFiles created:")
list.files(OUTPUT_DIR, pattern = "\\.csv$|\\.txt$", full.names = FALSE) %>%
  paste0("  - ", .) %>%
  cat(sep = "\n")

message("\n", "=" %>% rep(70) %>% paste(collapse = ""))
message("DONE!")
message("=" %>% rep(70) %>% paste(collapse = ""))


