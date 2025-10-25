# Data Preparation for Research-Grade Conjoint Analysis
# Parse JSON responses, validate data, and create analysis dataset

library(tidyverse)
library(jsonlite)
library(yaml)

# Load analysis utilities
source("analysis/analysis_utils.R")

# Load configuration
config <- load_config("config")
study_config <- config$study
attributes_config <- config$attributes

cat("Preparing conjoint analysis data...\n")

# Function to parse JSON response files
parse_json_responses <- function(json_files) {
  all_responses <- list()
  
  for (file_path in json_files) {
    tryCatch({
      response_data <- jsonlite::fromJSON(file_path)
      
      # Extract basic info
      respondent_id <- basename(file_path) %>% 
        str_remove("conjoint_survey_response_") %>% 
        str_remove("\\.json$")
      
      # Parse demographics
      demographics <- response_data$demographics
      
      # Parse choice responses
      responses <- response_data$responses
      
      # Add respondent ID to each response
      if (is.data.frame(responses)) {
        responses$respondent_id <- respondent_id
        responses$demographics <- list(demographics)
      } else {
        responses <- map(responses, ~ {
          .x$respondent_id <- respondent_id
          .x$demographics <- demographics
          return(.x)
        })
      }
      
      all_responses[[respondent_id]] <- responses
      
    }, error = function(e) {
      cat("Error parsing file", file_path, ":", e$message, "\n")
    })
  }
  
  return(all_responses)
}

# Function to load choice sets
load_choice_sets <- function(choice_sets_file = "design/choice_sets.json") {
  if (!file.exists(choice_sets_file)) {
    stop("Choice sets file not found: ", choice_sets_file)
  }
  
  choice_sets <- jsonlite::fromJSON(choice_sets_file)
  return(choice_sets)
}

# Function to create long-format choice data
create_choice_data <- function(parsed_responses, choice_sets) {
  choice_data <- list()
  
  for (respondent_id in names(parsed_responses)) {
    respondent_responses <- parsed_responses[[respondent_id]]
    
    # Convert to data frame if it's a list
    if (is.list(respondent_responses) && !is.data.frame(respondent_responses)) {
      respondent_responses <- map_dfr(respondent_responses, ~ as.data.frame(.x))
    }
    
    # Process each task
    for (i in 1:nrow(respondent_responses)) {
      task_response <- respondent_responses[i, ]
      task_id <- task_response$taskId
      
      # Get choice set for this task
      if (task_id %in% names(choice_sets)) {
        task_choice_set <- choice_sets[[task_id]]
        alternatives <- task_choice_set$alternatives
        
        # Create rows for each alternative
        for (alt_name in names(alternatives)) {
          alt_data <- alternatives[[alt_name]]
          alt_index <- as.numeric(str_remove(alt_name, "alt_"))
          
          # Determine if this alternative was chosen
          chosen <- ifelse(alt_index == task_response$selectedAlternative + 1, 1, 0)
          
          # Create choice data row
          choice_row <- data.frame(
            respondent_id = respondent_id,
            task_id = task_id,
            alternative_id = alt_index,
            choice = chosen,
            salary = alt_data$salary,
            training = alt_data$training,
            manager = alt_data$manager,
            flexibility = alt_data$flexibility,
            stringsAsFactors = FALSE
          )
          
          choice_data[[length(choice_data) + 1]] <- choice_row
        }
      }
    }
  }
  
  # Combine all choice data
  if (length(choice_data) > 0) {
    choice_df <- bind_rows(choice_data)
  } else {
    choice_df <- data.frame()
  }
  
  return(choice_df)
}

# Function to add demographics to choice data
add_demographics <- function(choice_data, parsed_responses) {
  # Extract demographics for each respondent
  demographics_df <- map_dfr(names(parsed_responses), function(respondent_id) {
    respondent_data <- parsed_responses[[respondent_id]]
    
    # Get demographics from first response
    if (is.data.frame(respondent_data)) {
      demographics <- respondent_data$demographics[[1]]
    } else {
      demographics <- respondent_data[[1]]$demographics
    }
    
    data.frame(
      respondent_id = respondent_id,
      age = as.numeric(demographics$age),
      gender = demographics$gender,
      education = demographics$education,
      work_experience = demographics$workExperience,
      stringsAsFactors = FALSE
    )
  })
  
  # Merge with choice data
  choice_data_with_demo <- choice_data %>%
    left_join(demographics_df, by = "respondent_id")
  
  return(choice_data_with_demo)
}

