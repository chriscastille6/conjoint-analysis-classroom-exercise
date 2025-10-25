# Consent Capture Method - Explanation
## Conjoint Analysis Classroom Exercise

### Overview
This document explains how informed consent is captured in the student survey application, addressing IRB requirements for explicit consent documentation.

---

## Consent Flow

### 1. **Welcome Page (Page 1)**
Students see an introduction to the exercise with:
- Exercise overview and time estimate
- Privacy and anonymity assurance
- Budget context and learning objectives
- Button: "Continue to Consent Form →"

### 2. **Informed Consent Form (Page 2)**
Students are presented with a formal IRB consent document containing:

**Information Provided:**
- Study purpose and activities
- Time requirement (30 minutes)
- Risks (none anticipated)
- Benefits (learning outcomes)
- Confidentiality assurance
- Voluntary participation statement
- PI contact information

**Consent Capture - Two Radio Button Checkboxes:**

Students **must** actively select one of two mutually exclusive options:

```
☑ I consent to participate in this study and agree to the terms described above.

☐ I do not consent to participate in this study.
```

**Technical Implementation:**
- Radio buttons (name="consent") ensure only one choice can be selected
- "Continue" button is **disabled** until a selection is made
- Visual styling: Highlighted yellow box with clear instructions
- Both options are equally prominent and accessible

### 3. **Post-Consent Routing**

**If Consent is Given (☑ selected):**
1. Student clicks "Continue →" button
2. Application navigates to Demographics Form (Page 3)
3. After demographics, student proceeds to exercise (Pages 4+)

**If Consent is Declined (☐ selected):**
1. Student clicks "Continue →" button
2. Application navigates directly to Thank You Page (Page 17)
3. Special "declined" message is displayed with:
   - Acknowledgment of their decision
   - Clear statement: **"Your decision will have no impact on your course grade"**
   - PI contact information
   - Permission to close window

---

## Why Radio Buttons (Not Checkboxes)?

**Reason:** IRB best practice requires **explicit, mutually exclusive consent**.

**Radio buttons ensure:**
- Only one choice can be made (consent OR decline, not both)
- No default selection (students must actively choose)
- Clear binary decision point
- Better alignment with informed consent regulations

**Checkboxes would allow:**
- Both to be checked (ambiguous)
- Neither to be checked (passive decline)
- Less clear documentation of active choice

---

## Data Capture

**What is Stored:**
- Consent decision: "yes" or "no" (captured in `handleConsentChoice()` function)
- If "no": No further data is collected (no demographics, no exercise data)
- If "yes": Proceeds to demographics and exercise data collection

**Anonymity Maintained:**
- No names, student IDs, or identifying information collected
- Consent record stored anonymously with survey responses
- Cannot link responses back to individual students

---

## IRB Compliance Features

### ✓ **Explicit Consent**
- Active selection required (not passive)
- Cannot proceed without making a choice

### ✓ **Voluntary Participation**
- Equally prominent "consent" and "do not consent" options
- Clear statement that declining has no grade impact
- Easy opt-out at consent stage

### ✓ **Informed Decision**
- Full IRB consent document presented before choice
- All required elements included (risks, benefits, time, etc.)
- PI contact information provided

### ✓ **Documentation**
- Consent decision recorded with survey data
- Timestamp available from submission
- Audit trail for IRB review

### ✓ **Protection of Non-Participants**
- Declining students never see exercise content
- No data collected from non-consenters
- Reassurance provided about grade neutrality

---

## Visual Design

**Consent Choice Box:**
- Yellow/amber background (`#fff3cd`) draws attention
- Border: Warning color (`#ffc107`) indicates important decision
- White cards for each option provide clarity
- Large radio buttons (20px × 20px) are easy to select
- Helper text: "You must select one option to continue"

**Button State:**
- **Disabled** (gray) until selection made
- **Enabled** (blue) after selection
- Clear affordance that action is required

---

## Code Implementation

### HTML Structure (Page 2):
```html
<label>
    <input type="radio" name="consent" id="consentYes" value="yes">
    <span>☑ I consent to participate...</span>
</label>
<label>
    <input type="radio" name="consent" id="consentNo" value="no">
    <span>☐ I do not consent to participate...</span>
</label>
<button id="consentContinueBtn" onclick="handleConsentChoice()" disabled>
    Continue →
</button>
```

### JavaScript Logic:
```javascript
// Enable continue button when selection made
consentRadios.forEach(radio => {
    radio.addEventListener('change', function() {
        consentBtn.disabled = false;
    });
});

// Handle consent routing
function handleConsentChoice() {
    if (consentYes.checked) {
        showPage(3); // Demographics
    } else if (consentNo.checked) {
        // Show declined thank you message
        document.getElementById('thankYouCompleted').style.display = 'none';
        document.getElementById('thankYouDeclined').style.display = 'block';
        showPage(17); // Thank you page
    }
}
```

---

## IRB Documentation

The consent capture method is documented in the IRB application (Appendix A) with:

1. **Consent form text** (verbatim from application)
2. **Consent collection method** (radio button explanation)
3. **Routing logic** (consent vs. decline paths)
4. **Screenshot** of the actual consent form interface

---

## Testing & Verification

### Test Scenarios:
1. ✓ Cannot proceed without selecting an option
2. ✓ Selecting "consent" enables button and routes to demographics
3. ✓ Selecting "decline" enables button and routes to thank you
4. ✓ Decline message states no grade impact
5. ✓ Cannot select both options (radio button mutual exclusivity)
6. ✓ Mobile responsive (radio buttons large enough on touch screens)

---

## Questions or Modifications?

**Contact:**
- Dr. Martin Meder: martin.meder@nicholls.edu, 985-448-4237
- Dr. Christopher Castille: christopher.castille@nicholls.edu, 985-449-7015

---

**Document Created:** October 17, 2025  
**Last Updated:** October 17, 2025  
**Related Files:**
- `student_survey.html` (consent form implementation)
- `IRB files/Conjoint_Analysis_NonExempt_IRB_Application.Rmd` (IRB documentation)
- `screenshots/02_informed_consent.png` (visual documentation)



