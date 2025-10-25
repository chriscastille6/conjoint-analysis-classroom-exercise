# Preregistered Analysis Plan: Conjoint Learning Outcomes by Sex

**Study:** Total Rewards Optimization: A Conjoint Analysis Classroom Exercise  
**Principal Investigator:** Dr. Christopher Castille  
**Co-Investigator:** Dr. Martin Meder  
**Analysis Date:** October 2025

## Overview

This directory contains the preregistered analysis scripts for evaluating sex differences in learning outcomes from the conjoint analysis classroom exercise. The analysis is based on a Bayesian hypothesis testing framework and follows best practices for measurement validation and transparency.

## Theoretical Background

Based on Johnson & Meder (2020), we hypothesize that educational interventions may benefit female learning outcomes more than male learning outcomes. However, for this specific conjoint analysis exercise, we expect **NO REAL DIFFERENCE** in self-reported learning outcomes between men and women—the intervention should be equally effective for both sexes.

### Primary Hypothesis

**H0:** μ_Female - μ_Male = 0 (no difference in learning outcomes)  
**H1:** μ_Female - μ_Male ≠ 0 (a difference exists)

We will test this hypothesis using a Bayesian independent-samples t-test, with the primary conclusion framed via evidence for the null hypothesis (BF01).

## Data and Measures

### Assessment Items

The survey includes 9 assessment items (8 Likert-scale items + 1 open-ended comment):

**Reaction Items (Questions 1-3):**
1. How interesting did you find this exercise? (1 = Very boring, 5 = Very interesting)
2. How useful was this exercise for understanding measuring employee preferences? (1 = Very useless, 5 = Very useful)
3. Would you recommend this type of analysis to your current/future employer? (1 = Definitely no, 5 = Definitely yes)

**Learning Outcome Items (Questions 4-8, adapted from Moryl, 2013):**
4. This exercise helped me understand economic concepts. (1 = Strongly disagree, 5 = Strongly agree)
5. This exercise helped me understand how labor economics is relevant to business applications. (1 = Strongly disagree, 5 = Strongly agree)
6. The discussion on this exercise helped me understand economic concepts. (1 = Strongly disagree, 5 = Strongly agree)
7. The discussion on this exercise helped me understand how labor economics is relevant to business applications. (1 = Strongly disagree, 5 = Strongly agree)
8. Cross-teaching (the participation of a Management professor in this activity) helped me understand how labor economics is integrated into my business education. (1 = Strongly disagree, 5 = Strongly agree)

**Open-Ended:**
9. Any additional comments about this exercise? (free text)

### Scale Composites

**Learning Composite (Primary Outcome):** Mean of items 4-8  
**Reaction Composite (Secondary Outcome):** Mean of items 1-3

### Demographic Variables

- **Age:** Numeric (18+)
- **Gender:** Male, Female, Non-binary, Prefer to self-describe, Prefer not to answer

For the primary Bayesian t-test, we compare **Female vs Male** only. Other gender identities are included in descriptive statistics but excluded from the primary hypothesis test.

## Analysis Pipeline

The analysis consists of four main scripts:

### 1. Item Keys (`utils/item_keys.R`)

Defines the item-to-scale mapping, reverse coding rules (none needed), and helper functions for computing scale composites.

**Key Functions:**
- `apply_reverse_coding()`: Apply reverse coding (none needed for this study)
- `compute_scale_composite()`: Compute scale means with missing data rules
- `validate_items()`: Check that all required items are present in data

### 2. Measurement Reliability (`01_measurement_reliability.R`)

Computes Cronbach's alpha with 95% confidence intervals for all multi-item scales.

**Analyses:**
- Overall reliability for Learning and Reaction composites
- Reliability by sex (Female-only, Male-only)
- Item-total correlations
- Alpha-if-item-deleted diagnostics

**Decision Rule:** Alpha ≥ .70 deemed acceptable for group-level inference.

**Outputs:**
- `reliability_summary_overall.csv`
- `reliability_summary_by_sex.csv`
- `reliability_diagnostics_overall.csv`
- `reliability_diagnostics_by_sex.csv`

### 3. Descriptive Statistics (`02_descriptives_correlations.R`)

Computes descriptive statistics and correlation matrices for all items and composites.

**Analyses:**
- Means, SDs, Ns for all items and composites (overall and by sex)
- Pearson correlation matrix among all variables
- Pairwise sample sizes and p-values for all correlations

**Outputs:**
- `descriptives_overall.csv`
- `descriptives_by_sex.csv`
- `correlations.csv` (formatted with significance stars)
- `correlation_matrix_r.csv` (raw correlations)
- `correlation_matrix_p.csv` (p-values)
- `correlation_matrix_n.csv` (sample sizes)

### 4. Bayesian Hypothesis Test (`03_bayesian_sex_test.R`)

Performs Bayesian independent-samples t-test on the learning composite, comparing Female vs Male students.

**Primary Analysis:**
- BayesFactor t-test with medium prior scale (rscale = "medium")
- Compute BF01 (evidence for null hypothesis)
- Report Cohen's d with 95% CI

**Sensitivity Analysis:**
- Repeat t-test with rscale = "wide" and "ultrawide"
- Assess robustness of conclusions across prior specifications

**Secondary Analysis:**
- Bayesian t-test on Reaction composite by sex
- Expect no differences (both sexes should like the exercise equally)

