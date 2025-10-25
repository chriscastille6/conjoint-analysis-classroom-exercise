# Final Update Summary - Consent Collection Method
## October 17, 2025

### Updates Made:
1. **Two-Checkbox Consent Capture** - Radio buttons for explicit consent
2. **Demographics Expanded** - Added race/ethnicity field (NIH-standard categories)

### Critical Change: Two-Checkbox Consent Capture

Based on IRB feedback, the consent collection method has been updated to use **two radio button options** (checkboxes) for explicit consent capture.

---

## Updated Consent Form (Page 2)

### Previous Method:
- Two separate buttons: "I Agree and Continue" and "I Do Not Wish to Participate"
- Button-based consent indication

### NEW Method (Current):
**Two Radio Button Checkboxes:**

```
☑ I consent to participate in this study and agree to the terms described above.

☐ I do not consent to participate in this study.
```

**Requirements:**
- Student **must** select one option (radio buttons are mutually exclusive)
- "Continue" button is **disabled** until a choice is made
- Selection enables the button, allowing student to proceed

---

## Routing Logic

### If "Consent" is Selected (☑):
1. Student clicks enabled "Continue →" button
2. Application navigates to **Demographics Form (Page 3)**
3. After demographics, student proceeds to **Exercise (Pages 4+)**

### If "Do Not Consent" is Selected (☐):
1. Student clicks enabled "Continue →" button
2. Application navigates directly to **Thank You Page (Page 17)**
3. Special "declined" message displayed:
   - "We respect your decision not to participate"
   - **"Your decision will have no impact on your course grade"**
   - PI contact information provided
   - Permission to close window

---

## Why This Approach?

### IRB Compliance:
1. **Explicit Choice Required:** Student must actively select consent or decline
2. **No Default Selection:** Cannot proceed without making a choice
3. **Mutually Exclusive:** Radio buttons prevent selecting both options
4. **Clear Documentation:** Consent decision is captured and recorded
5. **Equal Prominence:** Both options presented with equal visual weight

### Technical Benefits:
- Radio buttons enforce single selection (HTML standard behavior)
- Disabled button state provides clear affordance
- JavaScript routing handles both paths appropriately
- Anonymous data collection maintained

---

## Files Updated

### 1. **student_survey.html**
- Replaced two-button consent UI with radio button checkboxes
- Added `handleConsentChoice()` function for routing
- Added two thank-you messages (completed vs. declined)
- Updated JavaScript to enable/disable continue button

### 2. **IRB Application (.Rmd)**
- Added "Consent Collection Method" section in Appendix A
- Documented radio button approach
- Explained routing for consent vs. decline
- Clarified grade-neutrality statement

### 3. **Screenshots**
- Updated `02_informed_consent.png` to show new checkbox interface
- Captured consent form with radio button options visible

### 4. **Gmail-Safe Bundle**
- All updated files copied to bundle
- IRB PDF and DOCX regenerated (26 pages)
- Updated screenshots included

---

## Documentation

Created two new documents:

1. **CONSENT_CAPTURE_EXPLANATION.md** - Detailed explanation of consent method
2. **FINAL_UPDATE_SUMMARY.md** (this file) - Summary of final changes

---

## Testing Checklist

✓ Radio buttons enforce single selection  
✓ Continue button disabled until selection made  
✓ Continue button enables after selection  
✓ Consent path routes to demographics (Page 3)  
✓ Decline path routes to thank you (Page 17)  
✓ Declined message displays correctly  
✓ No data collected from decliners  
✓ Grade-neutrality message clear and prominent  
✓ Mobile responsive (large touch targets)  
✓ Screenshot captures new interface  

---

## Complete Student Journey

### Path 1: Consent Given
1. Welcome Page → "Continue to Consent Form"
2. Consent Form → Select "☑ I consent" → Click "Continue"
3. Demographics Form → Enter age + gender + race → Click "Continue to Survey"
4. Choice Tasks (8 rounds) → Demographics → Retention Questions
5. Group Work → Assessment Questions
6. Thank You (Completed) → "Your responses recorded..."

### Path 2: Consent Declined
1. Welcome Page → "Continue to Consent Form"
2. Consent Form → Select "☐ I do not consent" → Click "Continue"
3. Thank You (Declined) → "Your decision will have no impact on your grade..."
4. [Exercise never shown, no data collected]

---

## IRB Submission Ready

The application now meets IRB requirements for:
- ✓ Explicit informed consent with active choice
- ✓ Voluntary participation (clear decline option)
- ✓ Grade-neutrality for non-participants
- ✓ Anonymous data collection
- ✓ Minimal risk (educational exercise)
- ✓ Demographic data collection: age, gender identity, race/ethnicity (with privacy)
- ✓ NIH-standard race/ethnicity categories for federal compliance
- ✓ Proper documentation (consent method explained in IRB)

**Review Status:** Requesting EXEMPTION (Category 1 - Educational Settings)

---

## Files Modified (Final List)

```
student_survey.html                                       [Updated: Checkbox consent]
IRB files/Conjoint_Analysis_NonExempt_IRB_Application.Rmd [Updated: Consent method]
IRB files/Conjoint_Analysis_NonExempt_IRB_Application.pdf [Regenerated: 26 pages]
IRB files/Conjoint_Analysis_NonExempt_IRB_Application.docx[Regenerated]
screenshots/02_informed_consent.png                       [Updated: New interface]
Gmail_Safe_Bundle_Oct2025/                                [All files updated]
CONSENT_CAPTURE_EXPLANATION.md                            [NEW: Detailed explanation]
FINAL_UPDATE_SUMMARY.md                                   [NEW: This file]
```

---

## Next Steps

1. **Review updated consent form** in browser (student_survey.html)
2. **Review IRB PDF** (verify Appendix A consent method section)
3. **Conduct dry-run** with test participants
4. **Submit to HSIRB** for exemption determination

---

**All changes complete and ready for IRB submission.**

---

**Contact:**
- Dr. Martin Meder (PI): martin.meder@nicholls.edu, 985-448-4237
- Dr. Christopher Castille (Co-I): christopher.castille@nicholls.edu, 985-449-7015

**Date:** October 17, 2025  
**Version:** Final - Checkbox Consent Implementation


