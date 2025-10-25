# Non-Exempt IRB Application - Quick Reference

**Created:** October 13, 2025  
**Status:** ✅ Ready for Submission

---

## Files Available

### Non-Exempt Version (Matches Nicholls Template)

**PDF (Recommended for submission):**
- `Conjoint_Analysis_NonExempt_IRB_Application.pdf`
- 54 KB, formatted exactly like Nicholls IRB Submission.pdf
- Times New Roman, single-spaced, HSIRB page markers

**Word (For editing):**
- `Conjoint_Analysis_NonExempt_IRB_Application.docx`
- 21 KB, editable in Microsoft Word

**Source:**
- `Conjoint_Analysis_NonExempt_IRB_Application.Rmd`
- Located in `IRB files/` directory

---

## Key Features

✅ **Centered uppercase header block**  
✅ **Procedural preface with 4-item list**  
✅ **HSIRB page markers** (HSIRB 1, HSIRB 2, etc.)  
✅ **Form-style field layout**  
✅ **Times New Roman 12pt font**  
✅ **Single spacing**  
✅ **All template content included**

---

## What's Inside

**Page 1:**
- NICHOLLS STATE UNIVERSITY header
- Procedural instructions (4 numbered items)
- HSIRB 1 page marker

**Page 2:**
- Form fields block
  - Title of investigation
  - PI: Dr. Martin Meder
  - Co-I: Dr. Christopher Castille  
  - Educational exercise description
  - Estimated dates: Spring 2026
  - Funding: No external funding
- HSIRB 2 page marker

**Pages 3+:**
- Description of Project (8-phase exercise)
- Recruitment procedures
- Subject benefits and costs
- Basis for expedited review
- CITI training
- Statement of risk
- Appendices (consent, instruments, technical specs, Moryl assessment items)

---

## Differences from Exempt Version

| Feature | Exempt Version | Non-Exempt Version |
|---------|---------------|-------------------|
| **Template** | Simplified | Full Nicholls template |
| **Header** | Simple title | Centered uppercase block |
| **Procedure** | Not included | 4-item numbered list |
| **Page Markers** | 1, 2, 3... | HSIRB 1, HSIRB 2, HSIRB 3... |
| **Spacing** | Double | Single |
| **Font** | LaTeX default | Times New Roman |
| **Layout** | Narrative | Form-style |

---

## Quick Start

### To Submit:
1. Open `Conjoint_Analysis_NonExempt_IRB_Application.pdf`
2. Review all information
3. Print signature pages
4. Submit to college HSIRB representative

### To Edit:
1. Open `Conjoint_Analysis_NonExempt_IRB_Application.docx` in Word
2. Make changes
3. Save and submit

OR

1. Open `.Rmd` file in `IRB files/` directory
2. Edit in RStudio or text editor
3. Re-render to PDF using:
   ```R
   rmarkdown::render('Conjoint_Analysis_NonExempt_IRB_Application.Rmd',
                     output_format = rmarkdown::pdf_document(latex_engine = 'xelatex'))
   ```

---

## Review Type

**Requesting:** Expedited Review under Category (7)
- Behavioral research with minimal risk
- Anonymous data collection
- Educational setting
- Survey/choice methodology

**Justification:** Educational classroom exercise, no sensitive information, completely anonymous, voluntary participation

---

## Documentation

**Full details:** See `NON_EXEMPT_IRB_SUMMARY.md` in IRB files directory

**Formatting analysis:** See `FORMATTING_COMPARISON_REPORT.md`

**All formats explained:** See `README_IRB_FORMATS.md`

---

## Support

**Nicholls HSIRB Office:**  
Email: irb@nicholls.edu  
Phone: (985) 448-4171

**Principal Investigator:**  
Dr. Martin Meder  
Email: martin.meder@nicholls.edu  
Phone: 985-448-4237

**Co-Investigator:**  
Dr. Christopher Castille  
Email: christopher.castille@nicholls.edu  
Phone: 985-449-7015

---

**This version matches the Nicholls IRB Submission.pdf format exactly.**

