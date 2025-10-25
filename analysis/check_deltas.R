# Delta Cross-Check Script
# Cross-validates option deltas against canonical baseline configuration

library(yaml)
library(tidyverse)
library(knitr)

# Load baseline configuration
config <- read_yaml("analysis/baseline.yml")
baseline_components <- config$components

# Define expected deltas for key examples mentioned in requirements
# These should match what's shown in the student app

expected_cases <- tribble(
  ~Task, ~Option, ~Component, ~Expected_Delta, ~Rationale,
  "task2", "A", "managerial_training", -2000, "Managerial training cut not communicated narratively",
  "task2", "B", "flexibility", 2250, "Remote (5 days @ $750) vs baseline hybrid (2 days @ $750) = $3750 - $1500",
  "task3", "B", "training", 1500, "Standard development should be +$1.5K not +$0.7K",
  "task1", "B", "flexibility", 0, "Hybrid baseline vs Hybrid option = no change"
)

# Load validation results
if (!file.exists("artifacts/reports/option_breakdown_details.csv")) {
  stop("Run validate_options.R first to generate breakdown details")
}

breakdown_df <- read_csv("artifacts/reports/option_breakdown_details.csv", 
                         show_col_types = FALSE)

# Check expected cases
check_results <- expected_cases %>%
  left_join(
    breakdown_df %>% 
      select(Task, Option, Component, Delta),
    by = c("Task" = "Task", "Option" = "Option", "Component" = "Component")
  ) %>%
  mutate(
    Actual_Delta = Delta,
    Delta_Match = abs(Delta - Expected_Delta) < 1,
    Discrepancy = Delta - Expected_Delta
  )

# Identify mismatches
mismatches <- check_results %>%
  filter(!Delta_Match)

# Additional checks for flexibility valuation
flex_checks <- breakdown_df %>%
  filter(Component == "flexibility") %>%
  left_join(
    breakdown_df %>% 
      filter(Component == "flexibility") %>%
      distinct(Task, Option) %>%
      mutate(flex_type = case_when(
        str_detect(Task, "1") & Option == "A" ~ "onsite",
        str_detect(Task, "1") & Option == "B" ~ "hybrid",
        str_detect(Task, "2") & Option == "A" ~ "onsite",
        str_detect(Task, "2") & Option == "B" ~ "remote",
        TRUE ~ "unknown"
      )),
    by = c("Task", "Option")
  ) %>%
  mutate(
    Expected_Value = case_when(
      flex_type == "onsite" ~ config$flexibility_rules$onsite,
      flex_type == "hybrid" ~ config$flexibility_rules$hybrid,
      flex_type == "remote" ~ config$flexibility_rules$remote,
      TRUE ~ NA_real_
    ),
    Value_Match = abs(Option_Value - Expected_Value) < 1
  )

flex_issues <- flex_checks %>%
  filter(!Value_Match | is.na(Expected_Value))

# Check training/development consistency
training_checks <- breakdown_df %>%
  filter(Component %in% c("tuition", "certifications")) %>%
  group_by(Task, Option) %>%
  summarize(
    Total_Development = sum(Option_Value),
    Total_Delta = sum(Delta),
    .groups = "drop"
  ) %>%
  mutate(
    Descriptor = case_when(
      Total_Development == 0 ~ "None",
      Total_Development >= 500 & Total_Development <= 1500 ~ "Basic",
      Total_Development >= 1600 & Total_Development <= 3000 ~ "Standard",
      Total_Development > 3000 ~ "Enhanced",
      TRUE ~ "Uncategorized"
    )
  )

# Save outputs
write_csv(check_results, "artifacts/reports/delta_check_results.csv")
write_csv(mismatches, "artifacts/reports/delta_mismatches.csv")
write_csv(flex_checks, "artifacts/reports/flexibility_validation.csv")
write_csv(flex_issues, "artifacts/reports/flexibility_issues.csv")
write_csv(training_checks, "artifacts/reports/training_descriptors.csv")

# Generate report
cat("# Delta Cross-Check Report\n\n", file = "artifacts/reports/delta_check_report.md")

cat("## Expected Cases Validation\n\n", 
    file = "artifacts/reports/delta_check_report.md", append = TRUE)
cat(sprintf("- Total cases checked: %d\n", nrow(check_results)), 
    file = "artifacts/reports/delta_check_report.md", append = TRUE)
cat(sprintf("- Matching cases: %d\n", sum(check_results$Delta_Match)), 
    file = "artifacts/reports/delta_check_report.md", append = TRUE)
cat(sprintf("- Mismatches: %d\n\n", nrow(mismatches)), 
    file = "artifacts/reports/delta_check_report.md", append = TRUE)

if (nrow(mismatches) > 0) {
  cat("### Mismatches Found\n\n", 
      file = "artifacts/reports/delta_check_report.md", append = TRUE)
  cat(kable(mismatches, format = "markdown"), 
      file = "artifacts/reports/delta_check_report.md", append = TRUE)
  cat("\n\n", file = "artifacts/reports/delta_check_report.md", append = TRUE)
}

cat("## Flexibility Valuation Check\n\n", 
    file = "artifacts/reports/delta_check_report.md", append = TRUE)
cat(sprintf("- Total flexibility options: %d\n", nrow(flex_checks)), 
    file = "artifacts/reports/delta_check_report.md", append = TRUE)
cat(sprintf("- Correct valuations: %d\n", sum(flex_checks$Value_Match, na.rm = TRUE)), 
    file = "artifacts/reports/delta_check_report.md", append = TRUE)
cat(sprintf("- Issues found: %d\n\n", nrow(flex_issues)), 
    file = "artifacts/reports/delta_check_report.md", append = TRUE)

if (nrow(flex_issues) > 0) {
  cat("### Flexibility Issues\n\n", 
      file = "artifacts/reports/delta_check_report.md", append = TRUE)
  cat(kable(flex_issues %>% select(Task, Option, Option_Value, Expected_Value, Delta), 
            format = "markdown"), 
      file = "artifacts/reports/delta_check_report.md", append = TRUE)
  cat("\n\n", file = "artifacts/reports/delta_check_report.md", append = TRUE)
}

cat("## Training/Development Descriptors\n\n", 
    file = "artifacts/reports/delta_check_report.md", append = TRUE)
cat(kable(training_checks, format = "markdown"), 
    file = "artifacts/reports/delta_check_report.md", append = TRUE)

# Render to HTML
rmarkdown::render("artifacts/reports/delta_check_report.md", 
                  output_format = "html_document",
                  output_file = "delta_check_report.html")

# Print summary
cat("\n=== DELTA CHECK COMPLETE ===\n")
cat(sprintf("Expected cases checked: %d\n", nrow(check_results)))
cat(sprintf("Mismatches: %d\n", nrow(mismatches)))
cat(sprintf("Flexibility issues: %d\n", nrow(flex_issues)))

if (nrow(mismatches) > 0 | nrow(flex_issues) > 0) {
  cat("\n⚠ ISSUES FOUND - Review reports for details\n")
} else {
  cat("\n✓ All delta checks passed!\n")
}

