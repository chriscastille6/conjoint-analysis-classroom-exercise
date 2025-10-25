# Option Validation Script
# Validates all conjoint analysis options against baseline and $5K net loss requirement

library(yaml)
library(tidyverse)
library(knitr)
library(rmarkdown)

# Load baseline configuration
config <- read_yaml("analysis/baseline.yml")

# Extract baseline values
baseline_components <- config$components
baseline_total <- config$baseline_total
reduced_total <- config$reduced_total
net_loss_required <- config$net_loss_required

# Define all choice tasks (CORRECTED - from student_survey.html)
# Each task has options A and B with: salary, training, manager, flexibility
choice_tasks <- list(
  task1 = list(
    A = list(salary = 45.0, training = 1.0, manager = "average", flexibility = "onsite"),
    B = list(salary = 37.0, training = 4.5, manager = "good", flexibility = "hybrid")
  ),
  task2 = list(
    A = list(salary = 43.5, training = 2.5, manager = "average", flexibility = "onsite"),
    B = list(salary = 39.75, training = 2.5, manager = "average", flexibility = "remote")
  ),
  task3 = list(
    A = list(salary = 38.5, training = 4.5, manager = "good", flexibility = "onsite"),
    B = list(salary = 38.25, training = 4.0, manager = "average", flexibility = "remote")
  ),
  task4 = list(
    A = list(salary = 38.0, training = 3.5, manager = "good", flexibility = "hybrid"),
    B = list(salary = 38.75, training = 3.5, manager = "average", flexibility = "remote")
  ),
  task5 = list(
    A = list(salary = 42.0, training = 2.5, manager = "average", flexibility = "hybrid"),
    B = list(salary = 39.5, training = 3.5, manager = "good", flexibility = "onsite")
  ),
  task6 = list(
    A = list(salary = 38.25, training = 4.0, manager = "average", flexibility = "remote"),
    B = list(salary = 39.0, training = 2.5, manager = "good", flexibility = "hybrid")
  ),
  task7 = list(
    A = list(salary = 36.25, training = 3.0, manager = "good", flexibility = "remote"),
    B = list(salary = 44.5, training = 1.5, manager = "average", flexibility = "onsite")
  ),
  task8 = list(
    A = list(salary = 36.5, training = 5.0, manager = "good", flexibility = "hybrid"),
    B = list(salary = 43.0, training = 3.0, manager = "average", flexibility = "onsite")
  )
)

# Function to compute total compensation for an option
compute_total_comp <- function(option) {
  # Start with fixed components
  total <- baseline_components$annual_raises +
           baseline_components$health +
           baseline_components$retirement +
           baseline_components$pto
  
  # Add salary (in thousands)
  total <- total + (option$salary * 1000)
  
  # Add training/development (tuition + certifications)
  training_total <- option$training * 1000
  total <- total + training_total
  
  # Add manager cost
  manager_cost <- ifelse(option$manager == "good", 
                         config$manager_rules$good, 
                         config$manager_rules$average)
  total <- total + manager_cost
  
  # Add flexibility cost
  flex_cost <- switch(option$flexibility,
                      "onsite" = config$flexibility_rules$onsite,
                      "hybrid" = config$flexibility_rules$hybrid,
                      "remote" = config$flexibility_rules$remote,
                      0)
  total <- total + flex_cost
  
  return(total)
}

# Function to compute component breakdown
compute_breakdown <- function(option) {
  training_total <- option$training * 1000
  
  # Split training between tuition and certifications
  if (training_total > 2500) {
    tuition <- min(3000, training_total - 500)
    certifications <- max(500, training_total - tuition)
  } else if (training_total > 0) {
    tuition <- max(500, training_total * 0.6)
    certifications <- max(0, training_total - tuition)
  } else {
    tuition <- 0
    certifications <- 0
  }
  
  manager_cost <- ifelse(option$manager == "good", 
                         config$manager_rules$good, 
                         config$manager_rules$average)
  
  flex_cost <- switch(option$flexibility,
                      "onsite" = config$flexibility_rules$onsite,
                      "hybrid" = config$flexibility_rules$hybrid,
                      "remote" = config$flexibility_rules$remote,
                      0)
  
  breakdown <- list(
    base_salary = option$salary * 1000,
    annual_raises = baseline_components$annual_raises,
    health = baseline_components$health,
    retirement = baseline_components$retirement,
    pto = baseline_components$pto,
    tuition = tuition,
    certifications = certifications,
    managerial_training = manager_cost,
    flexibility = flex_cost
  )
  
  return(breakdown)
}

# Validate all options
validation_results <- list()

