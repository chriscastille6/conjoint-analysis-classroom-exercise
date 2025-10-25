# Analysis Utilities for Research-Grade Conjoint Analysis
# Shared functions for utility calculations, formatting, and analysis

library(tidyverse)
library(yaml)

# Load configuration files
load_config <- function(config_dir = "config") {
  study_config <- yaml::read_yaml(file.path(config_dir, "study_config.yaml"))
  attributes_config <- yaml::read_yaml(file.path(config_dir, "attributes.yaml"))
  
  list(
    study = study_config,
    attributes = attributes_config
  )
}

# Format attribute names for display
format_attribute_name <- function(attr_name) {
  attr_labels <- list(
    "salary" = "Base Salary",
    "training" = "Training Budget",
    "manager" = "Manager Quality", 
    "flexibility" = "Work Flexibility"
  )
  
  return(attr_labels[[attr_name]] %||% attr_name)
}

# Format attribute values for display
format_attribute_value <- function(attr_name, attr_value) {
  if (attr_name == "salary") {
    return(paste0("$", attr_value, "K"))
  } else if (attr_name == "training") {
    return(ifelse(attr_value == 0, "None", paste0("$", attr_value, "K")))
  } else if (attr_name == "manager") {
    return(ifelse(attr_value == "good", "Good", "Average"))
  } else if (attr_name == "flexibility") {
    labels <- list(
      "onsite" = "Onsite",
      "hybrid" = "Hybrid", 
      "remote" = "Remote"
    )
    return(labels[[attr_value]] %||% attr_value)
  }
  return(as.character(attr_value))
}

# Calculate attribute importance from part-worth utilities
calculate_attribute_importance <- function(part_worths, attributes_config) {
  attrs <- attributes_config$attributes
  importance_scores <- list()
  
  for (attr_name in names(attrs)) {
    attr_config <- attrs[[attr_name]]
    
    if (attr_config$type == "continuous") {
      # For continuous attributes, use range of utilities
      attr_utilities <- part_worths[grepl(paste0("^", attr_name), names(part_worths))]
      if (length(attr_utilities) > 0) {
        importance_scores[[attr_name]] <- max(attr_utilities) - min(attr_utilities)
      } else {
        importance_scores[[attr_name]] <- 0
      }
    } else if (attr_config$type == "categorical") {
      # For categorical attributes, use range of effects-coded utilities
      attr_utilities <- part_worths[grepl(paste0("^", attr_name), names(part_worths))]
      if (length(attr_utilities) > 0) {
        importance_scores[[attr_name]] <- max(attr_utilities) - min(attr_utilities)
      } else {
        importance_scores[[attr_name]] <- 0
      }
    }
  }
  
  # Convert to percentages
  total_importance <- sum(unlist(importance_scores))
  if (total_importance > 0) {
    importance_percentages <- map_dbl(importance_scores, ~ (.x / total_importance) * 100)
  } else {
    importance_percentages <- map_dbl(importance_scores, ~ 0)
  }
  
  return(list(
    scores = importance_scores,
    percentages = importance_percentages
  ))
}

# Calculate willingness-to-pay
calculate_wtp <- function(part_worths, attributes_config) {
  attrs <- attributes_config$attributes
  
  # Get salary coefficient (price attribute)
  salary_coef <- part_worths["salary"]
  if (is.na(salary_coef) || salary_coef == 0) {
    return(list())
  }
  
  wtp_values <- list()
  
  for (attr_name in names(attrs)) {
    if (attr_name == "salary") next  # Skip salary itself
    
    attr_config <- attrs[[attr_name]]
    
    if (attr_config$type == "continuous") {
      # For continuous attributes, WTP per unit change
      wtp_values[[paste0(attr_name, "_per_unit")]] <- part_worths[attr_name] / salary_coef
    } else if (attr_config$type == "categorical") {
      # For categorical attributes, WTP for each level vs reference
      attr_utilities <- part_worths[grepl(paste0("^", attr_name), names(part_worths))]
      for (level_name in names(attr_utilities)) {
        wtp_values[[level_name]] <- attr_utilities[level_name] / salary_coef
      }
    }
  }
  
  return(wtp_values)
}

