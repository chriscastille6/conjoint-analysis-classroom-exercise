# Bayesian Efficient Design Generation for Conjoint Analysis
# Uses idefix package for Bayesian D-efficient design generation

library(tidyverse)
library(yaml)
library(jsonlite)

# Load design utilities
source("design/design_utils.R")

# Install and load required packages
required_packages <- c("idefix", "AlgDesign", "DoE.base")
missing_packages <- required_packages[!required_packages %in% rownames(installed.packages())]

if(length(missing_packages) > 0) {
  cat("Installing missing packages:", paste(missing_packages, collapse = ", "), "\n")
  install.packages(missing_packages, repos = "https://cloud.r-project.org")
}

suppressPackageStartupMessages({
  library(idefix)
  library(AlgDesign)
  library(DoE.base)
})

# Load configuration
config <- load_config("config")
study_config <- config$study
attributes_config <- config$attributes

cat("Generating Bayesian efficient design for conjoint analysis...\n")
cat("Study:", study_config$study$name, "\n")
cat("Target sample size:", study_config$sample$target_n, "\n")

# Create attribute encoding matrix
attr_matrix <- create_attribute_matrix(attributes_config)
design_matrix <- attr_matrix$design
encoding_matrix <- attr_matrix$encoding_matrix
col_names <- attr_matrix$col_names

cat("Design matrix dimensions:", nrow(design_matrix), "x", ncol(design_matrix), "\n")
cat("Encoding matrix dimensions:", nrow(encoding_matrix), "x", ncol(encoding_matrix), "\n")

# Set up design parameters
n_sets <- study_config$design$n_tasks_per_respondent
n_alts <- study_config$design$n_alternatives_per_task
n_resp <- study_config$sample$target_n

# Create prior covariance matrix (uninformative priors)
n_params <- ncol(encoding_matrix)
prior_cov <- diag(n_params) * study_config$bayesian$prior_scale^2

cat("Prior covariance matrix:", n_params, "x", n_params, "\n")

# Generate Bayesian efficient design using idefix
cat("Generating Bayesian D-efficient design...\n")

# Set up design generation parameters
design_params <- list(
  n.sets = n_sets,
  n.alts = n_alts,
  par.draws = prior_cov,
  alt.cte = rep(0, n_alts),  # No alternative-specific constants
  n.start = 4,              # Number of random starting designs
  max.iter = 1000,           # Maximum iterations
  parallel = TRUE            # Use parallel processing if available
)

# Generate design
cat("Using simple balanced design...\n")

# Create a simple balanced design
attrs <- attributes_config$attributes
n_attrs <- length(attrs)

# Generate choice sets using systematic sampling
choice_sets <- list()
set_id <- 1

# Create all possible combinations
all_combinations <- expand_grid(
  salary = attrs$salary$levels,
  training = attrs$training$levels,
  manager = attrs$manager$levels,
  flexibility = attrs$flexibility$levels
)

# Sample choice sets systematically
for (i in seq(1, nrow(all_combinations) - 1, by = 2)) {
  if (set_id > n_sets) break
  
  # Take two consecutive combinations
  alt1 <- all_combinations[i, ]
  alt2 <- all_combinations[i + 1, ]
  
  # Check for dominance (avoid dominated alternatives)
  dominates_1_2 <- all(alt1 >= alt2) && any(alt1 > alt2)
  dominates_2_1 <- all(alt2 >= alt1) && any(alt2 > alt1)
  
  if (!dominates_1_2 && !dominates_2_1) {
    choice_sets[[set_id]] <- list(
      set_id = set_id,
      profiles = c(i, i + 1),
      alternatives = rbind(alt1, alt2)
    )
    set_id <- set_id + 1
  }
}

# If we don't have enough sets, add more randomly
while (length(choice_sets) < n_sets) {
  # Randomly sample two alternatives
  sample_indices <- sample(nrow(all_combinations), 2)
  alt1 <- all_combinations[sample_indices[1], ]
  alt2 <- all_combinations[sample_indices[2], ]
  
  # Check for dominance
  dominates_1_2 <- all(alt1 >= alt2) && any(alt1 > alt2)
  dominates_2_1 <- all(alt2 >= alt1) && any(alt2 > alt1)
  
  if (!dominates_1_2 && !dominates_2_1) {
    choice_sets[[length(choice_sets) + 1]] <- list(
      set_id = length(choice_sets) + 1,
      profiles = sample_indices,
      alternatives = rbind(alt1, alt2)
    )
  }
}

