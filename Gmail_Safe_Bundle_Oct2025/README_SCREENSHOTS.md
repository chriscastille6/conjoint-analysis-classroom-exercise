# Screenshots for IRB Submission

**Status:** Ready for Generation  
**Last Updated:** October 13, 2025  
**Bundle:** Gmail_Safe_Bundle_Oct2025

---

## Overview

Screenshots are included in the IRB materials to show reviewers exactly what students and instructors will see during the exercise. This helps IRB reviewers understand:

1. **User Interface** - How the application looks and functions
2. **Privacy Protections** - Anonymity notices and data handling
3. **Educational Design** - Visual learning aids and instruction clarity
4. **Technical Implementation** - Mobile responsiveness and accessibility

---

## What's Included

### 1. IRB Screenshots Appendix ✅

**File:** `IRB_Materials/IRB_Screenshots_Appendix.html`

**Status:** Updated with correct information ($59K budget, 9 components)

**Contents:**
- Placeholder sections for 9 key screenshots
- Detailed descriptions of what each screenshot should show
- Technical specifications
- Educational design features
- Ready to insert actual images

**Key Updates Made:**
- ✅ Fixed all budget references: $64K baseline → $59K (was $150K)
- ✅ Added 9-component breakdown (including Managerial Training)
- ✅ Updated visual chart descriptions (BLUE/GREY, GREEN/RED)
- ✅ Added October 2025 version notes
- ✅ Included generation instructions

### 2. Screenshot Generation Instructions ✅

**File:** `SCREENSHOT_INSTRUCTIONS.md`

**Provides Two Methods:**

**Method 1: Automated (Recommended)**
- Uses existing `take_screenshots.py` script
- Requires Python, Selenium, Chrome
- Generates all 9 screenshots automatically
- Saves to `screenshots/` directory

**Method 2: Manual (Easier)**
- No setup required
- Step-by-step instructions for each screenshot
- Uses browser's built-in screenshot tool
- Takes about 10 minutes

---

## Screenshots Needed (9 Total)

### Student Survey (7 screenshots)

1. **Welcome Page** - Shows introduction, anonymity notice, start button
2. **Baseline Package** - Shows $64K baseline with chart, $5K reduction context
3. **Choice Task** - Shows Options A & B with visual charts (BLUE/GREY, GREEN/RED)
4. **Retention Questions** - Shows 4 scenarios with sliders (0-100%)
5. **Wait Page** - Shows waiting instructions between phases
6. **Assessment Questions** - Shows all 9 assessment items
7. **Thank You Page** - Shows completion confirmation

### Instructor Dashboard (2 screenshots)

8. **Dashboard - Empty** - Shows initial view with controls
9. **Dashboard - With Data** - Shows charts, tables, analysis results

---

## How to Generate Screenshots

### Quick Method (10 minutes)

1. **Open the apps:**
```bash
cd Gmail_Safe_Bundle_Oct2025/HTML_Apps
open student_survey.html      # Mac
open instructor_dashboard.html # Mac
```

2. **Take screenshots:**
- **Mac:** Cmd+Shift+4 (selection tool)
- **Windows:** Win+Shift+S (Snipping Tool)
- **Linux:** Shift+PrtScn (area selection)

3. **Save with clear names:**
- `01_welcome_page.png`
- `02_baseline_package.png`
- `03_choice_task.png`
- etc.

4. **Insert into appendix:**
- Option A: Embed in HTML file
- Option B: Create separate PDF
- Option C: Submit as separate folder

### Automated Method (5 minutes setup, 2 minutes run)

1. **Install requirements:**
```bash
pip install selenium
# Download ChromeDriver from chromedriver.chromium.org
```

2. **Run script:**
```bash
# Terminal 1: Start server
cd "cnjoint analysis"
python -m http.server 8080

# Terminal 2: Run script
cd "cnjoint analysis"
python take_screenshots.py
```

3. **Screenshots saved to:**
`cnjoint analysis/screenshots/` directory

---

## Key Features to Capture

