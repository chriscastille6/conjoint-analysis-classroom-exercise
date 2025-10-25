# Research-Grade Bayesian Adaptive Conjoint Analysis

A comprehensive, research-grade implementation of Bayesian adaptive conjoint analysis for measuring employee preferences in total rewards packages. This system provides proper experimental design, hierarchical Bayesian estimation, and comprehensive analysis capabilities suitable for academic research and professional applications.

## Overview

This project implements a complete conjoint analysis pipeline with:

- **Bayesian Efficient Design**: Proper experimental design using orthogonal fractional factorial methods
- **Hierarchical Bayesian Estimation**: Individual-level utilities with population-level inference using RStan
- **Comprehensive Analysis**: Part-worth utilities, attribute importance, willingness-to-pay, market simulation, and segmentation
- **Validation**: Holdout task validation and attention checks
- **Configurable**: Easy adaptation to different attributes and study parameters

## Key Features

### Experimental Design
- Orthogonal fractional factorial design generation
- Balanced attribute level presentation
- Dominance checking and validation
- Individual respondent designs
- Holdout tasks for validation
- Attention check tasks

### Bayesian Estimation
- Hierarchical Bayesian multinomial logit model
- Individual-level part-worth utilities
- Population-level mean and variance estimation
- MCMC diagnostics and convergence checking
- Posterior uncertainty quantification

### Analysis Capabilities
- Attribute importance calculation
- Willingness-to-pay estimation
- Market simulation and share-of-preference
- Latent class segmentation
- Holdout validation and hit rates
- Comprehensive reporting

### Survey Interface
- Standalone HTML/JavaScript survey
- Responsive design for mobile/desktop
- Progress tracking and validation
- JSON data export
- Offline capability

## Project Structure

```
research_conjoint/
├── README.md                          # This file
├── config/
│   ├── study_config.yaml             # Study parameters and settings
│   └── attributes.yaml               # Attribute definitions and levels
├── design/
│   ├── 01_generate_design.R          # Design generation
│   ├── 02_create_survey.R            # Survey creation
│   └── design_utils.R                # Design utilities
├── survey/
│   ├── conjoint_survey.html          # Main survey interface
│   └── data/                         # Response storage
├── analysis/
│   ├── 01_data_preparation.R         # Data cleaning and preparation
│   ├── 02_hierarchical_bayes.R       # Hierarchical Bayesian estimation
│   ├── 03_part_worths.R              # Part-worth utility analysis
│   ├── 04_market_simulation.R        # Market simulation
│   ├── 05_segmentation.R             # Latent class analysis
│   ├── 06_validation.R               # Holdout validation
│   └── analysis_utils.R               # Analysis utilities
├── outputs/
│   ├── figures/                      # Visualizations
│   ├── tables/                       # CSV results
│   └── reports/                      # HTML/PDF reports
└── simulation/
    ├── simulate_responses.R          # Test data generation
    └── power_analysis.R              # Sample size validation
```

## Quick Start

### 1. Setup

```bash
# Clone or download the project
cd research_conjoint

# Install R packages (will be installed automatically)
Rscript -e "install.packages(c('tidyverse', 'rstan', 'yaml', 'jsonlite', 'mlogit', 'bayesplot', 'loo'))"
```

### 2. Generate Design

```bash
# Generate experimental design
Rscript design/01_generate_design.R
```

### 3. Create Survey

```bash
# Create HTML survey
Rscript design/02_create_survey.R
```

### 4. Run Survey

Open `survey/conjoint_survey.html` in a web browser to complete the survey.

### 5. Analyze Data

```bash
# Prepare data
Rscript analysis/01_data_preparation.R

# Run hierarchical Bayes
Rscript analysis/02_hierarchical_bayes.R

# Extract part-worths
Rscript analysis/03_part_worths.R

# Market simulation
Rscript analysis/04_market_simulation.R

# Segmentation
Rscript analysis/05_segmentation.R

# Validation
Rscript analysis/06_validation.R
```

## Configuration

### Study Configuration (`config/study_config.yaml`)

```yaml
study:
  name: "Employee Preferences Conjoint Analysis"
  target_n: 40                    # Target sample size
  n_tasks_per_respondent: 12      # Choice tasks per respondent
  n_alternatives_per_task: 2      # Alternatives per task

bayesian:
  n_chains: 4                     # MCMC chains
  n_iter: 2000                   # Total iterations
  n_warmup: 1000                 # Warmup iterations
  rhat_threshold: 1.05           # Convergence threshold
```

### Attribute Configuration (`config/attributes.yaml`)

```yaml
attributes:
  salary:
    name: "Base Salary"
    type: "continuous"
    levels: [80, 100, 120]
    units: "thousands of dollars"
    
  training:
    name: "Training Budget"
    type: "continuous"
    levels: [0, 2, 5]
    units: "thousands of dollars"
    
  manager:
    name: "Manager Quality"
    type: "categorical"
    levels: ["average", "good"]
    
  flexibility:
    name: "Work Flexibility"
    type: "categorical"
    levels: ["onsite", "hybrid", "remote"]
```

## Theoretical Background

### Hierarchical Bayesian Conjoint Analysis

The model implements a hierarchical Bayesian multinomial logit:

**Level 1 (Individual):**
```
β_i ~ MVN(μ, Σ)
```

**Level 2 (Population):**
```
μ ~ MVN(0, 10*I)
Σ ~ InvWishart(K+1, I)
```

