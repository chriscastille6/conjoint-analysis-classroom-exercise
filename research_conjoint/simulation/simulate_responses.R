# Simulation for Testing Research-Grade Conjoint Analysis Pipeline
# Generates synthetic data to test the full analysis pipeline

library(tidyverse)
library(jsonlite)
library(yaml)

# Load analysis utilities
source("analysis/analysis_utils.R")

# Load configuration
config <- load_config("config")
study_config <- config$study
attributes_config <- config$attributes

cat("Creating simulation data for testing pipeline...\n")

# Function to generate synthetic choice data
generate_synthetic_data <- function(n_respondents = 30, n_tasks = 12) {
  cat("Generating synthetic data for", n_respondents, "respondents and", n_tasks, "tasks\n")
  
  # Load choice sets
  if (!file.exists("design/choice_sets.json")) {
    stop("Choice sets not found. Please run design/01_generate_design.R first.")
  }
  
  choice_sets <- jsonlite::fromJSON("design/choice_sets.json")
  
  # Extract regular choice sets (exclude holdout and attention checks)
  regular_sets <- choice_sets[!grepl("holdout_|attention_", names(choice_sets))]
  
  # Define true population parameters
  true_population_params <- list(
    intercept = 0.0,
    salary = 0.04,  # per $1K
    training = 0.10,  # per $1K
    manager_good = 0.6,  # good vs average
    flexibility_hybrid = 0.3,  # hybrid vs onsite
    flexibility_remote = 0.25  # remote vs onsite
  )
  
  # Generate individual-level parameters
  individual_params <- list()
  for (i in 1:n_respondents) {
    # Add individual heterogeneity
    individual_params[[i]] <- map_dbl(true_population_params, ~ .x + rnorm(1, 0, 0.1))
  }
  
  # Generate choice data
  choice_data <- list()
  observation_id <- 1
  
  for (respondent_id in 1:n_respondents) {
    respondent_params <- individual_params[[respondent_id]]
    
    # Generate demographics
    demographics <- list(
      age = sample(25:55, 1),
      gender = sample(c("male", "female"), 1),
      education = sample(c("bachelors", "masters"), 1),
      workExperience = sample(c("3-5", "6-10", "11-15"), 1),
      startTime = Sys.time() - runif(1, 0, 3600)
    )
    
    # Generate responses for each task
    responses <- list()
    
    for (task_id in 1:min(n_tasks, length(regular_sets))) {
      task_key <- names(regular_sets)[task_id]
      task_data <- regular_sets[[task_key]]
      alternatives <- task_data$alternatives
      
      # Calculate utilities for each alternative
      utilities <- c()
      for (alt_name in names(alternatives)) {
        alt_data <- alternatives[[alt_name]]
        
        # Calculate utility
        utility <- respondent_params$intercept +
          respondent_params$salary * alt_data$salary +
          respondent_params$training * alt_data$training +
          respondent_params$manager_good * (alt_data$manager == "good") +
          respondent_params$flexibility_hybrid * (alt_data$flexibility == "hybrid") +
          respondent_params$flexibility_remote * (alt_data$flexibility == "remote") +
          rnorm(1, 0, 0.25)  # Random error
        
        utilities <- c(utilities, utility)
      }
      
      # Calculate choice probabilities
      exp_utilities <- exp(utilities)
      choice_probs <- exp_utilities / sum(exp_utilities)
      
      # Make choice
      chosen_alternative <- sample(1:length(utilities), 1, prob = choice_probs)
      
      # Record response
      response <- list(
        taskId = task_key,
        taskNumber = task_id,
        selectedAlternative = chosen_alternative - 1,  # 0-indexed
        selectedOption = LETTERS[chosen_alternative],
        responseTime = sample(5000:15000, 1),
        timestamp = Sys.time()
      )
      
      responses[[length(responses) + 1]] <- response
      
      # Create choice data rows
      for (alt_index in 1:length(alternatives)) {
        alt_name <- names(alternatives)[alt_index]
        alt_data <- alternatives[[alt_name]]
        
        choice_row <- data.frame(
          respondent_id = paste0("sim_", respondent_id),
          task_id = task_key,
          alternative_id = alt_index,
          choice = ifelse(alt_index == chosen_alternative, 1, 0),
          salary = alt_data$salary,
          training = alt_data$training,
          manager = alt_data$manager,
          flexibility = alt_data$flexibility,
          stringsAsFactors = FALSE
        )
        
        choice_data[[observation_id]] <- choice_row
        observation_id <- observation_id + 1
      }
    }
    
    # Create JSON response file
    json_response <- list(
      studyName = study_config$study$name,
      demographics = demographics,
      responses = responses,
      completionTime = Sys.time(),
      totalTime = sample(300000:600000, 1)
    )
    
    # Save JSON file
    json_file <- file.path("survey", "data", paste0("conjoint_survey_response_sim_", respondent_id, ".json"))
    if (!dir.exists(dirname(json_file))) {
      dir.create(dirname(json_file), recursive = TRUE)
    }
    writeLines(jsonlite::toJSON(json_response, pretty = TRUE, auto_unbox = TRUE), json_file)
  }
  
  # Combine choice data
  choice_df <- bind_rows(choice_data)
  
  # Add demographics
  demographics_df <- map_dfr(1:n_respondents, function(i) {
    data.frame(
      respondent_id = paste0("sim_", i),
      age = sample(25:55, 1),
      gender = sample(c("male", "female"), 1),
      education = sample(c("bachelors", "masters"), 1),
      work_experience = sample(c("3-5", "6-10", "11-15"), 1),
      stringsAsFactors = FALSE
    )
  })
  
  choice_df <- choice_df %>%
    left_join(demographics_df, by = "respondent_id")
  
  return(list(
    choice_data = choice_df,
    true_parameters = true_population_params,
    individual_parameters = individual_params
  ))
}