# Create effects-coded design matrix
create_effects_coded_matrix <- function(choice_data, attributes_config) {
  attrs <- attributes_config$attributes
  
  # Start with original data
  design_matrix <- choice_data
  
  # Add effects-coded variables
  for (attr_name in names(attrs)) {
    attr_config <- attrs[[attr_name]]
    
    if (attr_config$type == "categorical") {
      levels <- attr_config$levels
      n_levels <- length(levels)
      
      if (n_levels == 2) {
        # Binary: 1 for second level, 0 for first level
        design_matrix[[paste0(attr_name, "_", levels[2])]] <- 
          as.numeric(choice_data[[attr_name]] == levels[2])
      } else {
        # Effects coding: reference level omitted
        for (i in 1:(n_levels - 1)) {
          design_matrix[[paste0(attr_name, "_", levels[i])]] <- 
            as.numeric(choice_data[[attr_name]] == levels[i]) - 
            as.numeric(choice_data[[attr_name]] == levels[n_levels])
        }
      }
    }
  }
  
  return(design_matrix)
}

# Calculate choice probabilities from utilities
calculate_choice_probabilities <- function(utilities) {
  # Softmax function
  exp_utilities <- exp(utilities)
  probabilities <- exp_utilities / sum(exp_utilities)
  return(probabilities)
}

# Calculate market shares
calculate_market_shares <- function(choice_probabilities, n_respondents = 1000) {
  # Aggregate choice probabilities across respondents
  if (is.matrix(choice_probabilities)) {
    # Multiple respondents
    market_shares <- colMeans(choice_probabilities)
  } else {
    # Single respondent
    market_shares <- choice_probabilities
  }
  
  return(market_shares)
}

# Create summary statistics table
create_summary_table <- function(data, group_var = NULL) {
  if (is.null(group_var)) {
    # Overall summary
    summary_stats <- data %>%
      summarise(
        n = n(),
        mean = mean(value, na.rm = TRUE),
        sd = sd(value, na.rm = TRUE),
        min = min(value, na.rm = TRUE),
        max = max(value, na.rm = TRUE),
        q25 = quantile(value, 0.25, na.rm = TRUE),
        q50 = quantile(value, 0.50, na.rm = TRUE),
        q75 = quantile(value, 0.75, na.rm = TRUE)
      )
  } else {
    # Grouped summary
    summary_stats <- data %>%
      group_by(!!sym(group_var)) %>%
      summarise(
        n = n(),
        mean = mean(value, na.rm = TRUE),
        sd = sd(value, na.rm = TRUE),
        min = min(value, na.rm = TRUE),
        max = max(value, na.rm = TRUE),
        q25 = quantile(value, 0.25, na.rm = TRUE),
        q50 = quantile(value, 0.50, na.rm = TRUE),
        q75 = quantile(value, 0.75, na.rm = TRUE),
        .groups = "drop"
      )
  }
  
  return(summary_stats)
}

# Format numbers for display
format_number <- function(x, digits = 3, percentage = FALSE) {
  if (percentage) {
    return(paste0(round(x * 100, digits), "%"))
  } else {
    return(round(x, digits))
  }
}

# Format confidence intervals
format_ci <- function(estimate, lower, upper, digits = 3) {
  return(paste0(
    round(estimate, digits), 
    " [", 
    round(lower, digits), 
    ", ", 
    round(upper, digits), 
    "]"
  ))
}

# Create color palette for attributes
get_attribute_colors <- function(attribute_names) {
  colors <- c(
    "salary" = "#E74C3C",
    "training" = "#3498DB", 
    "manager" = "#2ECC71",
    "flexibility" = "#F39C12"
  )
  
  return(colors[attribute_names])
}

