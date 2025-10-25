# /Users/ccastille/Documents/GitHub/Website/cnjoint analysis/analysis/utils/item_keys.R
# Defines item-to-scale mapping and reverse coding per IRB item key
# This file contains the metadata for all survey items and their scale membership
# RELEVANT FILES: IRB_Application_Addendum_Assessment_Items.md, student_survey.html, 01_measurement_reliability.R, 02_descriptives_correlations.R

# ============================================================================
# ITEM-TO-SCALE MAPPING (per IRB application)
# ============================================================================

# Original Assessment Items (Questions 1-3)
# These are REACTION items measuring student attitudes toward the exercise
reaction_items <- c(
  "interesting",     # Q1: How interesting did you find this exercise? (1-5)
  "useful",          # Q2: How useful was this exercise? (1-5)
  "recommend"        # Q3: Would you recommend this type of analysis? (1-5)
)

# Enhanced Assessment Items (Questions 4-8) - Adapted from Moryl (2013)
# These are LEARNING OUTCOME items
learning_items <- c(
  "economic_concepts",           # Q4: This exercise helped me understand economic concepts
  "labor_economics_business",    # Q5: ...how labor economics is relevant to business applications
  "discussion_economic",         # Q6: The discussion helped me understand economic concepts
  "discussion_labor_business",   # Q7: The discussion helped...business applications
  "cross_teaching"               # Q8: Cross-teaching helped me understand integration
)

# Composite scales
# Primary outcome: Self-reported learning (composite of learning items)
learning_composite_items <- c(
  "economic_concepts",
  "labor_economics_business",
  "discussion_economic", 
  "discussion_labor_business",
  "cross_teaching"
)

# Secondary outcome: Reactions (composite of reaction items)
reaction_composite_items <- c(
  "interesting",
  "useful",
  "recommend"
)

# All assessment items
all_assessment_items <- c(reaction_items, learning_items)

# ============================================================================
# REVERSE CODING
# ============================================================================
# Per IRB: All items are positively worded (1 = negative, 5 = positive)
# NO reverse coding is needed for any items
reverse_coded_items <- character(0)  # Empty vector - no items need reverse coding

# ============================================================================
# ITEM DETAILS (for reference and validation)
# ============================================================================

item_details <- data.frame(
  item_name = c(
    "interesting",
    "useful",
    "recommend",
    "economic_concepts",
    "labor_economics_business",
    "discussion_economic",
    "discussion_labor_business",
    "cross_teaching"
  ),
  item_text = c(
    "How interesting did you find this exercise?",
    "How useful was this exercise for understanding measuring employee preferences?",
    "Would you recommend this type of analysis to your current/future employer?",
    "This exercise helped me understand economic concepts.",
    "This exercise helped me understand how labor economics is relevant to business applications.",
    "The discussion on this exercise helped me understand economic concepts.",
    "The discussion on this exercise helped me understand how labor economics is relevant to business applications.",
    "Cross-teaching (the participation of a Management professor in this activity) helped me understand how labor economics is integrated into my business education."
  ),
  scale_min = c(1, 1, 1, 1, 1, 1, 1, 1),
  scale_max = c(5, 5, 5, 5, 5, 5, 5, 5),
  scale_min_label = c(
    "Very boring", "Very useless", "Definitely no",
    "Strongly disagree", "Strongly disagree", "Strongly disagree",
    "Strongly disagree", "Strongly disagree"
  ),
  scale_max_label = c(
    "Very interesting", "Very useful", "Definitely yes",
    "Strongly agree", "Strongly agree", "Strongly agree",
    "Strongly agree", "Strongly agree"
  ),
  scale_type = c(
    "Reaction", "Reaction", "Reaction",
    "Learning", "Learning", "Learning", "Learning", "Learning"
  ),
  composite_membership = c(
    "Reactions", "Reactions", "Reactions",
    "Learning", "Learning", "Learning", "Learning", "Learning"
  ),
  reverse_coded = c(
    FALSE, FALSE, FALSE, FALSE, FALSE, FALSE, FALSE, FALSE
  ),
  stringsAsFactors = FALSE
)

