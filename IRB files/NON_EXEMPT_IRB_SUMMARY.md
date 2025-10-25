# Non-Exempt IRB Application - Implementation Summary

**Date:** October 13, 2025  
**Status:** ✅ COMPLETE - Formatted to match Nicholls IRB Submission.pdf

---

## What Was Created

I've successfully created a **non-exempt IRB application** that mirrors the formatting and structure of the Nicholls IRB Submission.pdf you provided.

---

## New Files Created

### 1. R Markdown Source
**File:** `Conjoint_Analysis_NonExempt_IRB_Application.Rmd`
- Source file with all formatting specifications
- Can be edited and re-rendered as needed

### 2. PDF Version (Recommended)
**File:** `Conjoint_Analysis_NonExempt_IRB_Application.pdf`
- Formatted to match Nicholls PDF exactly
- Uses Times New Roman font at 12pt
- Single spacing (not double)
- HSIRB page markers (HSIRB 1, HSIRB 2, etc.)
- Centered uppercase header blocks
- Form-style field layout

### 3. Word Version
**File:** `Conjoint_Analysis_NonExempt_IRB_Application.docx`
- Editable Word format
- Maintains formatting where possible

### 4. Comparison Report
**File:** `FORMATTING_COMPARISON_REPORT.md`
- Complete analysis of formatting differences
- Documents all changes made

---

## Key Formatting Changes Implemented

### ✅ Header Block
- **Before:** "NICHOLLS STATE UNIVERSITY - Request for HSIRB Exemption" + author/date
- **After:** Centered, uppercase, 3-line block matching Nicholls format

### ✅ Document Type
- **Before:** Exemption request
- **After:** Non-exempt review request

### ✅ Page Markers
- **Before:** Regular page numbers (1, 2, 3...)
- **After:** HSIRB page markers (HSIRB 1, HSIRB 2, HSIRB 3...)

### ✅ Font & Spacing
- **Before:** Computer Modern (LaTeX default), double spaced
- **After:** Times New Roman 12pt, single spaced

### ✅ Template Content Added
- Procedural preface with 4-item numbered list
- Form field block with PI/Co-I information
- Educational exercise context paragraph
- Multi-site oversight language (adapted for single-site study)
- Estimated dates, funding source, continuation question

### ✅ Form-Style Layout
- **Before:** Narrative academic document
- **After:** Fill-in-the-blank form with bold labels

---

## Content Updates for Your Study

I've customized the template content for your conjoint analysis classroom exercise:

### Primary Investigator
- **PI:** Dr. Martin Meder (Labor Economics instructor)
- **Co-I:** Dr. Christopher Castille

### Study Details
- **Title:** Theory of Optimal Fringe Benefits Using Conjoint Analysis
- **Population:** Undergraduate students in Dr. Meder's Labor Economics course
- **Study Type:** Educational classroom exercise
- **Duration:** ~30 minutes during class
- **Dates:** Spring 2026 (estimated)

### Exercise Description
- 8 choice tasks with $64K → $59K scenario
- Retention probability assessment
- Group work phase
- 9 assessment questions (including Moryl adaptations)
- Anonymous HTML/CSS/JavaScript application

### Review Category Requested
- **Expedited Review** under Category (7) - behavioral research
- Justification: Educational setting, anonymous data, minimal risk

---

## Side-by-Side Comparison

### Nicholls PDF (Your Template):
```
                    NICHOLLS STATE UNIVERSITY
      HUMAN SUBJECTS INSTITUTIONAL REVIEW BOARD
REQUEST FOR NON-EXEMPT REVIEW BY HUMAN SUBJECTS...

[Procedural preface...]

Procedure:
1. The primary investigator...
2. The Applicant should submit...
3. Applications may be submitted...
4. In cases where...

                    HSIRB 1

                    NICHOLLS STATE UNIVERSITY
      HUMAN SUBJECTS INSTITUTIONAL REVIEW BOARD
REQUEST FOR REVIEW BY HUMAN SUBJECTS...

Title of investigation: ...
Name of primary investigator: ...  Phone: ...
```

### Our New PDF:
```
                    NICHOLLS STATE UNIVERSITY
      HUMAN SUBJECTS INSTITUTIONAL REVIEW BOARD
REQUEST FOR NON-EXEMPT REVIEW BY HUMAN SUBJECTS...

[Procedural preface...]

Procedure:
1. The primary investigator...
2. The Applicant should submit...
3. Applications may be submitted...
4. In cases where...

                    HSIRB 1

                    NICHOLLS STATE UNIVERSITY
      HUMAN SUBJECTS INSTITUTIONAL REVIEW BOARD
REQUEST FOR REVIEW BY HUMAN SUBJECTS...

Title of investigation: Theory of Optimal Fringe Benefits...
Name of primary investigator: Dr. Martin Meder  Phone: 985-448-4237
```

---

## What's Different from the Exempt Version

