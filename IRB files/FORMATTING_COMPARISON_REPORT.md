# Formatting Comparison Report: Nicholls IRB vs Current Document

**Date:** October 13, 2025  
**Comparison:** Nicholls IRB Submission.pdf vs Conjoint_Analysis_Classroom_Exercise_IRB_Application.pdf

---

## Document Metadata

| Attribute | Nicholls PDF | Our Current PDF | Change Needed |
|-----------|--------------|-----------------|---------------|
| **Pages** | 48 pages | ~12 pages | Add template sections |
| **Page Size** | 612 x 792 pts (letter) | Letter | ✓ Match |
| **Producer** | Google Docs | R Markdown/LaTeX | n/a |

---

## Page Setup & Typography

| Attribute | Nicholls PDF | Our Current PDF | Change Needed |
|-----------|--------------|-----------------|---------------|
| **Margins** | ~1 inch all sides | 1 inch all sides | ✓ Match |
| **Font** | Times New Roman (or similar serif) | Computer Modern (LaTeX default) | Change to Times New Roman |
| **Font Size** | 12 pt body text | 10-11 pt body text | Increase to 12 pt |
| **Line Spacing** | Single or 1.15 | Double (`\doublespacing`) | Change to single |
| **Paragraph Spacing** | Tight (form style) | Standard (academic) | Reduce paragraph spacing |

---

## Header & Title Block

| Attribute | Nicholls PDF | Our Current PDF | Change Needed |
|-----------|--------------|-----------------|---------------|
| **First Page Header** | Centered, uppercase, 3-line block:<br>NICHOLLS STATE UNIVERSITY<br>HUMAN SUBJECTS INSTITUTIONAL REVIEW BOARD<br>REQUEST FOR NON-EXEMPT REVIEW ... | Title + Author + Date (left-aligned) | Replace with centered uppercase block |
| **Title Format** | All caps, centered, multi-line | Mixed case, centered | Change to all caps, multi-line |
| **Author/Date** | No author/date on first page | Author and date shown | Remove from first page |

---

## Page Markers & Numbers

| Attribute | Nicholls PDF | Our Current PDF | Change Needed |
|-----------|--------------|-----------------|---------------|
| **Page Markers** | "HSIRB 1", "HSIRB 2", "HSIRB 3" at bottom center | Regular page numbers (1, 2, 3...) | Replace with "HSIRB n" format |
| **First Page** | HSIRB 1 present | Page 1 present | Update format |
| **Position** | Bottom center | Bottom center | ✓ Match |

---

## Template Content (NOT in our current version)

### Nicholls Has (We Need to Add):

1. **Procedural Preface** (before form fields)
   - Introductory paragraph about HSIRB purpose and submission guidance
   - "Procedure:" numbered list (4 items)
   - Explains EXEMPT, EXPEDITED, and FULL COMMITTEE categories

2. **Form Field Block** (page 2)
   - Title of investigation
   - Name of primary investigator + Phone (inline)
   - Faculty supervisor
   - Address where HSIRB action letter is to be sent
   - Other investigators involved (bulleted list)
   - Multi-site research paragraph (ARIM description)
   - IRB oversight and CITI training requirements
   - Amendment policy
   - Estimated start/completion dates
   - Date submitted to HSIRB
   - Source of project funds
   - Continuation question (yes/no)
   - "(Attach additional pages as necessary)" note

---

## Headings & Structure

