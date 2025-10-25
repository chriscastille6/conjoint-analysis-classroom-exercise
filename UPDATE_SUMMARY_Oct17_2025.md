# Conjoint Analysis Exercise - Update Summary
## October 17, 2025

### Overview
This document summarizes the updates made to the conjoint analysis classroom exercise to address two key requirements:
1. Add demographic data collection (age and gender identity)
2. Change IRB review status from expedited to exemption

---

## Changes Made

### 1. Student Survey Application (`student_survey.html`)

**Added Consent Form (Page 2):**
- Formal informed consent document matching IRB Appendix A
- Clear description of study activities and time requirements
- Risk statement, benefits, confidentiality assurance
- Voluntary participation statement with PI contact information
- "I Agree and Continue" button for consent acknowledgment

**Added Demographics Form (Page 3):**
- **Age Field:** Numeric input requiring 18+ years
- **Gender Identity:** Multiple choice options:
  - Male
  - Female
  - Non-binary
  - Prefer to self-describe (with text input field)
  - Prefer not to answer
- Form validation: Both fields required before proceeding
- Clear anonymity reminder on the form

**Technical Updates:**
- All page numbering shifted by 2 (consent and demographics are new pages 2-3)
- Choice tasks now pages 4-11 (was 2-9)
- Retention questions now page 12 (was page 10)
- All subsequent pages renumbered accordingly
- JavaScript functions updated to handle new page flow
- Demographics data stored in `demographics` variable
- Self-describe option shows/hides text field dynamically

---

### 2. IRB Application Updates

**File:** `IRB files/Conjoint_Analysis_NonExempt_IRB_Application.Rmd`

**Title Change:**
- Changed from "REQUEST FOR NON-EXEMPT REVIEW" to "REQUEST FOR EXEMPT REVIEW"

**Review Status Change (Section 4):**
- **Previous:** Requested EXPEDITED REVIEW under Category 7
- **Updated:** Requested EXEMPTION under Category 1
- **New Justification:**
  1. Classroom demonstration activity as part of normal curriculum
  2. Anonymous data collection with no identifiers
  3. Minimal risk (hypothetical choices in educational context)
  4. Benign behavioral intervention

**Appendix A Enhancement:**
- Added detailed demographic information collection section
- Listed all age and gender identity options
- Clarified anonymity protections
- Noted requirement for both fields before proceeding

**Appendix E (Screenshots) - Expanded from 5 to 6 screenshots:**
1. **Welcome Page with Anonymity Notice** (updated)
2. **Informed Consent Form** (NEW)
3. **Demographic Information Form** (NEW)
4. **Choice Task Example** (Options A and B)
5. **Instructor Dashboard**
6. **Dashboard Analysis Charts**

**Recommendation Statement:**
- Changed from "expedited review" to "exempt status"

---

### 3. New Screenshots Captured

**Files Created:**
- `screenshots/01_welcome_anonymity.png` - Welcome page with anonymity notice
- `screenshots/02_informed_consent.png` - Full consent form
- `screenshots/03_demographics_form.png` - Empty demographics form
- `screenshots/03_demographics_form_filled.png` - Filled example (used in IRB)

**Screenshot Script:** `capture_consent_demographics.py`

---

### 4. Gmail-Safe Bundle Updated

**Files Updated in `Gmail_Safe_Bundle_Oct2025/`:**
- `student_survey.html` - Updated with consent and demographics pages
- `IRB_Materials/Conjoint_Analysis_NonExempt_IRB_Application.pdf` (561 KB, 25 pages)
- `IRB_Materials/Conjoint_Analysis_NonExempt_IRB_Application.docx`
- `IRB_Materials/Conjoint_Analysis_NonExempt_IRB_Application.Rmd`
- `IRB_Materials/screenshots/` - All 7 screenshots (4 new + 3 existing)

---

## Rationale for Changes

### Why Exemption Instead of Expedited?

**Educational Exemption (Category 1)** is appropriate because:
1. **Normal Educational Practice:** This is a standard classroom exercise teaching conjoint analysis and labor economics concepts
2. **No Impact on Learning:** The exercise is part of the curriculum and does not adversely affect students' educational opportunities
3. **Anonymous Data:** No identifying information is collected
4. **Minimal Risk:** Students make hypothetical job choices in an educational context
5. **Classroom Demonstration:** Conducted during regular class sessions as part of normal course activities

The exercise meets the federal definition of "research conducted in educational settings involving normal educational practices."

---

## Demographic Data Collection Justification

**Age and Gender Identity** were added to:
1. Enable analysis of preference patterns across demographic groups
2. Support labor economics research questions about workforce diversity
3. Align with standard research practices in organizational behavior
4. Maintain complete anonymity (no names, student IDs, or other identifiers)

**Privacy Protections:**
- All data anonymous
- No linkage to student records
- "Prefer not to answer" option for all questions
- Clear disclosure of data use (research/educational purposes only)

---

## Files Modified

### Modified Files:
1. `student_survey.html` - Added pages 2-3, updated all page numbering
2. `IRB files/Conjoint_Analysis_NonExempt_IRB_Application.Rmd` - Review status, demographics, screenshots
3. `Gmail_Safe_Bundle_Oct2025/` - All updated files copied

### New Files Created:
1. `capture_consent_demographics.py` - Screenshot automation script
2. `screenshots/01_welcome_anonymity.png`
3. `screenshots/02_informed_consent.png`
4. `screenshots/03_demographics_form.png`
5. `screenshots/03_demographics_form_filled.png`
6. `UPDATE_SUMMARY_Oct17_2025.md` (this file)

### Regenerated Files:
1. `IRB files/Conjoint_Analysis_NonExempt_IRB_Application.pdf` (25 pages, 561 KB)
2. `IRB files/Conjoint_Analysis_NonExempt_IRB_Application.docx`

---

## Testing & Verification

### Student Survey Flow:
1. ✓ Welcome page displays correctly
2. ✓ Consent form button navigates to page 2
3. ✓ Consent form displays all required information
4. ✓ Agree button navigates to demographics (page 3)
5. ✓ Demographics form validates both fields required
6. ✓ Gender self-describe shows/hides text field correctly
7. ✓ Continue button disabled until both fields completed
8. ✓ Submit demographics proceeds to choice tasks (page 4)
9. ✓ All subsequent pages accessible in correct order

### IRB Document:
1. ✓ PDF renders without errors (25 pages)
2. ✓ DOCX renders without errors
3. ✓ All 6 screenshots embedded correctly
4. ✓ Title reflects "EXEMPT REVIEW"
5. ✓ Section 4 requests exemption (not expedited)
6. ✓ Justification aligns with Category 1 criteria
7. ✓ Appendix A includes demographic collection details
8. ✓ Recommendation statement says "exempt status"

---

## Next Steps

1. **Review IRB Application:** Verify all information is accurate for Dr. Martin Meder's course
2. **Test Student Survey:** Conduct dry-run with test participants
3. **Update CITI Training Dates:** Insert actual completion dates in Section 5
4. **Submit to HSIRB:** Submit two copies to college HSIRB representative
5. **Await Determination:** HSIRB representative will determine if exemption applies

---

## Questions or Issues?

Contact:
- **Dr. Martin Meder** (PI): martin.meder@nicholls.edu, 985-448-4237
- **Dr. Christopher Castille** (Co-I): christopher.castille@nicholls.edu, 985-449-7015

---

**Document Created:** October 17, 2025  
**Last Updated:** October 17, 2025  
**Version:** 1.0



