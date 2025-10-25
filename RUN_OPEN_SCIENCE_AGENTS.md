# Running Open Science Agents on This Project

This guide walks you through using Open Science Agents to fully open up this conjoint analysis classroom exercise project.

## Quick Start

From the **Open Science Agents** directory, run:

```bash
cd "/Users/ccastille/Documents/GitHub/Open Science Agents"

Rscript scripts/run_orchestrator.R \
  --config "/Users/ccastille/Documents/GitHub/Website/cnjoint analysis/open_science_config.yml"
```

This will run all enabled agents and generate comprehensive outputs.

## Step-by-Step Process

### Step 1: Initialize Environment (First Time Only)

```bash
cd "/Users/ccastille/Documents/GitHub/Open Science Agents"
./scripts/init_environment.sh
```

Make sure your `.Renviron` file has:
- `ANTHROPIC_API_KEY` or `OPENAI_API_KEY`
- `GITHUB_PAT` (for GitHub integration)
- `OSF_PAT` (for OSF uploads)

### Step 2: Run Individual Agents

#### A. Citation Agent (Check References)

```bash
Rscript scripts/run_orchestrator.R \
  --config "/Users/ccastille/Documents/GitHub/Website/cnjoint analysis/open_science_config.yml" \
  --agent citation
```

**What it does:**
- Scans markdown files and IRB documents
- Identifies citations (Slade 2002, Mas & Pallais, etc.)
- Checks for proper DOIs
- Creates checklist for improvements
- Optionally creates GitHub issue

**Check output:** `artifacts/reports/citation_audit_*.json`

#### B. Materials Agent (Inventory Resources)

```bash
Rscript scripts/run_orchestrator.R \
  --config "/Users/ccastille/Documents/GitHub/Website/cnjoint analysis/open_science_config.yml" \
  --agent materials
```

**What it does:**
- Inventories all files in Conjoint_Analysis_Classroom_Exercise_Bundle
- Generates version metadata
- Creates file hashes for integrity
- Prepares for OSF upload

**Check output:** `artifacts/reports/materials_*.json`

#### C. Data & Analysis Agent (Verify Reproducibility)

```bash
Rscript scripts/run_orchestrator.R \
  --config "/Users/ccastille/Documents/GitHub/Website/cnjoint analysis/open_science_config.yml" \
  --agent data_analysis
```

**What it does:**
- Validates data directory structure
- Captures R session info (packages, versions)
- Documents analysis.R dependencies
- Creates reproducibility report

**Check output:** `artifacts/reports/data_analysis_*.json`

#### D. QA Agent (Compliance Check)

```bash
Rscript scripts/run_orchestrator.R \
  --config "/Users/ccastille/Documents/GitHub/Website/cnjoint analysis/open_science_config.yml" \
  --agent qa
```

**What it does:**
- Checks TOP Guidelines compliance (targeting Level 3)
- Verifies AI acknowledgment
- Generates interactive HTML report
- Provides recommendations

**Check output:** `artifacts/reports/qa_compliance_report_*.html`

#### E. Contributor Agent (Track Authorship)

```bash
Rscript scripts/run_orchestrator.R \
  --config "/Users/ccastille/Documents/GitHub/Website/cnjoint analysis/open_science_config.yml" \
  --agent contributor
```

Before running, add contributors:

```r
source("/Users/ccastille/Documents/GitHub/Open Science Agents/R/agents/contributor_agent.R")
source("/Users/ccastille/Documents/GitHub/Open Science Agents/R/utils.R")

config <- load_project_config("/Users/ccastille/Documents/GitHub/Website/cnjoint analysis/open_science_config.yml")

# Add yourself
add_contributor(
  "Christopher Castille",
  "christopher.castille@nicholls.edu",
  c("Conceptualization", "Software", "Writing - original draft", 
    "Project administration", "Methodology"),
  config
)

# Add co-instructor
add_contributor(
  "Martin Meder",
  "martin.meder@nicholls.edu",
  c("Conceptualization", "Methodology", "Validation", "Resources"),
  config
)
```

**Check output:** `artifacts/reports/contributor_report_*.html`

### Step 3: Run All Agents at Once

```bash
Rscript scripts/run_orchestrator.R \
  --config "/Users/ccastille/Documents/GitHub/Website/cnjoint analysis/open_science_config.yml"
```

This runs all enabled agents in sequence and generates a complete audit trail.

### Step 4: Review Outputs

```bash
cd "/Users/ccastille/Documents/GitHub/Website/cnjoint analysis/artifacts/reports"
ls -lh
```