# Validate analysis data
validate_analysis_data <- function(choice_data, attributes_config) {
  attrs <- attributes_config$attributes
  validation_results <- list()
  
  # Check required columns
  required_cols <- c("respondent_id", "task_id", "alternative_id", "choice")
  missing_cols <- setdiff(required_cols, names(choice_data))
  
  if (length(missing_cols) > 0) {
    validation_results$missing_columns <- missing_cols
  }
  
  # Check attribute columns
  attr_cols <- names(attrs)
  missing_attr_cols <- setdiff(attr_cols, names(choice_data))
  
  if (length(missing_attr_cols) > 0) {
    validation_results$missing_attributes <- missing_attr_cols
  }
  
  # Check for missing values
  missing_values <- choice_data %>%
    select(all_of(c(required_cols, attr_cols))) %>%
    summarise_all(~sum(is.na(.))) %>%
    pivot_longer(everything(), names_to = "column", values_to = "missing_count")
  
  if (any(missing_values$missing_count > 0)) {
    validation_results$missing_values <- missing_values %>%
      filter(missing_count > 0)
  }
  
  # Check choice consistency
  choice_summary <- choice_data %>%
    group_by(respondent_id, task_id) %>%
    summarise(
      n_alternatives = n(),
      n_choices = sum(choice, na.rm = TRUE),
      .groups = "drop"
    )
  
  inconsistent_choices <- choice_summary %>%
    filter(n_choices != 1)
  
  if (nrow(inconsistent_choices) > 0) {
    validation_results$inconsistent_choices <- inconsistent_choices
  }
  
  # Overall validation status
  validation_results$is_valid <- length(validation_results) == 0
  
  return(validation_results)
}

# Create analysis report summary
create_analysis_summary <- function(analysis_results, config) {
  summary <- list(
    study_info = list(
      name = config$study$study$name,
      version = config$study$study$version,
      analysis_date = Sys.time()
    ),
    
    sample_info = list(
      n_respondents = analysis_results$n_respondents,
      n_tasks = analysis_results$n_tasks,
      n_observations = analysis_results$n_observations
    ),
    
    model_info = list(
      model_type = analysis_results$model_type,
      convergence_status = analysis_results$convergence_status,
      rhat_max = analysis_results$rhat_max,
      ess_min = analysis_results$ess_min
    ),
    
    results_summary = list(
      attribute_importance = analysis_results$attribute_importance,
      wtp_summary = analysis_results$wtp_summary,
      market_simulation = analysis_results$market_simulation
    )
  )
  
  return(summary)
}

# Export results to CSV
export_results_csv <- function(results, output_dir = "outputs/tables") {
  if (!dir.exists(output_dir)) {
    dir.create(output_dir, recursive = TRUE)
  }
  
  # Export different result types
  if (!is.null(results$part_worths)) {
    write_csv(results$part_worths, file.path(output_dir, "part_worths.csv"))
  }
  
  if (!is.null(results$attribute_importance)) {
    write_csv(results$attribute_importance, file.path(output_dir, "attribute_importance.csv"))
  }
  
  if (!is.null(results$wtp)) {
    write_csv(results$wtp, file.path(output_dir, "wtp.csv"))
  }
  
  if (!is.null(results$market_simulation)) {
    write_csv(results$market_simulation, file.path(output_dir, "market_simulation.csv"))
  }
  
  if (!is.null(results$segmentation)) {
    write_csv(results$segmentation, file.path(output_dir, "segmentation.csv"))
  }
  
  if (!is.null(results$validation)) {
    write_csv(results$validation, file.path(output_dir, "validation.csv"))
  }
}

# Create diagnostic plots
create_diagnostic_plots <- function(model_results, output_dir = "outputs/figures") {
  if (!dir.exists(output_dir)) {
    dir.create(output_dir, recursive = TRUE)
  }
  
  plots <- list()
  
  # Trace plots
  if (!is.null(model_results$trace_plots)) {
    plots$trace_plots <- model_results$trace_plots
  }
  
  # Posterior distributions
  if (!is.null(model_results$posterior_plots)) {
    plots$posterior_plots <- model_results$posterior_plots
  }
  
  # Convergence diagnostics
  if (!is.null(model_results$convergence_plots)) {
    plots$convergence_plots <- model_results$convergence_plots
  }
  
  return(plots)
}
