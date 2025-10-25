# Setup script for Conjoint Analysis Classroom Exercise
# This script prepares the environment and runs the analysis

# Check and install required packages
required_packages <- c("shiny", "tidyverse", "DT", "plotly", "mlogit")
missing_packages <- required_packages[!required_packages %in% rownames(installed.packages())]

if(length(missing_packages) > 0) {
  cat("Installing missing packages:", paste(missing_packages, collapse = ", "), "\n")
  install.packages(missing_packages, repos = "https://cloud.r-project.org")
}

# Load packages
suppressPackageStartupMessages({
  library(shiny)
  library(tidyverse)
  library(DT)
  library(plotly)
  library(mlogit)
})

cat("All packages loaded successfully!\n")

# Run the original analysis to generate baseline results
cat("Running baseline conjoint analysis...\n")
source("analysis.R")

# Instructions for running the classroom exercise
cat("\n", strrep("=", 60), "\n")
cat("CLASSROOM EXERCISE SETUP COMPLETE\n")
cat(strrep("=", 60), "\n")
cat("\nTo run the classroom exercise:\n")
cat("1. Start the Shiny app: runApp('app.R')\n")
cat("2. Or run from command line: Rscript -e \"shiny::runApp('app.R')\"\n")
cat("3. Open browser to http://127.0.0.1:3838\n\n")

cat("CLASSROOM INSTRUCTIONS:\n")
cat("- Students complete 8 choice tasks as employees\n")
cat("- They evaluate job scenarios with different combinations of:\n")
cat("  * Salary levels ($80K, $100K, $120K)\n")
cat("  * Training budgets ($0K, $2K, $5K per employee)\n")
cat("  * Manager quality (average vs good)\n")
cat("  * Work flexibility (onsite, hybrid, remote)\n")
cat("- After completing choices, students answer assessment questions:\n")
cat("  * How interesting was the exercise?\n")
cat("  * How useful for understanding employee preferences?\n")
cat("  * Would you recommend this to your employer?\n")
cat("- Class sees real-time results showing:\n")
cat("  * Attribute importance rankings\n")
cat("  * Willingness-to-pay for non-monetary benefits\n")
cat("  * ROI analysis with turnover cost calculations\n")
cat("  * Student reaction assessments\n\n")

cat("EDUCATIONAL VALUE:\n")
cat("- Demonstrates practical application of discrete choice modeling\n")
cat("- Shows how employee preferences translate to business value\n")
cat("- Connects HR decisions to financial outcomes\n")
cat("- Illustrates the cost of employee turnover\n")
cat("- Provides hands-on experience with people analytics\n\n")

cat("The app is ready to use! Students can start taking the assessment immediately.\n")
