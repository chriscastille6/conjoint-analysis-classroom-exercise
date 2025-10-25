#!/bin/bash

# Conjoint Analysis Classroom Exercise Launcher
# This script sets up and runs the classroom exercise

echo "=========================================="
echo "Conjoint Analysis Classroom Exercise"
echo "=========================================="
echo ""

# Check if R is installed
if ! command -v Rscript &> /dev/null; then
    echo "Error: R is not installed. Please install R first."
    echo "Visit: https://cran.r-project.org/"
    exit 1
fi

echo "✓ R is installed"

# Navigate to the correct directory
cd "$(dirname "$0")"

# Run setup
echo "Setting up classroom exercise..."
Rscript setup_classroom_exercise.R

echo ""
echo "=========================================="
echo "Starting Classroom Exercise App"
echo "=========================================="
echo ""
echo "The app will open in your browser at:"
echo "  http://127.0.0.1:3838"
echo ""
echo "Press Ctrl+C to stop the app when finished."
echo ""

# Start the Shiny app
Rscript -e "shiny::runApp('app.R', port=3838, host='127.0.0.1')"
