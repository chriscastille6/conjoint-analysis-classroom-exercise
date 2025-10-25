# Design Utilities for Research-Grade Conjoint Analysis
# Helper functions for attribute encoding, validation, and design generation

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

# Create attribute encoding matrix
create_attribute_matrix <- function(attributes_config) {
  attrs <- attributes_config$attributes
  
  # Create full factorial design
  levels_list <- map(attrs, ~ .x$levels)
  full_design <- expand_grid(!!!levels_list)
  
  # Create encoding matrix
  encoding_matrix <- matrix(0, nrow = nrow(full_design), ncol = 0)
  col_names <- c()
  
  for (attr_name in names(attrs)) {
    attr_config <- attrs[[attr_name]]
    
    if (attr_config$type == "continuous") {
      # Linear coding for continuous attributes
      values <- as.numeric(full_design[[attr_name]])
      encoding_matrix <- cbind(encoding_matrix, values)
      col_names <- c(col_names, attr_name)
      
    } else if (attr_config$type == "categorical") {
      # Effects coding for categorical attributes
      levels <- attr_config$levels
      n_levels <- length(levels)
      
      if (n_levels == 2) {
        # Binary: 1 for second level, 0 for first level
        binary_encoding <- as.numeric(full_design[[attr_name]] == levels[2])
        encoding_matrix <- cbind(encoding_matrix, binary_encoding)
        col_names <- c(col_names, paste0(attr_name, "_", levels[2]))
        
      } else {
        # Effects coding: reference level omitted
        for (i in 1:(n_levels - 1)) {
          effects_encoding <- as.numeric(full_design[[attr_name]] == levels[i]) - 
                             as.numeric(full_design[[attr_name]] == levels[n_levels])
          encoding_matrix <- cbind(encoding_matrix, effects_encoding)
          col_names <- c(col_names, paste0(attr_name, "_", levels[i]))
        }
      }
    }
  }
  
  colnames(encoding_matrix) <- col_names
  
  # Combine with original design
  result <- cbind(full_design, encoding_matrix)
  
  return(list(
    design = full_design,
    encoding_matrix = encoding_matrix,
    col_names = col_names
  ))
}

# Validate design properties
validate_design <- function(design_matrix, attributes_config) {
  attrs <- attributes_config$attributes
  n_attrs <- length(attrs)
  
  # Convert design matrix to numeric for correlation analysis
  numeric_matrix <- design_matrix
  for (attr_name in names(attrs)) {
    if (attrs[[attr_name]]$type == "categorical") {
      # Convert categorical to numeric for correlation analysis
      levels <- attrs[[attr_name]]$levels
      numeric_matrix[[attr_name]] <- match(design_matrix[[attr_name]], levels)
    }
  }
  
  # Check for perfect correlation
  cor_matrix <- cor(numeric_matrix)
  diag(cor_matrix) <- 0
  max_correlation <- max(abs(cor_matrix), na.rm = TRUE)
  
  # Check level balance
  level_balance <- map_dbl(names(attrs), function(attr_name) {
    attr_config <- attrs[[attr_name]]
    if (attr_config$type == "categorical") {
      n_levels <- length(attr_config$levels)
      expected_frequency <- 1 / n_levels
      actual_frequencies <- table(design_matrix[[attr_name]]) / nrow(design_matrix)
      max_deviation <- max(abs(actual_frequencies - expected_frequency))
      return(max_deviation)
    } else {
      return(0)  # Continuous attributes don't need balance check
    }
  })
  
  # Check for dominance
  dominance_check <- check_dominance(design_matrix, attributes_config)
  
  validation_results <- list(
    max_correlation = max_correlation,
    level_balance = level_balance,
    dominance_issues = dominance_check,
    is_valid = max_correlation < 0.95 && all(level_balance < 0.1) && length(dominance_check) == 0
  )
  
  return(validation_results)
}

# Check for dominated alternatives
check_dominance <- function(design_matrix, attributes_config) {
  attrs <- attributes_config$attributes
  dominance_issues <- c()
  
  # Get attribute names and directions (higher is better for all in this study)
  attr_names <- names(attrs)
  
  # Check each pair of alternatives
  for (i in 1:(nrow(design_matrix) - 1)) {
    for (j in (i + 1):nrow(design_matrix)) {
      alt1 <- design_matrix[i, ]
      alt2 <- design_matrix[j, ]
      
      # Check if one alternative dominates another
      dominates_1_2 <- all(alt1[attr_names] >= alt2[attr_names]) && 
                      any(alt1[attr_names] > alt2[attr_names])
      dominates_2_1 <- all(alt2[attr_names] >= alt1[attr_names]) && 
                      any(alt2[attr_names] > alt1[attr_names])
      
      if (dominates_1_2) {
        dominance_issues <- c(dominance_issues, 
                              paste("Alternative", i, "dominates alternative", j))
      } else if (dominates_2_1) {
        dominance_issues <- c(dominance_issues, 
                              paste("Alternative", j, "dominates alternative", i))
      }
    }
  }
  
  return(dominance_issues)
}

