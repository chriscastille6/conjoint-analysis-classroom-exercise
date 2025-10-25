# Demographics Update - Race/Ethnicity Addition
## October 17, 2025

### Overview
Added race/ethnicity as a third demographic field to the student survey and updated all IRB documentation accordingly.

---

## What Changed

### Student Survey Application
**File:** `student_survey.html`

**Page 3 (Demographics Form):**
- Added race/ethnicity field after gender identity
- Uses NIH-standard categories for federal research compliance:
  - American Indian or Alaska Native
  - Asian
  - Black or African American
  - Native Hawaiian or Other Pacific Islander
  - White
  - More than one race
  - Prefer to self-describe (with text input)
  - Prefer not to answer

**JavaScript Updates:**
- Updated `checkDemographicsComplete()` function to require race selection
- Added `raceRadios` event listeners for validation
- Added race self-describe text field toggle (same pattern as gender)
- Updated `submitDemographics()` to capture race in demographics object

**Data Collection:**
Demographics object now contains: `{ age, gender, race }`

---

## IRB Documentation

**File:** `IRB files/Conjoint_Analysis_NonExempt_IRB_Application.Rmd`

**Appendix A Updated:**
- Added race/ethnicity bullet point with all category options
- Updated participant requirement text to reflect three demographic fields
- Clarified that "prefer not to answer" is available for all questions

**Files Regenerated:**
- `Conjoint_Analysis_NonExempt_IRB_Application.pdf` (26 pages)
- `Conjoint_Analysis_NonExempt_IRB_Application.docx`

---

## Screenshots

**File:** `screenshots/03_demographics_form_filled.png`

**Updated to show:**
- Age: 22 (example)
- Gender Identity: Female (example)
- Race/Ethnicity: Asian (example)
- All three fields completed before "Continue to Survey" button enables

---

## Validation Requirements

**Before the update:**
- Age (18+) ✓
- Gender Identity ✓

**After the update:**
- Age (18+) ✓
- Gender Identity ✓
- Race/Ethnicity ✓

All three fields must be completed (including "prefer not to answer" options) before the continue button enables.

---

## NIH Compliance

The race/ethnicity categories follow NIH standards for federally-funded research:

1. **American Indian or Alaska Native** - A person having origins in any of the original peoples of North and South America (including Central America) and who maintains tribal affiliation or community attachment.

2. **Asian** - A person having origins in any of the original peoples of the Far East, Southeast Asia, or the Indian subcontinent.

3. **Black or African American** - A person having origins in any of the Black racial groups of Africa.

4. **Native Hawaiian or Other Pacific Islander** - A person having origins in any of the original peoples of Hawaii, Guam, Samoa, or other Pacific Islands.

5. **White** - A person having origins in any of the original peoples of Europe, the Middle East, or North Africa.

6. **More than one race** - For participants who identify with multiple racial categories.

7. **Prefer to self-describe** - Open text input for participants who prefer to use their own terminology.

8. **Prefer not to answer** - Maintains voluntary participation principles.

---

## Privacy & Anonymity

**Protections Maintained:**
- No identifying information collected
- All demographic responses anonymous
- "Prefer not to answer" available for all questions
- Data used for research/educational purposes only
- Cannot link responses back to individual students

**IRB Justification:**
Race/ethnicity data enables:
- Analysis of preference patterns across demographic groups
- Research on workforce diversity and compensation preferences
- Labor economics insights on demographic differences
- Support for equal opportunity and inclusion research

---

## Files Updated

### Core Files:
1. `student_survey.html` - Demographics form with race field
2. `IRB files/Conjoint_Analysis_NonExempt_IRB_Application.Rmd` - Documentation
3. `IRB files/Conjoint_Analysis_NonExempt_IRB_Application.pdf` - Regenerated
4. `IRB files/Conjoint_Analysis_NonExempt_IRB_Application.docx` - Regenerated
5. `screenshots/03_demographics_form_filled.png` - Updated screenshot

### Bundle Files:
6. `Gmail_Safe_Bundle_Oct2025/student_survey.html`
7. `Gmail_Safe_Bundle_Oct2025/IRB_Materials/Conjoint_Analysis_NonExempt_IRB_Application.pdf`
8. `Gmail_Safe_Bundle_Oct2025/IRB_Materials/Conjoint_Analysis_NonExempt_IRB_Application.docx`
9. `Gmail_Safe_Bundle_Oct2025/IRB_Materials/Conjoint_Analysis_NonExempt_IRB_Application.Rmd`
10. `Gmail_Safe_Bundle_Oct2025/IRB_Materials/screenshots/03_demographics_form_filled.png`

### Documentation:
11. `CONSENT_CAPTURE_EXPLANATION.md` - Updated demographics section
12. `DEMOGRAPHICS_UPDATE_Oct17_2025.md` - This document

---

## Testing Checklist

✓ Demographics form displays three fields (age, gender, race)  
✓ All three fields required before continue button enables  
✓ Race self-describe text field shows/hides correctly  
✓ Demographics data captured in object: `{ age, gender, race }`  
✓ IRB Appendix A documents all race/ethnicity options  
✓ Screenshot shows all three demographic fields  
✓ IRB PDF regenerates without errors  
✓ Gmail-Safe Bundle contains all updated files  

---

## Next Steps

1. Review demographics form in browser to verify UI/UX
2. Verify IRB PDF includes race/ethnicity documentation
3. Conduct test run with all three demographic fields
4. Submit updated IRB application if previously submitted

---

**Document Created:** October 17, 2025  
**Race/Ethnicity Added:** October 17, 2025  
**Version:** 1.0  

**Contact:**
- Dr. Martin Meder: martin.meder@nicholls.edu, 985-448-4237
- Dr. Christopher Castille: christopher.castille@nicholls.edu, 985-449-7015