Open HTML reports in browser:
```bash
open qa_compliance_report_*.html
open contributor_report_*.html
```

Review JSON files for detailed data:
```bash
cat citation_audit_*.json | jq '.'
cat materials_*.json | jq '.'
```

### Step 5: Create OSF Project

#### Option A: Automated (Recommended)

Once you have your `OSF_PAT` set up, the Data & Analysis Agent can upload materials automatically:

1. Create OSF project manually at https://osf.io/
2. Copy the project ID (e.g., "abc12")
3. Edit `open_science_config.yml` and add the project ID
4. Re-run the orchestrator

#### Option B: Manual Upload

1. Go to https://osf.io/ and create new project
2. Title: "Total Rewards Optimization: A Conjoint Analysis Classroom Exercise"
3. Upload files:
   - Survey instrument (student_survey.html)
   - Analysis code (analysis.R, all dashboard files)
   - Teaching materials (Teaching_Notes, README_classroom.md)
   - IRB materials (application, approval when received)
   - Documentation (OSF_README.md)
4. Create components:
   - Survey Instrument
   - Analysis Code  
   - Teaching Materials
   - IRB Documentation
   - Sample Data
5. Set license to CC-BY-4.0
6. Make public when ready
7. Generate DOI

### Step 6: GitHub Integration

The orchestrator can create GitHub issues and update project boards:

```bash
# Make sure GITHUB_PAT is set in .Renviron
# Then the Citation Agent will automatically create issues
```

To manually link GitHub:
1. Create dedicated repo or use existing
2. Add all project files
3. Link from OSF project settings
4. Add OSF badge to GitHub README

### Step 7: Finalize Documentation

Update these files with actual URLs:

1. **OSF_README.md**: Add actual OSF project URL and DOI
2. **CITATION.cff**: Add DOI once generated
3. **open_science_config.yml**: Add OSF project ID

### Step 8: Validate Everything

Run final QA check:

```r
library(here)
source(here::here("R", "orchestrator.R"))

state <- init_orchestrator("/Users/ccastille/Documents/GitHub/Website/cnjoint analysis/open_science_config.yml")
state <- run_all_agents(state)

# Check status
status <- get_status(state)
print(status)

# All agents should show "completed"
sapply(status$agent_statuses, function(x) x$status)
```

## Checklist Before Going Public

- [ ] All code runs without errors
- [ ] No student PII in any files
- [ ] IRB approval received and documented
- [ ] All references properly cited
- [ ] License file added (CC-BY-4.0)
- [ ] README files complete
- [ ] OSF project created and populated
- [ ] GitHub repository updated
- [ ] DOI generated
- [ ] Colleague review completed
- [ ] All agent reports reviewed
- [ ] Teaching materials tested

## Monitoring After Publication

Check OSF analytics:
- View counts
- Download counts
- Forks/uses by others

Set up Google Scholar alerts for citations.

Track GitHub stars and forks.

Collect feedback via email or issues.

## Updating the Project

When making updates:

1. Update version number in README
2. Document changes in version history
3. Re-run orchestrator to validate
4. Upload new version to OSF
5. Update DOI metadata if needed
6. Announce updates to users

## Getting Help

**Issues with Open Science Agents:**
- Check logs in `artifacts/logs/`
- Review `docs/` in Open Science Agents directory
- Open issue on GitHub

**Questions about this project:**
- Email: christopher.castille@nicholls.edu
- Open issue on project GitHub

## Advanced: Using the API

Start the API server:

```bash
cd "/Users/ccastille/Documents/GitHub/Open Science Agents"
Rscript scripts/run_api.R
```

Then call endpoints:

```bash
# Run agents via API
curl -X POST "http://localhost:8000/agent/run?agent_name=citation" \
  -H "Content-Type: application/json" \
  -d '{"config_path": "/Users/ccastille/Documents/GitHub/Website/cnjoint analysis/open_science_config.yml"}'

# Check status
curl "http://localhost:8000/orchestrator/status?project_id=conjoint_total_rewards_2025"

# Download artifact
curl "http://localhost:8000/artifacts/download?filename=qa_compliance_report_*.html" \
  -o compliance_report.html
```

## Cost Estimation

LLM API costs for this project (estimated):
- Citation Agent: ~$0.10-0.20 per run
- Materials Agent: ~$0.05 per run  
- QA Agent: ~$0.15-0.25 per run
- Total per full run: ~$0.50-1.00

Budget set in config: $5.00 max per run (safely exceeded)

---

**Ready to make your project fully open!** 🎉

Start with Step 1 if this is your first time, or jump to Step 2 if already set up.


