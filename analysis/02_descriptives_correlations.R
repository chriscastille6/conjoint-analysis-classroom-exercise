# /Users/ccastille/Documents/GitHub/Website/cnjoint analysis/analysis/02_descriptives_correlations.R
# Compute descriptive statistics and correlation matrix for all items and composites
# This script provides means, SDs, Ns, and Pearson correlations for transparency
# RELEVANT FILES: utils/item_keys.R, 01_measurement_reliability.R, 03_bayesian_sex_test.R

# ============================================================================
# SETUP
# ============================================================================

# Set seed for reproducibility
set.seed(20251017)

# Load required packages
library(dplyr)      # For data manipulation
library(tidyr)      # For data reshaping
library(readr)      # For CSV I/O
library(tibble)     # For tibble data structures

# Source the item keys
source("/Users/ccastille/Documents/GitHub/Website/cnjoint analysis/analysis/utils/item_keys.R")

# ============================================================================
# DESCRIPTIVE STATISTICS FUNCTIONS
# ============================================================================

#' Compute descriptive statistics for all items and composites
#' @param data Data frame with survey responses
#' @param items Vector of item names to analyze
#' @return Data frame with descriptive statistics
compute_descriptives <- function(data, items) {
  message("\n=== Computing Descriptive Statistics ===")
  
  descriptives <- data.frame(
    variable = character(),
    n = numeric(),
    mean = numeric(),
    sd = numeric(),
    min = numeric(),
    max = numeric(),
    median = numeric(),
    stringsAsFactors = FALSE
  )
  
  for (item in items) {
    if (item %in% names(data)) {
      item_data <- data[[item]]
      item_data_clean <- item_data[!is.na(item_data)]
      
      if (length(item_data_clean) > 0) {
        desc <- data.frame(
          variable = item,
          n = length(item_data_clean),
          mean = round(mean(item_data_clean, na.rm = TRUE), 2),
          sd = round(sd(item_data_clean, na.rm = TRUE), 2),
          min = round(min(item_data_clean, na.rm = TRUE), 2),
          max = round(max(item_data_clean, na.rm = TRUE), 2),
          median = round(median(item_data_clean, na.rm = TRUE), 2),
          stringsAsFactors = FALSE
        )
        
        descriptives <- bind_rows(descriptives, desc)
        
        message(sprintf("%s: M = %.2f, SD = %.2f, N = %d", 
                        item, desc$mean, desc$sd, desc$n))
      }
    } else {
      warning(sprintf("Item '%s' not found in data", item))
    }
  }
  
  return(descriptives)
}

#' Compute descriptive statistics by sex
#' @param data Data frame with survey responses
#' @param items Vector of item names to analyze
#' @param sex_var Name of sex variable (default "gender")
#' @return Data frame with descriptive statistics by sex
compute_descriptives_by_sex <- function(data, items, sex_var = "gender") {
  message("\n=== Computing Descriptive Statistics by Sex ===")
  
  # Filter to Female and Male only
  data_sex <- data %>%
    filter(!!sym(sex_var) %in% c("Female", "Male"))
  
  if (nrow(data_sex) == 0) {
    warning("No Female or Male participants in data")
    return(NULL)
  }
  
  descriptives_by_sex <- data.frame()
  
  for (sex_group in c("Female", "Male")) {
    data_group <- data_sex %>% filter(!!sym(sex_var) == sex_group)
    
    message(sprintf("\n--- %s (N = %d) ---", sex_group, nrow(data_group)))
    
    for (item in items) {
      if (item %in% names(data_group)) {
        item_data <- data_group[[item]]
        item_data_clean <- item_data[!is.na(item_data)]
        
        if (length(item_data_clean) > 0) {
          desc <- data.frame(
            sex = sex_group,
            variable = item,
            n = length(item_data_clean),
            mean = round(mean(item_data_clean, na.rm = TRUE), 2),
            sd = round(sd(item_data_clean, na.rm = TRUE), 2),
            min = round(min(item_data_clean, na.rm = TRUE), 2),
            max = round(max(item_data_clean, na.rm = TRUE), 2),
            median = round(median(item_data_clean, na.rm = TRUE), 2),
            stringsAsFactors = FALSE
          )
          
          descriptives_by_sex <- bind_rows(descriptives_by_sex, desc)
        }
      }
    }
  }
  
  return(descriptives_by_sex)
}