# Function to validate choice data
validate_choice_data <- function(choice_data, attributes_config) {
  cat("Validating choice data...\n")
  
  validation_results <- validate_analysis_data(choice_data, attributes_config)
  
  if (!validation_results$is_valid) {
    cat("Data validation issues found:\n")
    
    if (!is.null(validation_results$missing_columns)) {
      cat("  Missing columns:", paste(validation_results$missing_columns, collapse = ", "), "\n")
    }
    
    if (!is.null(validation_results$missing_attributes)) {
      cat("  Missing attributes:", paste(validation_results$missing_attributes, collapse = ", "), "\n")
    }
    
    if (!is.null(validation_results$missing_values)) {
      cat("  Missing values:\n")
      print(validation_results$missing_values)
    }
    
    if (!is.null(validation_results$inconsistent_choices)) {
      cat("  Inconsistent choices:", nrow(validation_results$inconsistent_choices), "tasks\n")
    }
  } else {
    cat("Data validation passed\n")
  }
  
  return(validation_results)
}

# Function to create analysis dataset
create_analysis_dataset <- function(choice_data) {
  cat("Creating analysis dataset...\n")
  
  # Create effects-coded design matrix
  analysis_data <- create_effects_coded_matrix(choice_data, attributes_config)
  
  # Add interaction terms if needed
  # analysis_data$salary_training <- analysis_data$salary * analysis_data$training
  
  # Create choice indicator
  analysis_data$choice_indicator <- analysis_data$choice
  
  # Remove original choice column to avoid confusion
  analysis_data$choice <- NULL
  
  # Add task-alternative identifier
  analysis_data$task_alt_id <- paste(analysis_data$task_id, analysis_data$alternative_id, sep = "_")
  
  # Add respondent-task identifier for mlogit
  analysis_data$resp_task_id <- paste(analysis_data$respondent_id, analysis_data$task_id, sep = "_")
  
  return(analysis_data)
}

# Function to generate summary statistics
generate_summary_stats <- function(choice_data, analysis_data) {
  cat("Generating summary statistics...\n")
  
  summary_stats <- list(
    # Sample characteristics
    sample_size = length(unique(choice_data$respondent_id)),
    n_tasks = length(unique(choice_data$task_id)),
    n_observations = nrow(choice_data),
    n_choices = sum(choice_data$choice),
    
    # Task completion
    completion_rate = sum(choice_data$choice) / length(unique(choice_data$respondent_id)),
    
    # Demographics summary
    demographics_summary = if ("age" %in% names(choice_data)) {
      choice_data %>%
        select(respondent_id, age, gender, education, work_experience) %>%
        distinct() %>%
        summarise(
          mean_age = mean(age, na.rm = TRUE),
          sd_age = sd(age, na.rm = TRUE),
          n_male = sum(gender == "male", na.rm = TRUE),
          n_female = sum(gender == "female", na.rm = TRUE),
          n_bachelors = sum(education == "bachelors", na.rm = TRUE),
          n_masters = sum(education == "masters", na.rm = TRUE)
        )
    } else {
      NULL
    },
    
    # Choice patterns
    choice_patterns = choice_data %>%
      group_by(task_id) %>%
      summarise(
        n_alternatives = n(),
        n_choices = sum(choice),
        choice_rate = sum(choice) / n(),
        .groups = "drop"
      ) %>%
      summarise(
        mean_choice_rate = mean(choice_rate),
        min_choice_rate = min(choice_rate),
        max_choice_rate = max(choice_rate)
      )
  )
  
  return(summary_stats)
}