# Calculate design efficiency metrics
calculate_design_efficiency <- function(design_matrix, prior_covariance = NULL) {
  if (is.null(prior_covariance)) {
    prior_covariance <- diag(ncol(design_matrix))
  }
  
  # Calculate information matrix
  info_matrix <- t(design_matrix) %*% design_matrix
  
  # Calculate D-efficiency
  det_info <- det(info_matrix)
  det_prior <- det(prior_covariance)
  d_efficiency <- (det_info / det_prior)^(1/ncol(design_matrix))
  
  # Calculate A-efficiency (trace of inverse)
  if (det_info > 1e-10) {
    inv_info <- solve(info_matrix)
    a_efficiency <- ncol(design_matrix) / sum(diag(inv_info))
  } else {
    a_efficiency <- 0
  }
  
  # Calculate G-efficiency (maximum prediction variance)
  if (det_info > 1e-10) {
    prediction_variances <- diag(design_matrix %*% inv_info %*% t(design_matrix))
    g_efficiency <- 1 / max(prediction_variances)
  } else {
    g_efficiency <- 0
  }
  
  return(list(
    d_efficiency = d_efficiency,
    a_efficiency = a_efficiency,
    g_efficiency = g_efficiency,
    information_matrix = info_matrix
  ))
}

# Generate choice sets from design matrix
generate_choice_sets <- function(design_matrix, n_sets, n_alts_per_set, 
                                balance_levels = TRUE, seed = NULL) {
  if (!is.null(seed)) set.seed(seed)
  
  n_profiles <- nrow(design_matrix)
  choice_sets <- list()
  
  for (set_id in 1:n_sets) {
    if (balance_levels) {
      # Try to balance attribute levels across choice sets
      set_profiles <- sample(n_profiles, n_alts_per_set)
      
      # Check for level balance and dominance
      attempts <- 0
      max_attempts <- 100
      
      while (attempts < max_attempts) {
        # Check for dominance
        set_matrix <- design_matrix[set_profiles, ]
        dominance_issues <- check_dominance(set_matrix, 
                                          list(attributes = list(
                                            salary = list(type = "continuous"),
                                            training = list(type = "continuous"),
                                            manager = list(type = "categorical"),
                                            flexibility = list(type = "categorical")
                                          )))
        
        if (length(dominance_issues) == 0) {
          break
        }
        
        # Resample if dominance found
        set_profiles <- sample(n_profiles, n_alts_per_set)
        attempts <- attempts + 1
      }
    } else {
      set_profiles <- sample(n_profiles, n_alts_per_set)
    }
    
    choice_sets[[set_id]] <- list(
      set_id = set_id,
      profiles = set_profiles,
      alternatives = design_matrix[set_profiles, ]
    )
  }
  
  return(choice_sets)
}

# Format choice sets for survey display
format_choice_sets_for_survey <- function(choice_sets, attributes_config) {
  formatted_sets <- list()
  
  for (set in choice_sets) {
    formatted_alternatives <- list()
    
    for (alt_id in 1:length(set$profiles)) {
      profile_id <- set$profiles[alt_id]
      profile <- set$alternatives[alt_id, ]
      
      formatted_alt <- list()
      for (attr_name in names(attributes_config$attributes)) {
        attr_config <- attributes_config$attributes[[attr_name]]
        level_value <- profile[[attr_name]]
        
        # Get display description
        if (attr_name %in% names(attributes_config$level_descriptions)) {
          display_text <- attributes_config$level_descriptions[[attr_name]][[as.character(level_value)]]
        } else {
          display_text <- as.character(level_value)
        }
        
        formatted_alt[[attr_name]] <- list(
          value = level_value,
          display = display_text
        )
      }
      
      formatted_alternatives[[paste0("alt_", alt_id)]] <- formatted_alt
    }
    
    formatted_sets[[paste0("set_", set$set_id)]] <- list(
      set_id = set$set_id,
      alternatives = formatted_alternatives
    )
  }
  
  return(formatted_sets)
}

# Export choice sets to JSON for survey
export_choice_sets_json <- function(choice_sets, output_file) {
  json_data <- jsonlite::toJSON(choice_sets, pretty = TRUE, auto_unbox = TRUE)
  writeLines(json_data, output_file)
}

# Create design summary report
create_design_summary <- function(design_matrix, choice_sets, attributes_config, 
                                 efficiency_metrics = NULL) {
  attrs <- attributes_config$attributes
  n_attrs <- length(attrs)
  n_levels_total <- sum(map_dbl(attrs, ~ length(.x$levels)))
  
  summary_report <- list(
    design_properties = list(
      n_attributes = n_attrs,
      n_levels_total = n_levels_total,
      n_profiles = nrow(design_matrix),
      n_choice_sets = length(choice_sets),
      n_alternatives_per_set = length(choice_sets[[1]]$profiles)
    ),
    
    attribute_summary = map(names(attrs), function(attr_name) {
      attr_config <- attrs[[attr_name]]
      list(
        name = attr_name,
        type = attr_config$type,
        n_levels = length(attr_config$levels),
        levels = attr_config$levels
      )
    }),
    
    efficiency_metrics = efficiency_metrics,
    
    validation_results = validate_design(design_matrix, attributes_config)
  )
  
  return(summary_report)
}