### Visual Charts ⭐
- **Absolute $ chart:** Changed components in BLUE, unchanged in GREY
- **% difference chart:** Gains in GREEN, losses in RED
- **Horizontal alignment:** Charts side-by-side for comparison

### Budget Information ⭐
- **Baseline:** $64,000 (original)
- **Options:** $59,000 (after $5K reduction)
- **Components:** All 9 visible (including Managerial Training)

### User Interface ⭐
- **Progress tracking:** Progress bar and task counter
- **Selection feedback:** Green border on selected option
- **Mobile design:** Responsive layout for all devices

### Privacy & Anonymity ⭐
- **Anonymity notice:** Green box on welcome page
- **No personal info:** Emphasis on anonymous data
- **Educational purpose:** Clear explanation of study goals

---

## Quality Checklist

Before submitting screenshots to IRB, verify:

- [ ] All 9 screenshots captured
- [ ] Images are clear and high resolution (1200px+ width)
- [ ] Text is readable (not blurry or cut off)
- [ ] Charts and colors are visible
- [ ] Budget shows $59K (not $150K or other outdated amounts)
- [ ] Baseline totals $64,000
- [ ] All 9 components visible in charts
- [ ] All 9 assessment items shown
- [ ] File names are descriptive
- [ ] Format is PNG or high-quality JPG

---

## Inserting Screenshots

### Option A: Embed in HTML Appendix

1. Place images in `IRB_Materials/screenshots/` folder
2. Edit `IRB_Screenshots_Appendix.html`
3. Replace placeholder text with:
```html
<img src="screenshots/01_welcome_page.png" alt="Welcome Page">
```

### Option B: Create Separate PDF

1. Open Word or Google Docs
2. Insert screenshots with captions (from appendix descriptions)
3. Export as "IRB_Application_Screenshots.pdf"
4. Include with IRB submission

### Option C: Submit as Folder

1. Create folder: "IRB_Screenshots"
2. Add all 9 images with clear names
3. Submit with IRB application
4. Reference in main application

---

## Files in This Bundle

```
Gmail_Safe_Bundle_Oct2025/
├── IRB_Materials/
│   ├── IRB_Screenshots_Appendix.html     ✅ Updated
│   ├── IRB_Application_Updated_Text_Version.md
│   └── IRB_Application_Addendum_Assessment_Items.md
├── SCREENSHOT_INSTRUCTIONS.md             ✅ Detailed guide
└── README_SCREENSHOTS.md                  ✅ This file
```

---

## Why Screenshots Matter for IRB

### Help Reviewers Understand:

1. **What Students See**
   - Clear, professional interface
   - Educational value evident
   - Privacy protections visible

2. **How Data is Collected**
   - Anonymous design
   - No identifying information
   - Local storage only

3. **Educational Purpose**
   - Teaching tools (charts, visuals)
   - Assessment integration
   - Learning objectives clear

4. **User Experience**
   - Intuitive design
   - Clear instructions
   - Mobile accessibility

---

## Support

**For screenshot generation help:**

Dr. Christopher Castille  
Email: christopher.castille@nicholls.edu  
Phone: 985-449-7015

**For IRB questions:**

Nicholls State University IRB Office  
Email: irb@nicholls.edu  
Phone: (985) 448-4171

---

## Quick Reference

**Automated:**
```bash
python -m http.server 8080  # Terminal 1
python take_screenshots.py  # Terminal 2
```

**Manual:**
```bash
open HTML_Apps/student_survey.html
open HTML_Apps/instructor_dashboard.html
# Use Cmd+Shift+4 (Mac) or Win+Shift+S (Windows)
```

**Location:**
- Script: `cnjoint analysis/take_screenshots.py`
- Output: `cnjoint analysis/screenshots/`
- Appendix: `IRB_Materials/IRB_Screenshots_Appendix.html`
- Instructions: `SCREENSHOT_INSTRUCTIONS.md`

---

**Status:** ✅ Ready for Generation  
**Next Step:** Generate 9 screenshots using automated or manual method  
**Estimated Time:** 2-10 minutes depending on method

