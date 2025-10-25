# IRB Application Materials - Format Guide

**Last Updated:** October 13, 2025  
**Bundle:** Gmail_Safe_Bundle_Oct2025  
**Status:** ✅ Ready for Submission

---

## Available Formats

All IRB application materials are provided in multiple formats for your convenience:

### 1. Primary Application (Rmd Source)

**File:** `Conjoint_Analysis_Classroom_Exercise_IRB_Application.Rmd`

- **Format:** R Markdown source file
- **Purpose:** Original source with full formatting
- **Use:** Edit if changes needed, render to other formats
- **Size:** ~20 KB

**Rendered Versions:**

**PDF:** `Conjoint_Analysis_Classroom_Exercise_IRB_Application.pdf`
- ✅ **Recommended for print submission**
- Professional formatting with margins
- 52 KB, 10+ pages
- Created with xelatex (Unicode support)
- Use for: Official submission, printing, archiving

**Word:** `Conjoint_Analysis_Classroom_Exercise_IRB_Application.docx`
- ✅ **Recommended for electronic submission**
- Fully editable in Microsoft Word
- 18 KB, 10+ pages
- Easy to make minor edits
- Use for: IRB online portals, editable submissions

---

### 2. Text Version (Markdown)

**File:** `IRB_Application_Updated_Text_Version.md`

- **Format:** Plain markdown text
- **Purpose:** Human-readable, version-controlled source
- **Use:** Easy reading, GitHub viewing, text editing
- **Size:** ~15 KB

**Rendered Versions:**

**PDF:** `IRB_Application_Text_Version.pdf`
- Same content as Rmd version
- 54 KB, 10+ pages
- Created from markdown source
- Use for: Alternative PDF version

**Word:** `IRB_Application_Text_Version.docx`
- Same content as Rmd version
- 19 KB, 10+ pages
- Created from markdown source
- Use for: Alternative Word version

---

### 3. Assessment Items Addendum

**File:** `IRB_Application_Addendum_Assessment_Items.md`

- **Format:** Markdown
- **Content:** Enhanced assessment items adapted from Moryl (2013)
- **Purpose:** Documents the 9 assessment items
- **Pages:** 2-3 pages
- **Use:** Submit as appendix to main application

---

### 4. Screenshots Appendix

**File:** `IRB_Screenshots_Appendix.html`

- **Format:** HTML with embedded styles
- **Content:** Placeholders and descriptions for 9 key screenshots
- **Purpose:** Visual documentation of student and instructor interfaces
- **Instructions:** See `SCREENSHOT_INSTRUCTIONS.md` for generation
- **Use:** Submit as Appendix E

---

## Recommended Submission Package

### Option A: Digital Submission (Most Common)

**Primary Document:**
- `Conjoint_Analysis_Classroom_Exercise_IRB_Application.docx` ✅

**Appendices:**
- `IRB_Application_Addendum_Assessment_Items.md` (or PDF)
- `IRB_Screenshots_Appendix.html` (or PDF with actual screenshots)

**Why:** Word format is easy for reviewers to comment on and track changes.

---

### Option B: Print Submission

**Primary Document:**
- `Conjoint_Analysis_Classroom_Exercise_IRB_Application.pdf` ✅

**Appendices:**
- `IRB_Application_Addendum_Assessment_Items.md` (print as PDF)
- Screenshots printed separately

**Why:** PDF preserves formatting perfectly for printing.

---

### Option C: Both Formats

**Submit both:**
- PDF for archival/printing
- Word for editing/comments

**Why:** Covers all bases, allows flexibility for reviewers.

---

## Document Contents Summary

All versions contain the same information:

### Section 1: Basic Information
- PI: Dr. Martin Meder (985-448-4237)
- Co-I: Dr. Christopher Castille (985-449-7015)
- College: Al Danos College of Business Administration
- Department: Business Administration and Computer Information Systems
- Title: "Theory of Optimal Fringe Benefits Using Conjoint Analysis"

### Section 4: Description of Project
- Population: Undergraduate students in Dr. Meder's Labor Economics course
- Procedures: 8 choice tasks, retention questions, group work, assessment
- Scenario: $64K baseline → $59K budget (4 attributes)
- Data collection: Static HTML/CSS/JavaScript application
- Duration: 30 minutes
- Educational objectives clearly stated

### Section 5: Recruitment
- In-class announcements only
- Recruitment script: "theory of optimal fringe benefits using conjoint analysis..."
- Voluntary participation
- Inclusion/exclusion criteria

