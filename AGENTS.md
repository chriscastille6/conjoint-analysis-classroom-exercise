# AGENTS.md

## Cursor Cloud specific instructions

### Project overview
Conjoint analysis classroom exercise bundle: R/Shiny apps for teaching discrete choice analysis in graduate courses. No database, no Docker, no external services required for core functionality.

### Services

| Service | File | Port | Run command |
|---------|------|------|-------------|
| Student Survey App | `app.R` | 3838 | `Rscript -e "shiny::runApp('app.R', port=3838, host='0.0.0.0')"` |
| Instructor Dashboard | `instructor_dashboard.R` | 3839 | `Rscript -e "shiny::runApp('instructor_dashboard.R', port=3839, host='0.0.0.0')"` |

### Running apps
- Both Shiny apps run independently and do not share state.
- `app.R` is the primary student-facing app: students complete 8 choice tasks, then see a results dashboard with conjoint analysis charts (Preference Analysis, Turnover Cost Analysis, Class Reactions tabs).
- `instructor_dashboard.R` is a `shinydashboard` with simulated data for 30 students. The "Load Simulated Data" button in the sidebar populates charts.

### Linting
- `lintr` is available: `Rscript -e 'lintr::lint("app.R")'`
- No `.lintr` config file exists; default lintr rules apply.
- Existing code has style warnings (typical for academic R code); these are not bugs.

### Analysis scripts
- `analysis.R` runs a full conjoint simulation and MNL estimation. It has a hardcoded macOS output path (`/Users/ccastille/...`) that will fail on non-macOS environments. The statistical computation itself works correctly.
- `analysis/install_packages.R` checks/installs packages for the preregistered analysis pipeline.
- `analysis/run_all_analyses.R` runs the full preregistered analysis (requires data files).

### Key gotchas
- R 4.3+ is required. The Ubuntu 24.04 `r-base` package provides 4.3.3.
- System libraries needed for R package compilation: `libcurl4-openssl-dev`, `libssl-dev`, `libxml2-dev`, `libfontconfig1-dev`, `libharfbuzz-dev`, `libfribidi-dev`, `libfreetype6-dev`, `libpng-dev`, `libtiff5-dev`, `libjpeg-dev`, `cmake`.
- `/usr/local/lib/R/site-library` may need `chmod 777` for package installation without sudo.
- No formal test suite exists. Verification is done by running Shiny apps and checking they serve HTTP 200.
