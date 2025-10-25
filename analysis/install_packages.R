# /Users/ccastille/Documents/GitHub/Website/cnjoint analysis/analysis/install_packages.R
# Install all required R packages for the analysis pipeline
# Run this script once before running the analyses
# RELEVANT FILES: run_all_analyses.R, README.md

# ============================================================================
# REQUIRED PACKAGES
# ============================================================================

required_packages <- c(
  "BayesFactor",   # Bayesian hypothesis testing
  "psych",         # Reliability analysis (Cronbach's alpha)
  "dplyr",         # Data manipulation
  "tidyr",         # Data reshaping
  "readr",         # CSV file I/O
  "tibble",        # Tibble data structures
  "effectsize"     # Effect size calculations
)

# ============================================================================
# INSTALL MISSING PACKAGES
# ============================================================================

message("Checking for required packages...")

installed <- installed.packages()[, "Package"]
missing <- required_packages[!required_packages %in% installed]

if (length(missing) > 0) {
  message(sprintf("\nInstalling %d missing packages:", length(missing)))
  message(paste("  -", missing, collapse = "\n"))
  
  install.packages(missing, dependencies = TRUE, 
                   repos = "https://cloud.r-project.org")
  
  message("\nPackage installation complete!")
} else {
  message("\nAll required packages are already installed.")
}

# ============================================================================
# VERIFY INSTALLATION
# ============================================================================

message("\nVerifying package installation:")

all_installed <- TRUE
for (pkg in required_packages) {
  if (pkg %in% installed.packages()[, "Package"]) {
    message(sprintf("  ✓ %s", pkg))
  } else {
    message(sprintf("  ✗ %s (FAILED)", pkg))
    all_installed <- FALSE
  }
}

if (all_installed) {
  message("\n✓ All packages successfully installed!")
  message("You can now run the analysis scripts.")
} else {
  message("\n✗ Some packages failed to install.")
  message("Please install them manually using install.packages()")
}

# ============================================================================
# PACKAGE VERSIONS
# ============================================================================

message("\nPackage versions:")
for (pkg in required_packages) {
  if (pkg %in% installed.packages()[, "Package"]) {
    version <- as.character(packageVersion(pkg))
    message(sprintf("  %s: %s", pkg, version))
  }
}

message("\nR version:")
message(sprintf("  %s", R.version.string))