### Section 6: Benefits and Costs
- Educational benefits
- No payment
- 30 minutes time commitment

### Section 7: Basis for Exemption
- ☑ A. Educational settings, normal practices
- ☑ D. Anonymous data collection
- ☑ 3. Benign behavioral interventions
- Requested: (i) Educational tests, (ii) Survey procedures

### Sections 8-11: CITI Training, Risk Statement, Faculty Sponsor, Recommendation

### Appendices
- A. Informed consent form
- B. Data collection instruments (choice task examples, assessment questions)
- C. Technical implementation details
- D. Enhanced assessment items addendum (Moryl 2013)
- E. Application screenshots (to be added)

---

## Key Updates in October 2025 Version

✅ **Budget Scenario:** $64K baseline → $59K (was $150K)  
✅ **Components:** 9 components including "Managerial Training"  
✅ **Assessment Items:** All 9 items including Moryl adaptations  
✅ **Data Collection:** Updated to HTML/CSS/JavaScript (was Shiny)  
✅ **Participants:** Consistently "undergraduate students"  
✅ **Educational Goals:** "Application of theory of optimal fringe benefits"  
✅ **Recruitment Script:** Updated phrasing  
✅ **Research Questions:** Added 2 items (interdisciplinary, collaborative learning)

---

## File Sizes & Details

| File | Format | Size | Pages | Best For |
|------|--------|------|-------|----------|
| IRB_Application.pdf (Rmd) | PDF | 52 KB | 10+ | Print submission |
| IRB_Application.docx (Rmd) | Word | 18 KB | 10+ | **Electronic submission** ✅ |
| IRB_Application_Text.pdf | PDF | 54 KB | 10+ | Alternative PDF |
| IRB_Application_Text.docx | Word | 19 KB | 10+ | Alternative Word |
| Assessment_Addendum.md | Markdown | 8 KB | 2-3 | Appendix |
| Screenshots_Appendix.html | HTML | 12 KB | 5-6 | Appendix (needs images) |

---

## Verification Checklist

Before submitting, verify:

- [ ] Document opens correctly in target format
- [ ] All sections are complete (1-11 + Appendices)
- [ ] PI/Co-I information correct
- [ ] Phone numbers correct
- [ ] College/Department updated
- [ ] Budget references show $64K → $59K
- [ ] Participants: "undergraduate students"
- [ ] Assessment items: All 9 listed
- [ ] Checkboxes visible (may show as boxes in some PDF viewers)
- [ ] Formatting preserved (margins, spacing, bold text)
- [ ] No broken links or missing sections

---

## How Documents Were Created

**Rmd → PDF:**
```R
rmarkdown::render('...Rmd', 
  output_format = rmarkdown::pdf_document(latex_engine = 'xelatex'))
```

**Rmd → Word:**
```R
rmarkdown::render('...Rmd', output_format = 'word_document')
```

**Markdown → PDF:**
```bash
pandoc IRB_Application_Updated_Text_Version.md \
  -o IRB_Application_Text_Version.pdf --pdf-engine=xelatex
```

**Markdown → Word:**
```bash
pandoc IRB_Application_Updated_Text_Version.md \
  -o IRB_Application_Text_Version.docx
```

---

## Editing Documents

### To Edit Word Version:
1. Open in Microsoft Word
2. Make changes
3. Save as new version
4. Consider converting back to markdown for version control

### To Edit PDF Version:
- Not recommended (use Word or Rmd source instead)
- Adobe Acrobat allows some editing
- Better to edit source and re-render

### To Edit Source:
1. Edit `.Rmd` or `.md` file in text editor
2. Re-render to PDF/Word
3. Verify output looks correct

---

## Support & Contact

**Technical Issues:**
Dr. Christopher Castille  
Email: christopher.castille@nicholls.edu  
Phone: 985-449-7015

**IRB Questions:**
Nicholls State University IRB Office  
Email: irb@nicholls.edu  
Phone: (985) 448-4171

---

## Quick Reference

**Best for most IRB submissions:**
```
Conjoint_Analysis_Classroom_Exercise_IRB_Application.docx
```

**Best for printing:**
```
Conjoint_Analysis_Classroom_Exercise_IRB_Application.pdf
```

**For appendices:**
```
IRB_Application_Addendum_Assessment_Items.md
IRB_Screenshots_Appendix.html (+ generate screenshots)
```

---

**Status:** ✅ All formats ready for submission  
**Date:** October 13, 2025  
**Version:** October 2025 Final

