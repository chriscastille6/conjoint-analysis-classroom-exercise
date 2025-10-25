# 🚀 START HERE: Making Your Conjoint Analysis Project Fully Open

**Welcome!** This guide will help you use the Open Science Agents system to fully open up your conjoint analysis classroom exercise project.

---

## What You're About To Do

Transform this educational project into a fully open, citable, reproducible resource by:
- ✅ Linking to OSF (Open Science Framework)
- ✅ Linking to GitHub with proper documentation
- ✅ Ensuring all materials are properly cited
- ✅ Validating reproducibility
- ✅ Generating compliance reports
- ✅ Creating proper attribution

**Time Required:** ~30 minutes for initial setup, then 2-3 hours for OSF/GitHub work

---

## Prerequisites (5 minutes)

### 1. API Keys Required

Make sure you have these in `/Users/ccastille/Documents/GitHub/Open Science Agents/.Renviron`:

```bash
ANTHROPIC_API_KEY=sk-ant-your-key-here
GITHUB_PAT=ghp_your-github-token
OSF_PAT=your-osf-token
```

**Don't have these?**
- Anthropic: https://console.anthropic.com/ → API Keys
- GitHub: https://github.com/settings/tokens → Generate (needs `repo` scope)
- OSF: https://osf.io/settings/tokens/ → Create token

### 2. Initialize Open Science Agents (First Time Only)

```bash
cd "/Users/ccastille/Documents/GitHub/Open Science Agents"
./scripts/init_environment.sh
```

This installs all R and Python dependencies.

---

## Quick Start: Run Everything Now (5 minutes)

**Option 1: Run All Agents (Recommended)**

```bash
cd "/Users/ccastille/Documents/GitHub/Open Science Agents"

Rscript scripts/run_orchestrator.R \
  --config "/Users/ccastille/Documents/GitHub/Website/cnjoint analysis/open_science_config.yml"
```

This will:
1. Audit citations → Find missing DOIs
2. Inventory materials → Hash all files
3. Validate data structure → Check reproducibility
4. Generate compliance report → TOP Guidelines check
5. Create attribution docs → CRediT roles

**Where to find results:**
```bash
cd "/Users/ccastille/Documents/GitHub/Website/cnjoint analysis/artifacts/reports"
ls -lh

# Open the HTML reports
open qa_compliance_report_*.html
open contributor_report_*.html
```

---

## Step-by-Step: What Each Agent Does

### 1. Citation Agent 📚

**Checks:** All references in your markdown files and IRB docs

**Run:**
```bash
Rscript scripts/run_orchestrator.R \
  --config "/Users/ccastille/Documents/GitHub/Website/cnjoint analysis/open_science_config.yml" \
  --agent citation
```

**Output:** `citation_audit_*.json` - Lists all citations, finds missing DOIs

### 2. Materials Agent 📦

**Checks:** All files in your exercise bundle

**Run:**
```bash
Rscript scripts/run_orchestrator.R \
  --config "/Users/ccastille/Documents/GitHub/Website/cnjoint analysis/open_science_config.yml" \
  --agent materials
```

**Output:** `materials_*.json` - Complete inventory with file hashes

### 3. Data & Analysis Agent 🔬

**Checks:** Data structure, R environment, reproducibility

**Run:**
```bash
Rscript scripts/run_orchestrator.R \
  --config "/Users/ccastille/Documents/GitHub/Website/cnjoint analysis/open_science_config.yml" \
  --agent data_analysis
```

**Output:** `data_analysis_*.json` + `session_info_*.json`

### 4. QA Agent ✅

**Checks:** TOP Guidelines compliance (targeting Level 3: maximum openness)

**Run:**
```bash
Rscript scripts/run_orchestrator.R \
  --config "/Users/ccastille/Documents/GitHub/Website/cnjoint analysis/open_science_config.yml" \
  --agent qa
```

**Output:** `qa_compliance_report_*.html` - Interactive compliance dashboard

### 5. Contributor Agent 👥

**Checks:** Authorship and CRediT roles

**First, add contributors:**
```r
source("/Users/ccastille/Documents/GitHub/Open Science Agents/R/agents/contributor_agent.R")
source("/Users/ccastille/Documents/GitHub/Open Science Agents/R/utils.R")

config <- load_project_config("/Users/ccastille/Documents/GitHub/Website/cnjoint analysis/open_science_config.yml")

add_contributor(
  "Christopher Castille",
  "christopher.castille@nicholls.edu",
  c("Conceptualization", "Software", "Writing - original draft", 
    "Project administration", "Methodology"),
  config
)

add_contributor(
  "Martin Meder",
  "martin.meder@nicholls.edu",
  c("Conceptualization", "Methodology", "Validation", "Resources"),
  config
)
```

**Then run:**
```bash
Rscript scripts/run_orchestrator.R \
  --config "/Users/ccastille/Documents/GitHub/Website/cnjoint analysis/open_science_config.yml" \
  --agent contributor
```

**Output:** `contributor_report_*.html` - Authorship recommendations

---

## After Running Agents: Next Steps

### 1. Review All Reports (10 minutes)

```bash
cd "/Users/ccastille/Documents/GitHub/Website/cnjoint analysis/artifacts/reports"

# Open HTML reports
open *.html

# Check JSON files
cat citation_audit_*.json | jq '.'
cat materials_*.json | jq '.'
```

**Look for:**
- Missing citations or DOIs
- Compliance issues
- Files that shouldn't be shared
- Attribution problems