for (task_name in names(choice_tasks)) {
  task <- choice_tasks[[task_name]]
  
  for (option_name in c("A", "B")) {
    option <- task[[option_name]]
    
    # Compute total and breakdown
    total <- compute_total_comp(option)
    breakdown <- compute_breakdown(option)
    
    # Compute deltas from baseline
    deltas <- map2_dbl(breakdown, baseline_components[names(breakdown)], 
                       ~.x - .y)
    
    # Compute percent changes
    pct_changes <- map2_dbl(breakdown, baseline_components[names(breakdown)],
                            ~if(.y == 0) 0 else ((.x - .y) / .y * 100))
    
    # Check if total equals $59K
    total_valid <- abs(total - reduced_total) < 1
    
    # Check if net loss equals $5K
    net_loss <- baseline_total - total
    loss_valid <- abs(net_loss - net_loss_required) < 1
    
    # Store results
    validation_results[[paste0(task_name, "_", option_name)]] <- list(
      task = task_name,
      option = option_name,
      salary_k = option$salary,
      training_k = option$training,
      manager = option$manager,
      flexibility = option$flexibility,
      total = total,
      net_loss = net_loss,
      total_valid = total_valid,
      loss_valid = loss_valid,
      breakdown = breakdown,
      deltas = deltas,
      pct_changes = pct_changes
    )
  }
}

# Create summary table
summary_df <- map_df(validation_results, function(result) {
  tibble(
    Task = result$task,
    Option = result$option,
    Salary_K = result$salary_k,
    Training_K = result$training_k,
    Manager = result$manager,
    Flexibility = result$flexibility,
    Total = result$total,
    Net_Loss = result$net_loss,
    Total_Valid = result$total_valid,
    Loss_Valid = result$loss_valid
  )
})

# Identify issues
issues <- summary_df %>%
  filter(!Total_Valid | !Loss_Valid) %>%
  mutate(Issue = case_when(
    !Total_Valid & !Loss_Valid ~ "Total ≠ $59K AND Net loss ≠ $5K",
    !Total_Valid ~ "Total ≠ $59K",
    !Loss_Valid ~ "Net loss ≠ $5K",
    TRUE ~ "Unknown"
  ))

# Create detailed breakdown table
breakdown_df <- map_df(validation_results, function(result) {
  breakdown <- result$breakdown
  deltas <- result$deltas
  pct_changes <- result$pct_changes
  
  map_df(names(breakdown), function(comp) {
    tibble(
      Task = result$task,
      Option = result$option,
      Component = comp,
      Baseline = baseline_components[[comp]],
      Option_Value = breakdown[[comp]],
      Delta = deltas[[comp]],
      Pct_Change = pct_changes[[comp]]
    )
  })
})

# Save outputs
dir.create("artifacts/reports", showWarnings = FALSE, recursive = TRUE)

write_csv(summary_df, "artifacts/reports/option_validation_summary.csv")
write_csv(issues, "artifacts/reports/option_validation_issues.csv")
write_csv(breakdown_df, "artifacts/reports/option_breakdown_details.csv")

# Generate HTML report
cat("# Option Validation Report\n\n", file = "artifacts/reports/validation_report.md")
cat("## Summary\n\n", file = "artifacts/reports/validation_report.md", append = TRUE)
cat(sprintf("- Total options validated: %d\n", nrow(summary_df)), 
    file = "artifacts/reports/validation_report.md", append = TRUE)
cat(sprintf("- Options with issues: %d\n\n", nrow(issues)), 
    file = "artifacts/reports/validation_report.md", append = TRUE)

if (nrow(issues) > 0) {
  cat("## Issues Found\n\n", file = "artifacts/reports/validation_report.md", append = TRUE)
  cat(kable(issues, format = "markdown"), 
      file = "artifacts/reports/validation_report.md", append = TRUE)
  cat("\n\n", file = "artifacts/reports/validation_report.md", append = TRUE)
}

cat("## All Options Summary\n\n", file = "artifacts/reports/validation_report.md", append = TRUE)
cat(kable(summary_df, format = "markdown"), 
    file = "artifacts/reports/validation_report.md", append = TRUE)

# Render to HTML
rmarkdown::render("artifacts/reports/validation_report.md", 
                  output_format = "html_document",
                  output_file = "validation_report.html")

# Print summary
cat("\n=== VALIDATION COMPLETE ===\n")
cat(sprintf("Total options: %d\n", nrow(summary_df)))
cat(sprintf("Valid options: %d\n", sum(summary_df$Total_Valid & summary_df$Loss_Valid)))
cat(sprintf("Issues found: %d\n", nrow(issues)))

if (nrow(issues) > 0) {
  cat("\nISSUES:\n")
  print(issues)
} else {
  cat("\n✓ All options validate successfully!\n")
}