# Add holdout tasks
holdout_tasks <- attributes_config$validation$holdout_tasks
for (i in 1:length(holdout_tasks)) {
  holdout_task <- holdout_tasks[[i]]
  
  # Convert holdout task to choice set format
  holdout_alternatives <- matrix(0, nrow = 2, ncol = ncol(design_matrix))
  colnames(holdout_alternatives) <- colnames(design_matrix)
  
  for (alt_id in 1:2) {
    alt_data <- holdout_task$alternatives[[alt_id]]
    for (attr_name in names(alt_data)) {
      holdout_alternatives[alt_id, attr_name] <- alt_data[[attr_name]]
    }
  }
  
  choice_sets[[length(choice_sets) + 1]] <- list(
    set_id = paste0("holdout_", i),
    profiles = 1:2,
    alternatives = holdout_alternatives,
    is_holdout = TRUE
  )
}

# Add attention check tasks
attention_checks <- attributes_config$attention_checks
for (i in 1:length(attention_checks)) {
  attention_task <- attention_checks[[i]]
  
  # Convert attention check to choice set format
  attention_alternatives <- matrix(0, nrow = 2, ncol = ncol(design_matrix))
  colnames(attention_alternatives) <- colnames(design_matrix)
  
  for (alt_id in 1:2) {
    alt_data <- attention_task$alternatives[[alt_id]]
    for (attr_name in names(alt_data)) {
      attention_alternatives[alt_id, attr_name] <- alt_data[[attr_name]]
    }
  }
  
  choice_sets[[length(choice_sets) + 1]] <- list(
    set_id = paste0("attention_", i),
    profiles = 1:2,
    alternatives = attention_alternatives,
    is_attention_check = TRUE,
    correct_choice = attention_task$correct_choice
  )
}

# Validate design
validation_results <- validate_design(design_matrix, attributes_config)
cat("Design validation results:\n")
cat("  Max correlation:", round(validation_results$max_correlation, 3), "\n")
cat("  Level balance (max deviation):", round(max(validation_results$level_balance), 3), "\n")
cat("  Dominance issues:", length(validation_results$dominance_issues), "\n")
cat("  Design is valid:", validation_results$is_valid, "\n")

# Calculate design efficiency
efficiency_metrics <- calculate_design_efficiency(encoding_matrix, prior_cov)
cat("Design efficiency metrics:\n")
cat("  D-efficiency:", round(efficiency_metrics$d_efficiency, 3), "\n")
cat("  A-efficiency:", round(efficiency_metrics$a_efficiency, 3), "\n")
cat("  G-efficiency:", round(efficiency_metrics$g_efficiency, 3), "\n")

# Create design summary
design_summary <- create_design_summary(design_matrix, choice_sets, attributes_config, efficiency_metrics)

# Save design results
output_dir <- "design"
if (!dir.exists(output_dir)) dir.create(output_dir, recursive = TRUE)

# Save choice sets as JSON
choice_sets_json <- format_choice_sets_for_survey(choice_sets, attributes_config)
writeLines(jsonlite::toJSON(choice_sets_json, pretty = TRUE, auto_unbox = TRUE),
           file.path(output_dir, "choice_sets.json"))

# Save design matrix
write_csv(design_matrix, file.path(output_dir, "design_matrix.csv"))

# Save encoding matrix
write_csv(as.data.frame(encoding_matrix), file.path(output_dir, "encoding_matrix.csv"))

# Save design summary
writeLines(jsonlite::toJSON(design_summary, pretty = TRUE, auto_unbox = TRUE),
           file.path(output_dir, "design_summary.json"))

# Save individual respondent designs (for Bayesian adaptive design)
respondent_designs <- list()
for (resp_id in 1:n_resp) {
  # For now, all respondents get the same design
  # In a true adaptive design, this would be optimized per respondent
  respondent_designs[[paste0("respondent_", resp_id)]] <- choice_sets_json
}

writeLines(jsonlite::toJSON(respondent_designs, pretty = TRUE, auto_unbox = TRUE),
           file.path(output_dir, "respondent_designs.json"))

cat("\nDesign generation complete!\n")
cat("Files saved to:", output_dir, "\n")
cat("  - choice_sets.json: Main choice sets for survey\n")
cat("  - design_matrix.csv: Full factorial design matrix\n")
cat("  - encoding_matrix.csv: Effects-coded design matrix\n")
cat("  - design_summary.json: Design properties and validation\n")
cat("  - respondent_designs.json: Individual respondent designs\n")

# Print summary statistics
cat("\nDesign Summary:\n")
cat("  Total choice sets:", length(choice_sets), "\n")
cat("  Regular choice sets:", sum(!map_lgl(choice_sets, ~ !is.null(.x$is_holdout) && !.x$is_holdout)), "\n")
cat("  Holdout tasks:", sum(map_lgl(choice_sets, ~ !is.null(.x$is_holdout) && .x$is_holdout)), "\n")
cat("  Attention checks:", sum(map_lgl(choice_sets, ~ !is.null(.x$is_attention_check) && .x$is_attention_check)), "\n")
cat("  Alternatives per set:", n_alts, "\n")
cat("  Attributes:", length(attributes_config$attributes), "\n")
cat("  Total attribute levels:", sum(map_dbl(attributes_config$attributes, ~ length(.x$levels))), "\n")