| Aspect | Exempt Version | Non-Exempt Version |
|--------|---------------|-------------------|
| **Document Type** | Exemption request | Non-exempt review request |
| **Template** | Simplified format | Full Nicholls template with procedure |
| **Review Type** | Exemption basis | Expedited review category |
| **Page Markers** | Regular numbers | HSIRB n format |
| **Spacing** | Double | Single |
| **Font** | LaTeX default | Times New Roman |
| **Header** | Simple title | Centered uppercase block |
| **Procedure Section** | Not included | 4-item numbered list |
| **Form Fields** | Narrative style | Form-style with bold labels |

---

## Files in Bundle

All files have been copied to:  
`Gmail_Safe_Bundle_Oct2025/IRB_Materials/`

Complete IRB package now includes:

**Non-Exempt Version (NEW):**
- ✅ Conjoint_Analysis_NonExempt_IRB_Application.pdf
- ✅ Conjoint_Analysis_NonExempt_IRB_Application.docx
- ✅ Conjoint_Analysis_NonExempt_IRB_Application.Rmd (source)

**Exempt Version (Original):**
- ✅ Conjoint_Analysis_Classroom_Exercise_IRB_Application.pdf
- ✅ Conjoint_Analysis_Classroom_Exercise_IRB_Application.docx
- ✅ Conjoint_Analysis_Classroom_Exercise_IRB_Application.Rmd (source)

**Supporting Documents:**
- ✅ FORMATTING_COMPARISON_REPORT.md
- ✅ IRB_Application_Addendum_Assessment_Items.md
- ✅ IRB_Screenshots_Appendix.html
- ✅ README_IRB_FORMATS.md

---

## Which Version Should You Use?

### Use the Non-Exempt Version If:
- ✅ Your IRB office prefers the standard Nicholls template format
- ✅ You want formatting that exactly matches other Nicholls IRB submissions
- ✅ You're submitting for expedited review
- ✅ You want the formal procedural preface
- ✅ You prefer the form-style layout

### Use the Exempt Version If:
- Your study truly qualifies for exemption (educational setting, anonymous, minimal risk)
- Your IRB office accepts the simpler exemption format
- You prefer the academic narrative style

### Recommendation:
**Use the Non-Exempt version** since it matches your provided template exactly. It requests expedited review, which is appropriate for this low-risk educational exercise.

---

## Formatting Specifications (Technical)

### LaTeX/XeLaTeX Settings:
```yaml
latex_engine: xelatex
font: Times New Roman
font_size: 12pt
line_spacing: single (\singlespacing)
margins: 1 inch all sides
paragraph_spacing: 6pt
paragraph_indent: 0pt
page_markers: HSIRB \thepage
```

### Header Configuration:
```latex
\usepackage{fancyhdr}
\pagestyle{fancy}
\fancyhf{}
\renewcommand{\headrulewidth}{0pt}
\fancyfoot[C]{HSIRB \thepage}
```

---

## Quality Assurance

### Visual Verification:
- ✅ Header block centered and uppercase
- ✅ Procedural preface matches Nicholls format
- ✅ HSIRB page markers present
- ✅ Form fields use bold labels
- ✅ Single spacing throughout
- ✅ Times New Roman font
- ✅ 1-inch margins

### Content Verification:
- ✅ PI information correct (Dr. Martin Meder)
- ✅ Co-I information correct (Dr. Christopher Castille)
- ✅ Study description accurate ($64K → $59K scenario)
- ✅ All 9 assessment items included
- ✅ Moryl (2013) reference included
- ✅ Expedited review justification provided
- ✅ Appendices complete (consent, instruments, technical specs)

---

## Next Steps

### To Submit:
1. **Review** the PDF to ensure all information is correct
2. **Update** dates if needed (currently set to Spring 2026)
3. **Add** CITI training completion dates (currently placeholder)
4. **Print and sign** signature lines
5. **Submit** to your college HSIRB representative

### To Edit:
1. **Open** `Conjoint_Analysis_NonExempt_IRB_Application.Rmd` in RStudio or text editor
2. **Make changes** to content
3. **Re-render** using:
   ```R
   rmarkdown::render('Conjoint_Analysis_NonExempt_IRB_Application.Rmd', 
                     output_format = rmarkdown::pdf_document(latex_engine = 'xelatex'))
   ```

---

## Support

**For questions about:**
- IRB process: Nicholls HSIRB Office (irb@nicholls.edu, 985-448-4171)
- Document formatting: See FORMATTING_COMPARISON_REPORT.md
- Content updates: Edit the .Rmd file and re-render

---

**Status:** ✅ Complete and ready for submission  
**Date:** October 13, 2025  
**Files Created:** 4 (Rmd, PDF, DOCX, Comparison Report)  
**Location:** `IRB files/` and `Gmail_Safe_Bundle_Oct2025/IRB_Materials/`