# Function to run full pipeline test
test_pipeline <- function(n_respondents = 30, n_tasks = 12) {
  cat("Testing full conjoint analysis pipeline...\n")
  cat("Parameters: n_respondents =", n_respondents, ", n_tasks =", n_tasks, "\n")
  
  # Step 1: Generate synthetic data
  cat("\n1. Generating synthetic data...\n")
  synthetic_data <- generate_synthetic_data(n_respondents, n_tasks)
  
  # Step 2: Run data preparation
  cat("\n2. Running data preparation...\n")
  tryCatch({
    source("analysis/01_data_preparation.R")
    data_results <- prepare_conjoint_data()
    cat("   Data preparation: SUCCESS\n")
  }, error = function(e) {
    cat("   Data preparation: FAILED -", e$message, "\n")
    return(NULL)
  })
  
  # Step 3: Run hierarchical Bayes (if data preparation succeeded)
  if (!is.null(data_results)) {
    cat("\n3. Running hierarchical Bayes...\n")
    tryCatch({
      source("analysis/02_hierarchical_bayes.R")
      hb_results <- run_hierarchical_bayes()
      cat("   Hierarchical Bayes: SUCCESS\n")
    }, error = function(e) {
      cat("   Hierarchical Bayes: FAILED -", e$message, "\n")
      return(NULL)
    })
  }
  
  # Step 4: Run part-worths analysis (if HB succeeded)
  if (!is.null(hb_results)) {
    cat("\n4. Running part-worths analysis...\n")
    tryCatch({
      source("analysis/03_part_worths.R")
      pw_results <- run_part_worths_analysis()
      cat("   Part-worths analysis: SUCCESS\n")
    }, error = function(e) {
      cat("   Part-worths analysis: FAILED -", e$message, "\n")
      return(NULL)
    })
  }
  
  # Step 5: Run market simulation (if part-worths succeeded)
  if (!is.null(pw_results)) {
    cat("\n5. Running market simulation...\n")
    tryCatch({
      source("analysis/04_market_simulation.R")
      ms_results <- run_market_simulation()
      cat("   Market simulation: SUCCESS\n")
    }, error = function(e) {
      cat("   Market simulation: FAILED -", e$message, "\n")
      return(NULL)
    })
  }
  
  # Step 6: Run segmentation (if market simulation succeeded)
  if (!is.null(ms_results)) {
    cat("\n6. Running segmentation...\n")
    tryCatch({
      source("analysis/05_segmentation.R")
      seg_results <- run_segmentation_analysis()
      cat("   Segmentation: SUCCESS\n")
    }, error = function(e) {
      cat("   Segmentation: FAILED -", e$message, "\n")
      return(NULL)
    })
  }
  
  # Step 7: Run validation (if segmentation succeeded)
  if (!is.null(seg_results)) {
    cat("\n7. Running validation...\n")
    tryCatch({
      source("analysis/06_validation.R")
      val_results <- run_validation_analysis()
      cat("   Validation: SUCCESS\n")
    }, error = function(e) {
      cat("   Validation: FAILED -", e$message, "\n")
      return(NULL)
    })
  }
  
  # Summary
  cat("\nPipeline Test Summary:\n")
  cat("  Data generation: SUCCESS\n")
  cat("  Data preparation:", ifelse(!is.null(data_results), "SUCCESS", "FAILED"), "\n")
  cat("  Hierarchical Bayes:", ifelse(!is.null(hb_results), "SUCCESS", "FAILED"), "\n")
  cat("  Part-worths:", ifelse(!is.null(pw_results), "SUCCESS", "FAILED"), "\n")
  cat("  Market simulation:", ifelse(!is.null(ms_results), "SUCCESS", "FAILED"), "\n")
  cat("  Segmentation:", ifelse(!is.null(seg_results), "SUCCESS", "FAILED"), "\n")
  cat("  Validation:", ifelse(!is.null(val_results), "SUCCESS", "FAILED"), "\n")
  
  return(list(
    synthetic_data = synthetic_data,
    data_results = data_results,
    hb_results = hb_results,
    pw_results = pw_results,
    ms_results = ms_results,
    seg_results = seg_results,
    val_results = val_results
  ))
}