# ============================================================================
# CORRELATION MATRIX FUNCTIONS
# ============================================================================

#' Compute correlation matrix with p-values
#' @param data Data frame with survey responses
#' @param items Vector of item names to correlate
#' @return List with correlation matrix and p-values
compute_correlation_matrix <- function(data, items) {
  message("\n=== Computing Correlation Matrix ===")
  
  # Extract items that exist in data
  items_present <- items[items %in% names(data)]
  
  if (length(items_present) < 2) {
    warning("Fewer than 2 items available for correlation")
    return(NULL)
  }
  
  # Extract data for correlation
  cor_data <- data[, items_present, drop = FALSE]
  
  # Remove rows with all missing
  cor_data_clean <- cor_data[rowSums(!is.na(cor_data)) > 0, ]
  
  # Compute correlation matrix with pairwise deletion
  cor_matrix <- cor(cor_data_clean, use = "pairwise.complete.obs")
  
  # Compute p-values using cor.test for each pair
  n_items <- length(items_present)
  p_matrix <- matrix(NA, nrow = n_items, ncol = n_items)
  rownames(p_matrix) <- items_present
  colnames(p_matrix) <- items_present
  
  for (i in 1:n_items) {
    for (j in 1:n_items) {
      if (i != j) {
        test_result <- cor.test(cor_data_clean[[items_present[i]]], 
                                cor_data_clean[[items_present[j]]], 
                                use = "pairwise.complete.obs")
        p_matrix[i, j] <- test_result$p.value
      } else {
        p_matrix[i, j] <- NA
      }
    }
  }
  
  # Compute sample sizes for each pair
  n_matrix <- matrix(NA, nrow = n_items, ncol = n_items)
  rownames(n_matrix) <- items_present
  colnames(n_matrix) <- items_present
  
  for (i in 1:n_items) {
    for (j in 1:n_items) {
      pair_data <- cor_data_clean[, c(items_present[i], items_present[j])]
      n_matrix[i, j] <- sum(complete.cases(pair_data))
    }
  }
  
  message(sprintf("Correlation matrix computed for %d items", n_items))
  message(sprintf("Pairwise N range: %d to %d", 
                  min(n_matrix, na.rm = TRUE), 
                  max(n_matrix, na.rm = TRUE)))
  
  return(list(
    cor = cor_matrix,
    p = p_matrix,
    n = n_matrix
  ))
}

#' Format correlation matrix for export
#' @param cor_result List from compute_correlation_matrix
#' @return Data frame with correlations formatted for CSV
format_correlation_table <- function(cor_result) {
  if (is.null(cor_result)) {
    return(NULL)
  }
  
  cor_matrix <- cor_result$cor
  p_matrix <- cor_result$p
  n_matrix <- cor_result$n
  
  # Create formatted table with r (p) [n]
  n_items <- nrow(cor_matrix)
  items <- rownames(cor_matrix)
  
  cor_table <- data.frame(variable = items)
  
  for (j in 1:n_items) {
    col_values <- character(n_items)
    
    for (i in 1:n_items) {
      if (i == j) {
        col_values[i] <- "—"
      } else {
        r_val <- sprintf("%.2f", cor_matrix[i, j])
        p_val <- p_matrix[i, j]
        n_val <- n_matrix[i, j]
        
        # Add significance stars
        if (!is.na(p_val)) {
          if (p_val < 0.001) {
            sig <- "***"
          } else if (p_val < 0.01) {
            sig <- "**"
          } else if (p_val < 0.05) {
            sig <- "*"
          } else {
            sig <- ""
          }
        } else {
          sig <- ""
        }
        
        col_values[i] <- sprintf("%s%s [n=%d]", r_val, sig, n_val)
      }
    }
    
    cor_table[[items[j]]] <- col_values
  }
  
  return(cor_table)
}

# ============================================================================
# MAIN ANALYSIS FUNCTION
# ============================================================================