**Decision Thresholds:**
- BF01 ≥ 10: Strong evidence for H0 (no difference)
- BF01 ≥ 3: Moderate evidence for H0
- 1/3 < BF01 < 3: Inconclusive
- BF01 ≤ 1/3: Moderate evidence for H1 (difference exists)
- BF01 ≤ 1/10: Strong evidence for H1

**Outputs:**
- `bayes_sex_test_primary.csv`
- `bayes_sex_test_sensitivity.csv`
- `bayes_sex_test_reactions.csv`
- `bayes_descriptives_by_sex.csv`

## Scoring and Preprocessing

### Reverse Coding
All items are positively worded (higher = more positive). **No reverse coding is needed.**

### Missing Data (Scale-Level)
- If ≤20% of items missing within a scale for a participant, impute the participant's mean on observed items for that scale.
- If >20% missing, mark the scale score as missing.

### Exclusions
- For the primary Bayesian t-test, exclude participants missing sex or the learning composite.
- No outlier exclusions planned (Likert means are bounded).

### Pre-Registration Note
No sequential testing. Analysis runs once after data collection is complete.

## Running the Analyses

### Option 1: Run All Analyses at Once

```r
# Update DATA_PATH in run_all_analyses.R to point to your survey data
source("/Users/ccastille/Documents/GitHub/Website/cnjoint analysis/analysis/run_all_analyses.R")
```

This will:
1. Load all required packages
2. Load the data
3. Run all three analysis scripts in sequence
4. Export all results to the `outputs/` directory
5. Save session info for reproducibility

### Option 2: Run Scripts Individually

```r
# Load required packages
library(BayesFactor)
library(psych)
library(dplyr)
library(tidyr)
library(readr)
library(tibble)
library(effectsize)

# Set seed
set.seed(20251017)

# Load your data
data <- read_csv("/path/to/survey_data.csv")

# Source the scripts
source("/Users/ccastille/Documents/GitHub/Website/cnjoint analysis/analysis/utils/item_keys.R")
source("/Users/ccastille/Documents/GitHub/Website/cnjoint analysis/analysis/01_measurement_reliability.R")
source("/Users/ccastille/Documents/GitHub/Website/cnjoint analysis/analysis/02_descriptives_correlations.R")
source("/Users/ccastille/Documents/GitHub/Website/cnjoint analysis/analysis/03_bayesian_sex_test.R")

# Run analyses
reliability_results <- run_reliability_analysis(data)
export_reliability_results(reliability_results, "/path/to/outputs")

descriptives_results <- run_descriptives_analysis(data)
export_descriptives_results(descriptives_results, "/path/to/outputs")

bayesian_results <- run_bayesian_analysis(data)
export_bayesian_results(bayesian_results, "/path/to/outputs")
```

## Required R Packages

Install all required packages before running the analyses:

```r
install.packages(c("BayesFactor", "psych", "dplyr", "tidyr", "readr", "tibble", "effectsize"))
```

## Expected Data Format

The survey data should be a CSV file with the following columns:

**Required Columns:**
- `age`: Numeric (18+)
- `gender`: Character ("Male", "Female", "Non-binary", "Prefer to self-describe", "Prefer not to answer")
- `interesting`: Numeric (1-5)
- `useful`: Numeric (1-5)
- `recommend`: Numeric (1-5)
- `economic_concepts`: Numeric (1-5)
- `labor_economics_business`: Numeric (1-5)
- `discussion_economic`: Numeric (1-5)
- `discussion_labor_business`: Numeric (1-5)
- `cross_teaching`: Numeric (1-5)

**Optional Columns:**
- `comments`: Character (open-ended feedback)
- Any other demographic or experimental variables

## Reproducibility

All analyses use a fixed random seed (`set.seed(20251017)`) for reproducibility. Session information (R version, package versions) is automatically saved to `session_info.txt` when running `run_all_analyses.R`.

## Interpretation Guidelines

### Reliability (Cronbach's Alpha)
- **α ≥ 0.90:** Excellent
- **0.80 ≤ α < 0.90:** Good
- **0.70 ≤ α < 0.80:** Acceptable
- **0.60 ≤ α < 0.70:** Questionable
- **α < 0.60:** Poor

### Bayes Factor (BF01)
- **BF01 ≥ 10:** Strong evidence for H0 (supports our hypothesis)
- **BF01 ≥ 3:** Moderate evidence for H0 (supports our hypothesis)
- **1/3 < BF01 < 3:** Inconclusive
- **BF01 ≤ 1/3:** Moderate evidence for H1 (contradicts our hypothesis)
- **BF01 ≤ 1/10:** Strong evidence for H1 (contradicts our hypothesis)

### Effect Size (Cohen's d)
- **|d| < 0.2:** Negligible
- **0.2 ≤ |d| < 0.5:** Small
- **0.5 ≤ |d| < 0.8:** Medium
- **|d| ≥ 0.8:** Large

## References

Johnson, A. A., & Meder, Z. D. (2020). [Citation details to be added from IRB materials - not fabricated per user preference]

Moryl, R. (2013). T-shirts, moonshine, and autopsies: Using podcasts to engage undergraduate microeconomics students. *International Review of Economics Education*, 13(1), 67–74. https://doi.org/10.1016/j.iree.2013.02.001

## Contact

For questions about these analyses, contact:

**Dr. Christopher Castille**  
Email: christopher.castille@nicholls.edu  
Phone: 985-449-7015

**Dr. Martin Meder**  
Email: martin.meder@nicholls.edu  
Phone: 985-448-4237

---

**Analysis Plan Version:** 1.0  
**Last Updated:** October 17, 2025


