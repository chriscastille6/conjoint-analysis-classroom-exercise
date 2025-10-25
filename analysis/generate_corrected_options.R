# Generate Corrected Options
# Creates balanced options that total exactly $59K with $5K net loss

library(yaml)
library(tidyverse)

# Load baseline configuration
config <- read_yaml("analysis/baseline.yml")

# Fixed components (same across all options)
FIXED_TOTAL <- config$components$annual_raises + 
               config$components$health + 
               config$components$retirement + 
               config$components$pto
# = 2000 + 5000 + 3500 + 2500 = 13000

TARGET_TOTAL <- 59000
VARIABLE_BUDGET <- TARGET_TOTAL - FIXED_TOTAL  # = 46000

# Helper function to compute variable costs
compute_variable_cost <- function(training_k, manager, flexibility) {
  training_cost <- training_k * 1000
  
  manager_cost <- ifelse(manager == "good", 
                         config$manager_rules$good, 
                         config$manager_rules$average)
  
  flex_cost <- switch(flexibility,
                      "onsite" = config$flexibility_rules$onsite,
                      "hybrid" = config$flexibility_rules$hybrid,
                      "remote" = config$flexibility_rules$remote,
                      0)
  
  return(training_cost + manager_cost + flex_cost)
}

# Helper function to solve for salary given other parameters
solve_for_salary <- function(training_k, manager, flexibility) {
  variable_cost <- compute_variable_cost(training_k, manager, flexibility)
  salary_needed <- (VARIABLE_BUDGET - variable_cost) / 1000
  return(round(salary_needed, 1))
}

# Define desired option profiles (training, manager, flexibility)
# These maintain the original trade-off structure but ensure $59K total

option_profiles <- list(
  task1 = list(
    A = list(training = 1.0, manager = "average", flexibility = "onsite"),
    B = list(training = 4.5, manager = "good", flexibility = "hybrid")
  ),
  task2 = list(
    A = list(training = 2.5, manager = "average", flexibility = "onsite"),
    B = list(training = 2.5, manager = "average", flexibility = "remote")
  ),
  task3 = list(
    A = list(training = 4.5, manager = "good", flexibility = "onsite"),
    B = list(training = 4.0, manager = "average", flexibility = "remote")
  ),
  task4 = list(
    A = list(training = 3.5, manager = "good", flexibility = "hybrid"),
    B = list(training = 3.5, manager = "average", flexibility = "remote")
  ),
  task5 = list(
    A = list(training = 2.5, manager = "average", flexibility = "hybrid"),
    B = list(training = 3.5, manager = "good", flexibility = "onsite")
  ),
  task6 = list(
    A = list(training = 4.0, manager = "average", flexibility = "remote"),
    B = list(training = 2.5, manager = "good", flexibility = "hybrid")
  ),
  task7 = list(
    A = list(training = 3.0, manager = "good", flexibility = "remote"),
    B = list(training = 1.5, manager = "average", flexibility = "onsite")
  ),
  task8 = list(
    A = list(training = 5.0, manager = "good", flexibility = "hybrid"),
    B = list(training = 3.0, manager = "average", flexibility = "onsite")
  )
)

# Generate corrected options
corrected_options <- list()

for (task_name in names(option_profiles)) {
  task <- option_profiles[[task_name]]
  
  for (option_name in c("A", "B")) {
    profile <- task[[option_name]]
    
    # Solve for salary
    salary <- solve_for_salary(profile$training, profile$manager, profile$flexibility)
    
    # Create complete option
    corrected_options[[paste0(task_name, "_", option_name)]] <- list(
      task = task_name,
      option = option_name,
      salary = salary,
      training = profile$training,
      manager = profile$manager,
      flexibility = profile$flexibility
    )
  }
}

# Convert to data frame for easy viewing
corrected_df <- map_df(corrected_options, function(opt) {
  tibble(
    Task = opt$task,
    Option = opt$option,
    Salary_K = opt$salary,
    Training_K = opt$training,
    Manager = opt$manager,
    Flexibility = opt$flexibility
  )
})

# Verify totals
corrected_df <- corrected_df %>%
  rowwise() %>%
  mutate(
    Training_Cost = Training_K * 1000,
    Manager_Cost = ifelse(Manager == "good", 3000, 0),
    Flex_Cost = case_when(
      Flexibility == "onsite" ~ 0,
      Flexibility == "hybrid" ~ 1500,
      Flexibility == "remote" ~ 3750
    ),
    Salary_Cost = Salary_K * 1000,
    Total = FIXED_TOTAL + Salary_Cost + Training_Cost + Manager_Cost + Flex_Cost,
    Net_Loss = 64000 - Total,
    Valid = abs(Total - 59000) < 1
  ) %>%
  ungroup()

# Save corrected options
write_csv(corrected_df, "artifacts/reports/corrected_options.csv")

# Generate JavaScript array for student_survey.html
js_array <- "const choiceSets = [\n"

for (i in 1:8) {
  task_data <- corrected_df %>% filter(Task == paste0("task", i))
  opt_a <- task_data %>% filter(Option == "A")
  opt_b <- task_data %>% filter(Option == "B")
  
  js_array <- paste0(js_array, "    // Task ", i, "\n")
  js_array <- paste0(js_array, sprintf("    { A: {salary: %.1f, training: %.1f, manager: \"%s\", flexibility: \"%s\"},\n",
                                        opt_a$Salary_K, opt_a$Training_K, opt_a$Manager, opt_a$Flexibility))
  js_array <- paste0(js_array, sprintf("      B: {salary: %.1f, training: %.1f, manager: \"%s\", flexibility: \"%s\"} }",
                                        opt_b$Salary_K, opt_b$Training_K, opt_b$Manager, opt_b$Flexibility))
  
  if (i < 8) {
    js_array <- paste0(js_array, ",\n")
  } else {
    js_array <- paste0(js_array, "\n")
  }
}

js_array <- paste0(js_array, "];\n")

# Save JavaScript
writeLines(js_array, "artifacts/reports/corrected_choice_sets.js")

# Print summary
cat("\n=== CORRECTED OPTIONS GENERATED ===\n")
cat(sprintf("Total options: %d\n", nrow(corrected_df)))
cat(sprintf("Valid options (total=$59K): %d\n", sum(corrected_df$Valid)))
cat(sprintf("Invalid options: %d\n\n", sum(!corrected_df$Valid)))

print(corrected_df %>% select(Task, Option, Salary_K, Training_K, Manager, Flexibility, Total, Net_Loss, Valid))

cat("\n✓ Corrected options saved to artifacts/reports/corrected_options.csv\n")
cat("✓ JavaScript array saved to artifacts/reports/corrected_choice_sets.js\n")

