# Conjoint Analysis Classroom Exercise

## Overview
This classroom exercise transforms the conjoint analysis into an interactive learning experience where students act as employees evaluating workplace programs. The exercise demonstrates how employee preferences translate to business value through turnover cost analysis.

## Learning Objectives
- Understand discrete choice modeling and conjoint analysis
- See how employee preferences impact business outcomes
- Learn to quantify the cost of employee turnover
- Experience people analytics in practice
- Evaluate the business case for different HR programs

## Setup Instructions

### Quick Start
```bash
# Navigate to the conjoint analysis folder
cd "cnjoint analysis"

# Run the setup script
Rscript setup_classroom_exercise.R

# Start the classroom exercise app
Rscript -e "shiny::runApp('app.R')"
```

### Manual Setup
1. Install required R packages:
   ```r
   install.packages(c("shiny", "tidyverse", "DT", "plotly", "mlogit"))
   ```

2. Run the baseline analysis:
   ```bash
   Rscript analysis.R
   ```

3. Start the Shiny app:
   ```bash
   Rscript -e "shiny::runApp('app.R')"
   ```

4. Open browser to: http://127.0.0.1:3838

## How It Works

### For Students
1. **Choice Tasks**: Students complete 8 choice tasks where they select between pairs of job scenarios
2. **Assessment**: After completing choices, students rate:
   - How interesting they found the exercise
   - How useful it was for understanding employee preferences  
   - Whether they would recommend this to their employer
3. **Results**: Students see real-time class results showing preferences and business impact

### For Instructors
- Real-time dashboard showing class-wide results
- Turnover cost analysis with ROI calculations
- Student reaction assessments
- Discussion prompts based on results

## Job Scenarios
Students evaluate combinations of:
- **Salary**: $80K, $100K, $120K
- **Training Budget**: $0K, $2K, $5K per employee
- **Manager Quality**: Average vs Good
- **Work Flexibility**: Onsite, Hybrid, Remote

## Business Analysis
The exercise calculates:
- **Attribute Importance**: Which factors matter most to employees
- **Willingness-to-Pay**: Dollar value of non-monetary benefits
- **Turnover Cost Analysis**: 
  - Baseline: 15% annual turnover rate
  - Cost per separation: $200K
  - Investment costs for different programs
  - Net benefit calculations

## Sample Results
Typical findings include:
- Manager quality is often the most important factor
- Training programs show strong ROI
- Flexibility has significant value but varies by individual
- Turnover cost savings often exceed program investments

## Discussion Points

### During the Exercise
- Why do you think [attribute] is most/least important?
- How does your ranking compare to others?
- What surprised you about the business impact?

### After Results
- Which program would you recommend to management and why?
- How might results differ for different employee groups?
- What are the limitations of this approach?
- How could this analysis inform real HR decisions?

## Extensions
- **Segmentation**: Analyze preferences by student demographics
- **Sensitivity Analysis**: Test different turnover cost assumptions
- **Industry Comparison**: Compare results across different industries
- **Policy Design**: Use results to design optimal compensation packages

## Technical Notes
- Uses multinomial logit model for preference estimation
- Choice sets are randomly generated but reproducible
- Analysis updates in real-time as students complete assessments
- Results are calibrated to match typical HR program costs

## Files
- `app.R`: Main Shiny application
- `analysis.R`: Original conjoint analysis (baseline results)
- `setup_classroom_exercise.R`: Setup and instructions
- `README_classroom.md`: This file

## Troubleshooting
- **App won't start**: Check that all packages are installed
- **No results showing**: Ensure students have completed all choice tasks
- **Slow performance**: Consider reducing number of choice tasks for large classes

## References
- Slade et al. (2002). How Microsoft optimized its investment in people analytics
- Mas & Pallais (2017). Valuing Alternative Work Arrangements
- Maestas et al. (2018). The Value of Working Conditions