### 2. Create OSF Project (30 minutes)

**Go to:** https://osf.io/ → Create New Project

**Settings:**
- Title: "Total Rewards Optimization: A Conjoint Analysis Classroom Exercise"
- License: CC-BY-4.0
- Make Public: Yes (after review)

**Upload:**
- Survey: `student_survey.html`
- Analysis: `analysis.R`, all dashboard files
- Teaching: `Teaching_Notes_*.md`, `README_classroom.md`
- IRB: `IRB_Application_*.md` (+ approval when received)
- Documentation: `OSF_README.md`

**Create Components:**
- Survey Instrument
- Analysis Code
- Teaching Materials
- IRB Documentation

**Generate DOI** when ready to make public

### 3. Update URLs (5 minutes)

After creating OSF project, update these files:

**OSF_README.md:**
- Replace `https://osf.io/XXXXX/` with actual URL
- Replace DOI placeholder

**CITATION.cff:**
- Add actual OSF URL
- Add actual DOI

**open_science_config.yml:**
- Add OSF project ID (the 5-character code like "abc12")

### 4. GitHub Setup (20 minutes)

**Option A: Separate Repository**
- Create new repo: `conjoint-analysis-exercise`
- Upload all project files
- Link from OSF

**Option B: Subfolder in Website Repo**
- Current location works fine
- Add OSF badge to main README
- Link bidirectionally

### 5. Final Review (30 minutes)

Use the checklist:
```bash
open "/Users/ccastille/Documents/GitHub/Website/cnjoint analysis/OPEN_SCIENCE_CHECKLIST.md"
```

**Critical checks:**
- [ ] No student PII anywhere
- [ ] All code runs on fresh system
- [ ] IRB approval received (or marked pending)
- [ ] License file present
- [ ] All URLs updated
- [ ] Colleague review completed

---

## Automated Features

### GitHub Integration

The Citation Agent can automatically create GitHub issues with recommendations:

```yaml
# In open_science_config.yml
agents:
  citation:
    auto_create_issues: true  # Will create issue with checklist
```

### OSF Upload

Once you have OSF project ID in config, the Data & Analysis Agent can auto-upload:

```yaml
registries:
  osf_project: "abc12"  # Your OSF project ID

agents:
  data_analysis:
    auto_upload_osf: true  # Automatically upload artifacts
```

---

## Monitoring and Maintenance

### After Going Public

**Check OSF Analytics:**
- Views, downloads, forks
- Set up email notifications

**GitHub Monitoring:**
- Watch for issues
- Track stars/forks

**Feedback Collection:**
- Respond to emails
- Update based on user suggestions
- Annual review and updates

### Versioning

When you make updates:
1. Update version in `CITATION.cff`
2. Document in changelog
3. Re-run orchestrator to validate
4. Upload new version to OSF
5. Update DOI metadata

---

## Troubleshooting

### "API key not found"
Check `.Renviron` file exists and is in correct location

### "Config validation failed"
Run: `Rscript -e 'source("R/utils.R"); validate_config(load_project_config("path/to/config.yml"))'`

### "Agent failed"
Check logs: `cat artifacts/logs/orchestrator_*.log`

### "Can't upload to OSF"
- Verify OSF_PAT is set
- Check project ID is correct
- Ensure project exists and you have write access

---

## Getting Help

**Documentation:**
- This folder: See all `*.md` files
- Open Science Agents docs: `/Users/ccastille/Documents/GitHub/Open Science Agents/docs/`

**Support:**
- Email: christopher.castille@nicholls.edu
- GitHub Issues: Open an issue on the project

---

## Quick Reference Commands

**Run everything:**
```bash
cd "/Users/ccastille/Documents/GitHub/Open Science Agents"
Rscript scripts/run_orchestrator.R \
  --config "/Users/ccastille/Documents/GitHub/Website/cnjoint analysis/open_science_config.yml"
```

**Run single agent:**
```bash
Rscript scripts/run_orchestrator.R \
  --config "/Users/ccastille/Documents/GitHub/Website/cnjoint analysis/open_science_config.yml" \
  --agent citation
```

**View results:**
```bash
cd "/Users/ccastille/Documents/GitHub/Website/cnjoint analysis/artifacts/reports"
open *.html
```

**Start API server:**
```bash
cd "/Users/ccastille/Documents/GitHub/Open Science Agents"
Rscript scripts/run_api.R
# API docs at: http://localhost:8000/__docs__/
```

---

## Success! What You'll Have

When complete, you'll have:

✅ Fully open educational resource  
✅ Persistent DOI for citation  
✅ All materials on OSF  
✅ Code on GitHub  
✅ Comprehensive documentation  
✅ Proper attribution (CRediT)  
✅ Validated reproducibility  
✅ TOP Level 3 compliance  
✅ Ready for others to adopt  

**This makes your work:**
- Discoverable
- Citable
- Reusable
- Impactful
- Credit-worthy

---

## Ready? Let's Go! 🎯

**Your first command:**

```bash
cd "/Users/ccastille/Documents/GitHub/Open Science Agents"
Rscript scripts/run_orchestrator.R \
  --config "/Users/ccastille/Documents/GitHub/Website/cnjoint analysis/open_science_config.yml"
```

Then check `PROJECT_STATUS.md` for detailed next steps.

**You've got this!** The orchestration system handles the tedious parts, you focus on the science (or in this case, the teaching). 🚀