# ============================================================================
# DEMOGRAPHIC VARIABLES
# ============================================================================

demographic_vars <- c(
  "age",     # Age (numeric)
  "gender"   # Gender identity (categorical: Male, Female, Non-binary, Prefer to self-describe, Prefer not to answer)
)

# Sex grouping variable for primary analysis (per Johnson & Meder 2020 hypothesis)
# We will code this as Male vs Female for the Bayesian t-test
# Other gender identities will be included in descriptives but excluded from primary test
sex_groups <- c("Male", "Female")

# ============================================================================
# HELPER FUNCTIONS
# ============================================================================

#' Apply reverse coding to items that need it
#' @param data Data frame with item responses
#' @param items Vector of item names to reverse code
#' @param max_val Maximum scale value (default 5)
#' @return Data frame with reverse-coded items
apply_reverse_coding <- function(data, items = reverse_coded_items, max_val = 5) {
  if (length(items) == 0) {
    message("No items require reverse coding.")
    return(data)
  }
  
  for (item in items) {
    if (item %in% names(data)) {
      data[[item]] <- (max_val + 1) - data[[item]]
      message(sprintf("Reverse coded: %s", item))
    } else {
      warning(sprintf("Item '%s' not found in data for reverse coding", item))
    }
  }
  
  return(data)
}

#' Compute scale composite with missing data rules
#' @param data Data frame with item responses
#' @param items Vector of item names in the scale
#' @param scale_name Name for the computed scale
#' @param missing_threshold Maximum proportion of missing items allowed (default 0.20)
#' @return Vector of composite scores (mean of items)
compute_scale_composite <- function(data, items, scale_name, missing_threshold = 0.20) {
  # Extract the items
  scale_data <- data[, items, drop = FALSE]
  
  # Count missing per row
  n_items <- length(items)
  n_missing <- rowSums(is.na(scale_data))
  prop_missing <- n_missing / n_items
  
  # Compute row means (na.rm = TRUE imputes via participant mean on observed items)
  composites <- rowMeans(scale_data, na.rm = TRUE)
  
  # Set to NA if >20% missing
  composites[prop_missing > missing_threshold] <- NA
  
  # Report
  n_excluded <- sum(prop_missing > missing_threshold)
  if (n_excluded > 0) {
    message(sprintf("%s: %d participants excluded due to >%.0f%% missing items", 
                    scale_name, n_excluded, missing_threshold * 100))
  }
  
  return(composites)
}

#' Validate that all expected items are present in data
#' @param data Data frame to validate
#' @param required_items Vector of item names that must be present
#' @return Logical indicating whether validation passed
validate_items <- function(data, required_items = all_assessment_items) {
  missing_items <- setdiff(required_items, names(data))
  
  if (length(missing_items) > 0) {
    warning(sprintf("Missing items in data: %s", paste(missing_items, collapse = ", ")))
    return(FALSE)
  }
  
  message(sprintf("All %d required items present in data.", length(required_items)))
  return(TRUE)
}

# ============================================================================
# PREREGISTERED HYPOTHESIS (per Johnson & Meder, 2020)
# ============================================================================

hypothesis_text <- "
Based on Johnson & Meder (2020), we expect that educational interventions
benefit female learning outcomes more than male learning outcomes. However,
in this specific context, we expect NO REAL DIFFERENCE in self-reported 
learning outcomes between men and women (i.e., the intervention is equally
effective for both sexes).

Primary test: Bayesian independent-samples t-test (BF01) on the learning
composite score, comparing Female vs Male students.

Expected result: BF01 >= 3 (moderate evidence for null hypothesis of no difference).
"

message("Item keys loaded successfully.")
message(sprintf("- Reaction items: %d", length(reaction_items)))
message(sprintf("- Learning items: %d", length(learning_items)))
message(sprintf("- Learning composite items: %d", length(learning_composite_items)))
message(sprintf("- Reaction composite items: %d", length(reaction_composite_items)))
message(sprintf("- Items requiring reverse coding: %d", length(reverse_coded_items)))