# Function to run power analysis
run_power_analysis <- function() {
  cat("Running power analysis...\n")
  
  # Test different sample sizes
  sample_sizes <- c(20, 30, 40, 50)
  n_tasks <- 12
  
  power_results <- list()
  
  for (n in sample_sizes) {
    cat("\nTesting sample size:", n, "\n")
    
    # Run multiple simulations
    n_simulations <- 5  # Reduced for speed
    
    simulation_results <- list()
    for (sim in 1:n_simulations) {
      cat("  Simulation", sim, "of", n_simulations, "\n")
      
      tryCatch({
        results <- test_pipeline(n, n_tasks)
        simulation_results[[sim]] <- results
      }, error = function(e) {
        cat("    Simulation failed:", e$message, "\n")
        simulation_results[[sim]] <- NULL
      })
    }
    
    # Calculate success rate
    successful_simulations <- sum(!map_lgl(simulation_results, is.null))
    success_rate <- successful_simulations / n_simulations
    
    power_results[[paste0("n_", n)]] <- list(
      sample_size = n,
      successful_simulations = successful_simulations,
      total_simulations = n_simulations,
      success_rate = success_rate
    )
  }
  
  # Create power analysis summary
  power_summary <- map_dfr(power_results, ~ as.data.frame(.x))
  
  # Save results
  if (!dir.exists("outputs/tables")) {
    dir.create("outputs/tables", recursive = TRUE)
  }
  
  write_csv(power_summary, "outputs/tables/power_analysis.csv")
  
  cat("\nPower Analysis Summary:\n")
  print(power_summary)
  
  return(power_summary)
}

# Run simulation if called directly
if (interactive()) {
  # Test with default parameters
  test_results <- test_pipeline(n_respondents = 30, n_tasks = 12)
  
  # Run power analysis
  power_results <- run_power_analysis()
  
  cat("\nSimulation complete!\n")
  cat("Check outputs/ directory for results\n")
}