| Attribute | Nicholls PDF | Our Current PDF | Change Needed |
|-----------|--------------|-----------------|---------------|
| **Section Headers** | Uppercase, centered (page 1)<br>Mixed case (form fields) | Markdown headers (##, ###) | Match Nicholls style |
| **Numbering** | No section numbering in template | No section numbering | ✓ Match |
| **Bold Labels** | Form field labels in bold | Some bold usage | Increase bold for form fields |

---

## Lists & Bullets

| Attribute | Nicholls PDF | Our Current PDF | Change Needed |
|-----------|--------------|-----------------|---------------|
| **Procedure List** | Numbered (1, 2, 3, 4) | n/a (not present) | Add numbered list |
| **Bullet Style** | Filled circle bullets (●) | Varied (-, •, etc.) | Standardize to ● |
| **Indentation** | Standard indent | Standard indent | ✓ Match |
| **Spacing** | Tight within lists | Standard | Reduce spacing |

---

## Document Type

| Attribute | Nicholls PDF | Our Current PDF | Change Needed |
|-----------|--------------|-----------------|---------------|
| **Document Type** | NON-EXEMPT REVIEW | EXEMPTION REQUEST | **MAJOR:** Change to non-exempt form |
| **Form Style** | Fill-in-the-blank form | Narrative document | Convert to form style |
| **Template Text** | Includes procedure instructions | No procedure instructions | Add verbatim |

---

## Specific Content Differences

### Nicholls Has (Page 1):
```
NICHOLLS STATE UNIVERSITY
HUMAN SUBJECTS INSTITUTIONAL REVIEW BOARD
REQUEST FOR NON-EXEMPT REVIEW BY HUMAN SUBJECTS INSTITUTIONAL REVIEW BOARD

[Introductory paragraph about HSIRB]

Procedure:
1. The primary investigator (Referred to as the "applicant") planning a research activity...
2. The Applicant should submit two copies...
3. Applications may be submitted to the college HSIRB representative at any time...
4. In cases where a full review of the application is required...

HSIRB 1
```

### Our Current Has (Page 1):
```
NICHOLLS STATE UNIVERSITY - Request for HSIRB Exemption
Dr. Christopher Castille
2025-10-13

NICHOLLS STATE UNIVERSITY
Request for HSIRB Exemption

Name(s) of Principal Investigator(s): Dr. Martin Meder...
```

---

## Implementation Priority

### High Priority (Major Visual/Content Differences):
1. ✓ Add centered, uppercase 3-line header block
2. ✓ Insert procedural preface with numbered instructions
3. ✓ Change page markers from "1, 2, 3" to "HSIRB 1, HSIRB 2, HSIRB 3"
4. ✓ Convert to form-field style (bold labels, inline values)
5. ✓ Change line spacing from double to single
6. ✓ Change font to Times New Roman at 12pt
7. ✓ Insert form field block with PI/Co-I/investigators/dates/funding
8. ✓ Add multi-site research paragraph (ARIM description)

### Medium Priority (Formatting Details):
9. ✓ Remove author/date from title page (embedded in form fields instead)
10. ✓ Reduce paragraph spacing (form style vs academic)
11. ✓ Standardize bullet style to filled circles (●)
12. ✓ Adjust heading styles (uppercase for main, mixed for sections)

### Low Priority (Nice to Have):
13. Match exact whitespace and line breaks
14. Fine-tune list indentation
15. Ensure page breaks match exactly

---

## LaTeX/Rmd Changes Required

### YAML Header:
```yaml
---
title: ""  # Remove title, use raw LaTeX instead
author: ""  # Remove author
date: ""  # Remove date
output: 
  pdf_document:
    latex_engine: xelatex  # For Times New Roman support
    toc: false
    number_sections: false
header-includes:
  - \usepackage[margin=1in]{geometry}
  - \usepackage{fontspec}
  - \setmainfont{Times New Roman}[Scale=1.0]
  - \usepackage{setspace}
  - \singlespacing  # Change from \doublespacing
  - \usepackage{fancyhdr}
  - \pagestyle{fancy}
  - \fancyhf{}
  - \renewcommand{\headrulewidth}{0pt}
  - \fancyfoot[C]{HSIRB \thepage}
  - \usepackage{titling}
  - \pretitle{\begin{center}\large}
  - \posttitle{\end{center}}
---
```

### Content Structure:
1. Centered header block (raw LaTeX)
2. Procedural preface
3. Page break
4. Second header block
5. Form fields
6. Page break
7. Project-specific sections

---

## Summary

**Total Changes:** 13 major formatting changes + template content insertion

**Estimated Impact:** Complete redesign of document structure and formatting

**Risk:** High - this is essentially creating a new document template

**Recommendation:** Create new Rmd file (`...NonExempt.Rmd`) rather than modifying existing exempt version

---

**Compiled by:** Cursor AI Assistant  
**Date:** October 13, 2025