# Main data preparation function
prepare_conjoint_data <- function(survey_data_dir = "survey/data", 
                                 choice_sets_file = "design/choice_sets.json",
                                 output_dir = "analysis") {
  
  # Create output directory
  if (!dir.exists(output_dir)) {
    dir.create(output_dir, recursive = TRUE)
  }
  
  # Find JSON response files
  if (dir.exists(survey_data_dir)) {
    json_files <- list.files(survey_data_dir, pattern = "\\.json$", full.names = TRUE)
  } else {
    # Create demo data if no survey data exists
    cat("No survey data found. Creating demo data...\n")
    json_files <- create_demo_data(output_dir)
  }
  
  if (length(json_files) == 0) {
    stop("No JSON response files found in ", survey_data_dir)
  }
  
  cat("Found", length(json_files), "response files\n")
  
  # Parse responses
  parsed_responses <- parse_json_responses(json_files)
  cat("Parsed responses from", length(parsed_responses), "respondents\n")
  
  # Load choice sets
  choice_sets <- load_choice_sets(choice_sets_file)
  cat("Loaded", length(choice_sets), "choice sets\n")
  
  # Create choice data
  choice_data <- create_choice_data(parsed_responses, choice_sets)
  cat("Created choice data with", nrow(choice_data), "observations\n")
  
  # Add demographics
  choice_data <- add_demographics(choice_data, parsed_responses)
  
  # Validate data
  validation_results <- validate_choice_data(choice_data, attributes_config)
  
  # Create analysis dataset
  analysis_data <- create_analysis_dataset(choice_data)
  
  # Generate summary statistics
  summary_stats <- generate_summary_stats(choice_data, analysis_data)
  
  # Save datasets
  write_csv(choice_data, file.path(output_dir, "choice_data.csv"))
  write_csv(analysis_data, file.path(output_dir, "analysis_data.csv"))
  
  # Save summary statistics
  writeLines(jsonlite::toJSON(summary_stats, pretty = TRUE, auto_unbox = TRUE),
             file.path(output_dir, "summary_stats.json"))
  
  # Save validation results
  writeLines(jsonlite::toJSON(validation_results, pretty = TRUE, auto_unbox = TRUE),
             file.path(output_dir, "validation_results.json"))
  
  cat("Data preparation complete!\n")
  cat("Files saved to:", output_dir, "\n")
  cat("  - choice_data.csv: Raw choice data with demographics\n")
  cat("  - analysis_data.csv: Effects-coded data for analysis\n")
  cat("  - summary_stats.json: Summary statistics\n")
  cat("  - validation_results.json: Data validation results\n")
  
  return(list(
    choice_data = choice_data,
    analysis_data = analysis_data,
    summary_stats = summary_stats,
    validation_results = validation_results
  ))
}

# Function to create demo data for testing
create_demo_data <- function(output_dir) {
  # Create demo response files
  demo_dir <- file.path(output_dir, "demo_responses")
  if (!dir.exists(demo_dir)) {
    dir.create(demo_dir, recursive = TRUE)
  }
  
  # Generate demo responses
  n_demo_responses <- 5
  demo_files <- c()
  
  for (i in 1:n_demo_responses) {
    demo_response <- list(
      studyName = "Employee Preferences Conjoint Analysis",
      demographics = list(
        age = sample(25:55, 1),
        gender = sample(c("male", "female"), 1),
        education = sample(c("bachelors", "masters"), 1),
        workExperience = sample(c("3-5", "6-10", "11-15"), 1),
        startTime = Sys.time() - runif(1, 0, 3600)
      ),
      responses = list(
        list(
          taskId = "set_1",
          taskNumber = 1,
          selectedAlternative = sample(0:1, 1),
          selectedOption = sample(c("A", "B"), 1),
          responseTime = sample(5000:15000, 1),
          timestamp = Sys.time()
        ),
        list(
          taskId = "set_2", 
          taskNumber = 2,
          selectedAlternative = sample(0:1, 1),
          selectedOption = sample(c("A", "B"), 1),
          responseTime = sample(5000:15000, 1),
          timestamp = Sys.time()
        )
      ),
      completionTime = Sys.time(),
      totalTime = sample(300000:600000, 1)
    )
    
    demo_file <- file.path(demo_dir, paste0("conjoint_survey_response_", i, ".json"))
    writeLines(jsonlite::toJSON(demo_response, pretty = TRUE, auto_unbox = TRUE), demo_file)
    demo_files <- c(demo_files, demo_file)
  }
  
  return(demo_files)
}

# Run data preparation
if (interactive()) {
  # Interactive mode - run data preparation
  data_results <- prepare_conjoint_data()
  
  # Print summary
  cat("\nData Preparation Summary:\n")
  cat("Sample size:", data_results$summary_stats$sample_size, "\n")
  cat("Number of tasks:", data_results$summary_stats$n_tasks, "\n")
  cat("Total observations:", data_results$summary_stats$n_observations, "\n")
  cat("Completion rate:", round(data_results$summary_stats$completion_rate, 3), "\n")
  
  if (!is.null(data_results$summary_stats$demographics_summary)) {
    cat("Mean age:", round(data_results$summary_stats$demographics_summary$mean_age, 1), "\n")
    cat("Male/Female:", data_results$summary_stats$demographics_summary$n_male, "/", 
        data_results$summary_stats$demographics_summary$n_female, "\n")
  }
}
