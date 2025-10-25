# Quick Start Guide

This guide will help you run the preregistered Bayesian analysis for sex differences in learning outcomes.

## Step 1: Install Required Packages

Open R and run:

```r
source("/Users/ccastille/Documents/GitHub/Website/cnjoint analysis/analysis/install_packages.R")
```

This will install all required packages: BayesFactor, psych, dplyr, tidyr, readr, tibble, and effectsize.

## Step 2: Prepare Your Data

Your survey data should be a CSV file with these columns:

**Required columns:**
- `age` (numeric)
- `gender` (character: "Male", "Female", etc.)
- `interesting` (1-5)
- `useful` (1-5)
- `recommend` (1-5)
- `economic_concepts` (1-5)
- `labor_economics_business` (1-5)
- `discussion_economic` (1-5)
- `discussion_labor_business` (1-5)
- `cross_teaching` (1-5)

**Optional columns:**
- `comments` (text)
- Any other variables

## Step 3: Run the Analyses

### Option A: Generate Example Data First (Testing)

If you want to test the pipeline with simulated data:

```r
source("/Users/ccastille/Documents/GitHub/Website/cnjoint analysis/analysis/generate_example_data.R")
```

This creates `data/example_survey_data.csv` with realistic patterns.

### Option B: Use Real Data

Edit `run_all_analyses.R` and update the DATA_PATH:

```r
DATA_PATH <- "/path/to/your/actual_survey_data.csv"
```

Then run:

```r
source("/Users/ccastille/Documents/GitHub/Website/cnjoint analysis/analysis/run_all_analyses.R")
```

## Step 4: Check Results

All results will be saved to `/Users/ccastille/Documents/GitHub/Website/cnjoint analysis/outputs/`:

**Reliability:**
- `reliability_summary_overall.csv` - Cronbach's alpha for each scale
- `reliability_summary_by_sex.csv` - Alpha by sex (Female, Male)
- `reliability_diagnostics_overall.csv` - Item-total correlations
- `reliability_diagnostics_by_sex.csv` - Item diagnostics by sex

**Descriptives:**
- `descriptives_overall.csv` - Means, SDs, Ns for all items
- `descriptives_by_sex.csv` - Descriptives by sex
- `correlations.csv` - Formatted correlation matrix with significance stars
- `correlation_matrix_r.csv` - Raw correlation coefficients
- `correlation_matrix_p.csv` - P-values
- `correlation_matrix_n.csv` - Sample sizes

**Bayesian Tests:**
- `bayes_sex_test_primary.csv` - Main result (learning by sex)
- `bayes_sex_test_sensitivity.csv` - Prior sensitivity analysis
- `bayes_sex_test_reactions.csv` - Secondary analysis (reactions by sex)
- `bayes_descriptives_by_sex.csv` - Group means and SDs

**Reproducibility:**
- `session_info.txt` - R version and package versions

## Step 5: Interpret Results

### Key Result: BF01 (Bayes Factor for Null Hypothesis)

Open `bayes_sex_test_primary.csv` and look at the `bf01` column:

- **BF01 ≥ 10:** Strong evidence for no difference (SUPPORTS our hypothesis)
- **BF01 ≥ 3:** Moderate evidence for no difference (SUPPORTS our hypothesis)
- **1/3 < BF01 < 3:** Inconclusive
- **BF01 ≤ 1/3:** Moderate evidence for a difference (CONTRADICTS our hypothesis)

### Reliability Check

Open `reliability_summary_overall.csv` and check the `alpha` column:

- **α ≥ 0.70:** Acceptable reliability
- **α < 0.70:** Questionable reliability (disclose with caution)

## Troubleshooting

### "Data file not found"
- Check that your CSV file path is correct in `run_all_analyses.R`
- Use forward slashes (/) not backslashes (\) in file paths

### "Required items missing from data"
- Check that your CSV has all required column names spelled exactly as above
- Column names are case-sensitive

### "Package 'X' not found"
- Run `install_packages.R` again
- Or manually: `install.packages("X")`

### "Insufficient sample size"
- Need at least 2 participants per group (Female and Male)
- Bayesian t-test works best with N ≥ 10 per group

## Running Individual Scripts

If you want to run scripts one at a time:

```r
# Load packages
library(BayesFactor)
library(psych)
library(dplyr)
library(tidyr)
library(readr)
library(tibble)
library(effectsize)

# Set seed
set.seed(20251017)

# Load data
data <- read_csv("/path/to/your_data.csv")

# Load scripts
source("/Users/ccastille/Documents/GitHub/Website/cnjoint analysis/analysis/utils/item_keys.R")
source("/Users/ccastille/Documents/GitHub/Website/cnjoint analysis/analysis/01_measurement_reliability.R")
source("/Users/ccastille/Documents/GitHub/Website/cnjoint analysis/analysis/02_descriptives_correlations.R")
source("/Users/ccastille/Documents/GitHub/Website/cnjoint analysis/analysis/03_bayesian_sex_test.R")

# Run step by step
reliability_results <- run_reliability_analysis(data)
export_reliability_results(reliability_results, "/path/to/outputs")

descriptives_results <- run_descriptives_analysis(data)
export_descriptives_results(descriptives_results, "/path/to/outputs")

bayesian_results <- run_bayesian_analysis(data)
export_bayesian_results(bayesian_results, "/path/to/outputs")
```

## Getting Help

For detailed documentation, see `README.md`.

For questions:
- **Dr. Christopher Castille:** christopher.castille@nicholls.edu, 985-449-7015
- **Dr. Martin Meder:** martin.meder@nicholls.edu, 985-448-4237