**Likelihood:**
```
Choice ~ Multinomial(softmax(X*β_i))
```

### Key Advantages

1. **Individual-Level Inference**: Estimates utilities for each respondent
2. **Population-Level Inference**: Provides population means and heterogeneity
3. **Uncertainty Quantification**: Full posterior distributions for all parameters
4. **Robust Estimation**: Handles individual heterogeneity and missing data
5. **Model Comparison**: Supports model selection and validation

## Comparison with Teaching Exercise

| Feature | Teaching Exercise | Research-Grade |
|---------|------------------|---------------|
| **Design** | Random sampling | Orthogonal fractional factorial |
| **Estimation** | Pooled MNL | Hierarchical Bayesian |
| **Sample** | All see same tasks | Individual designs |
| **Validation** | None | Holdout tasks |
| **Output** | Aggregate only | Individual utilities |
| **Uncertainty** | Point estimates | Full posteriors |
| **Segmentation** | No | Latent class |
| **Power Analysis** | Basic | Comprehensive |

## Outputs

### Tables (`outputs/tables/`)
- `individual_results.csv`: Individual-level parameter estimates
- `population_results.csv`: Population-level parameter estimates
- `attribute_importance.csv`: Attribute importance scores
- `wtp.csv`: Willingness-to-pay estimates
- `market_simulation.csv`: Market share predictions
- `segmentation.csv`: Segment membership and profiles
- `validation.csv`: Holdout validation results

### Figures (`outputs/figures/`)
- `trace_plot.png`: MCMC trace plots
- `posterior_plot.png`: Posterior distributions
- `rhat_plot.png`: Convergence diagnostics
- `ess_plot.png`: Effective sample size
- `attribute_importance.png`: Attribute importance bar chart
- `wtp_forest.png`: Willingness-to-pay forest plot
- `market_simulation.png`: Market simulation results
- `segmentation_heatmap.png`: Segment profile heatmap

### Reports (`outputs/reports/`)
- `analysis_report.html`: Comprehensive analysis report
- `model_summary.txt`: Stan model summary
- `convergence_status.json`: Convergence diagnostics

## Sample Size Guidelines

Based on power analysis for 30-50 participant pilot studies:

- **Minimum**: 30 respondents for basic inference
- **Recommended**: 40 respondents for reliable estimates
- **Optimal**: 50+ respondents for segmentation analysis
- **Tasks per respondent**: 12-15 choice tasks
- **Holdout tasks**: 2-3 for validation

## Validation and Quality Assurance

### Attention Checks
- Embedded attention check tasks
- Response time monitoring
- Choice consistency validation

### Holdout Validation
- Fixed choice sets not used in estimation
- Hit rate calculation
- Individual-level prediction accuracy

### Convergence Diagnostics
- Rhat < 1.05 for all parameters
- Effective sample size > 100
- Trace plot inspection
- Posterior predictive checks

## Extending to New Studies

### 1. Modify Attributes
Edit `config/attributes.yaml` with new attributes and levels.

### 2. Update Study Parameters
Modify `config/study_config.yaml` for sample size and design parameters.

### 3. Regenerate Design
Run `design/01_generate_design.R` to create new experimental design.

### 4. Create Survey
Run `design/02_create_survey.R` to generate updated survey.

### 5. Run Analysis
Execute the full analysis pipeline with new data.

## Dependencies

### R Packages
- `tidyverse`: Data manipulation and visualization
- `rstan`: Bayesian estimation
- `mlogit`: Benchmark MNL models
- `yaml`: Configuration files
- `jsonlite`: Survey data import/export
- `bayesplot`: MCMC diagnostics
- `loo`: Model comparison

### System Requirements
- R 4.0+ recommended
- 4GB+ RAM for Bayesian estimation
- Modern web browser for survey interface

## Troubleshooting

### Common Issues

1. **Stan compilation errors**: Ensure RStan is properly installed
2. **Convergence issues**: Increase iterations or adjust priors
3. **Memory errors**: Reduce sample size or use fewer chains
4. **Survey not loading**: Check browser compatibility and file paths

### Getting Help

1. Check convergence diagnostics in `outputs/convergence_status.json`
2. Review model summary in `outputs/model_summary.txt`
3. Examine trace plots in `outputs/figures/`
4. Validate data using `analysis/01_data_preparation.R`

## References

### Academic Literature
- Train, K. (2009). *Discrete Choice Methods with Simulation*. Cambridge University Press.
- Rossi, P. E., Allenby, G. M., & McCulloch, R. (2005). *Bayesian Statistics and Marketing*. John Wiley & Sons.
- Sawtooth Software (2020). Sample Size Rules of Thumb for CBC. Sawtooth Software Blog.

### Software Documentation
- [RStan Documentation](https://mc-stan.org/rstan/)
- [mlogit Package](https://cran.r-project.org/web/packages/mlogit/)
- [tidyverse](https://www.tidyverse.org/)

## License

This project is provided for educational and research purposes. Please cite appropriately if used in academic work.

## Contributing

Contributions are welcome! Please ensure:
1. Code follows tidyverse style guidelines
2. All functions are documented
3. Tests pass for existing functionality
4. New features include appropriate documentation

## Changelog

### Version 1.0 (Current)
- Initial release
- Hierarchical Bayesian estimation
- Comprehensive analysis pipeline
- Validation and quality assurance
- Power analysis capabilities

---

*For questions or support, please refer to the troubleshooting section or consult the academic literature on conjoint analysis and hierarchical Bayesian methods.*