#' Run complete descriptives and correlation analysis
#' @param data Data frame with survey responses
#' @return List with all descriptive results
run_descriptives_analysis <- function(data) {
  message("\n", "=" %>% rep(70) %>% paste(collapse = ""))
  message("DESCRIPTIVE STATISTICS & CORRELATIONS")
  message("=" %>% rep(70) %>% paste(collapse = ""))
  
  # Validate items
  if (!validate_items(data, all_assessment_items)) {
    stop("Required items missing from data")
  }
  
  # Apply reverse coding (though none needed per IRB)
  data <- apply_reverse_coding(data)
  
  # Compute scale composites
  message("\n### COMPUTING SCALE COMPOSITES ###")
  
  data$learning_composite <- compute_scale_composite(
    data, learning_composite_items, "Learning Composite"
  )
  
  data$reaction_composite <- compute_scale_composite(
    data, reaction_composite_items, "Reaction Composite"
  )
  
  # All variables for analysis (items + composites)
  analysis_vars <- c(all_assessment_items, "learning_composite", "reaction_composite")
  
  # Overall descriptives
  message("\n### OVERALL DESCRIPTIVE STATISTICS ###")
  descriptives_overall <- compute_descriptives(data, analysis_vars)
  
  # Descriptives by sex
  descriptives_by_sex <- compute_descriptives_by_sex(data, 
                                                      c(analysis_vars), 
                                                      sex_var = "gender")
  
  # Correlation matrix
  message("\n### CORRELATION MATRIX ###")
  correlations <- compute_correlation_matrix(data, analysis_vars)
  correlation_table <- format_correlation_table(correlations)
  
  return(list(
    descriptives_overall = descriptives_overall,
    descriptives_by_sex = descriptives_by_sex,
    correlations = correlations,
    correlation_table = correlation_table,
    data_with_composites = data
  ))
}

# ============================================================================
# EXPORT RESULTS
# ============================================================================

#' Export descriptive results to CSV
#' @param results List of descriptive results from run_descriptives_analysis
#' @param output_dir Directory to save results
export_descriptives_results <- function(results, output_dir) {
  if (!dir.exists(output_dir)) {
    dir.create(output_dir, recursive = TRUE)
  }
  
  # Export descriptives
  write_csv(results$descriptives_overall, 
            file.path(output_dir, "descriptives_overall.csv"))
  message(sprintf("\nSaved: %s", file.path(output_dir, "descriptives_overall.csv")))
  
  if (!is.null(results$descriptives_by_sex)) {
    write_csv(results$descriptives_by_sex, 
              file.path(output_dir, "descriptives_by_sex.csv"))
    message(sprintf("Saved: %s", file.path(output_dir, "descriptives_by_sex.csv")))
  }
  
  # Export correlation table
  if (!is.null(results$correlation_table)) {
    write_csv(results$correlation_table, 
              file.path(output_dir, "correlations.csv"))
    message(sprintf("Saved: %s", file.path(output_dir, "correlations.csv")))
  }
  
  # Export raw correlation matrices
  if (!is.null(results$correlations)) {
    write_csv(as.data.frame(results$correlations$cor) %>% 
                rownames_to_column("variable"), 
              file.path(output_dir, "correlation_matrix_r.csv"))
    message(sprintf("Saved: %s", file.path(output_dir, "correlation_matrix_r.csv")))
    
    write_csv(as.data.frame(results$correlations$p) %>% 
                rownames_to_column("variable"), 
              file.path(output_dir, "correlation_matrix_p.csv"))
    message(sprintf("Saved: %s", file.path(output_dir, "correlation_matrix_p.csv")))
    
    write_csv(as.data.frame(results$correlations$n) %>% 
                rownames_to_column("variable"), 
              file.path(output_dir, "correlation_matrix_n.csv"))
    message(sprintf("Saved: %s", file.path(output_dir, "correlation_matrix_n.csv")))
  }
  
  message("\nDescriptive analysis complete!")
}

# ============================================================================
# EXAMPLE USAGE (commented out until real data available)
# ============================================================================

# # Load data
# data <- read_csv("/path/to/survey_data.csv")
# 
# # Run analysis
# descriptives_results <- run_descriptives_analysis(data)
# 
# # Export results
# export_descriptives_results(descriptives_results, 
#                             "/Users/ccastille/Documents/GitHub/Website/cnjoint analysis/outputs")

message("\n02_descriptives_correlations.R loaded successfully.")
message("Ready to analyze survey data.")
message("Usage: descriptives_results <- run_descriptives_analysis(your_data)")


