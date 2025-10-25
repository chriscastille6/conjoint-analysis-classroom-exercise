# Screenshot Generation Instructions for IRB Submission

**Purpose:** Generate actual screenshots for IRB Application Appendix E

**Last Updated:** October 13, 2025  
**Bundle:** Gmail_Safe_Bundle_Oct2025

---

## Method 1: Automated (Recommended)

### Requirements
- Python 3.7+
- Selenium library (`pip install selenium`)
- Chrome browser
- ChromeDriver (matching your Chrome version)

### Steps

1. **Install Selenium** (if not already installed):
```bash
pip install selenium
```

2. **Download ChromeDriver** (if not already installed):
- Visit: https://chromedriver.chromium.org/downloads
- Download version matching your Chrome browser
- Place in PATH or same directory as script

3. **Start Local Server**:
```bash
cd "/Users/ccastille/Documents/GitHub/Website/cnjoint analysis"
python -m http.server 8080
```

4. **Run Screenshot Script** (in new terminal):
```bash
cd "/Users/ccastille/Documents/GitHub/Website/cnjoint analysis"
python take_screenshots.py
```

5. **Screenshots Generated**:
- Location: `cnjoint analysis/screenshots/`
- Files:
  - `01_welcome_page.png`
  - `02_anonymity_notice.png`
  - `03_baseline_package.png`
  - `04_choice_task_example.png`
  - `05_retention_questions.png`
  - `06_assessment_questions.png`
  - `07_thank_you_page.png`
  - `08_instructor_dashboard.png`
  - `09_instructor_dashboard_with_data.png`

---

## Method 2: Manual (Easier, No Setup)

### Student App Screenshots

1. **Open Application**:
```bash
# Navigate to HTML_Apps directory
cd "Gmail_Safe_Bundle_Oct2025/HTML_Apps"

# Open student_survey.html in browser
# Mac: open student_survey.html
# Windows: start student_survey.html
# Linux: xdg-open student_survey.html
```

2. **Take Screenshots**:

**Screenshot 1: Welcome Page**
- Open `student_survey.html`
- Capture full page showing:
  - Welcome message
  - Privacy/anonymity notice (green box)
  - Context box with $64K baseline → $59K scenario
  - Baseline package details
  - "Start Survey" button

**Screenshot 2: Baseline Package with Chart**
- Scroll to show:
  - Baseline rewards chart (9 components)
  - Total compensation: $64,000
  - Components clearly labeled

**Screenshot 3: Choice Task Example**
- Click "Start Survey"
- Capture Task 1 showing:
  - Progress bar (12.5%)
  - Both Option A and Option B
  - Visual charts for both options:
    - Total Rewards (Absolute $) chart
    - Change vs Baseline (% difference) chart
  - Charts aligned horizontally
  - Changed components in BLUE, unchanged in GREY (absolute chart)
  - Gains in GREEN, losses in RED (% difference chart)

**Screenshot 4: Retention Questions**
- Complete all 8 choice tasks (click any option, then "Next Task")
- Capture retention questions page showing:
  - Four retention scenarios
  - Sliders (0-100%)
  - Package descriptions

**Screenshot 5: Wait Page**
- Click "Continue" after retention questions
- Capture wait page showing:
  - "Please Wait" message
  - Hourglass icon
  - Instructions text

**Screenshot 6: Assessment Questions**
- Navigate to assessment (page 14 in HTML)
- Capture showing:
  - All 9 assessment items
  - Radio button options (1-5 scale)
  - Optional comments field

**Screenshot 7: Thank You Page**
- Complete and submit assessment
- Capture thank you page showing:
  - Completion confirmation
  - Next steps information
  - Key insight box

### Instructor Dashboard Screenshots

3. **Open Dashboard**:
```bash
# Open instructor_dashboard.html in browser
open instructor_dashboard.html  # Mac
start instructor_dashboard.html  # Windows
```

**Screenshot 8: Dashboard - Initial View**
- Capture showing:
  - Title: "Conjoint Analysis - Instructor Dashboard"
  - Control buttons
  - Status message
  - Empty state (before loading data)

**Screenshot 9: Dashboard - With Sample Data**
- Click "Load Sample Data"
- Scroll to capture:
  - Retention by Package Type chart
  - Cost Allocation Analysis table ($59K budget reference)
  - Three-panel comparison charts (9 components including Managerial Training)
  - Baseline chart totaling $64,000
  - Key insights boxes

---

## Screenshot Tool Shortcuts

### Mac
- **Full Screen:** Cmd + Shift + 3
- **Selection:** Cmd + Shift + 4
- **Window:** Cmd + Shift + 4, then Space, then click window
- **Screenshot to clipboard:** Add Ctrl to any above

### Windows
- **Snipping Tool:** Win + Shift + S
- **Full Screen:** PrtScn (Print Screen)
- **Active Window:** Alt + PrtScn

### Linux
- **GNOME:** Shift + PrtScn (area selection)
- **KDE:** Spectacle (install if needed)

---

## Image Requirements for IRB

### File Format
- **Preferred:** PNG (lossless)
- **Acceptable:** JPG/JPEG (high quality, 90%+)
- **Not Recommended:** GIF, BMP

### Image Size
- **Width:** 1200px minimum (for clarity)
- **Height:** As needed (maintain aspect ratio)
- **File Size:** Keep under 2MB per image

### Image Quality
- **Resolution:** 72-96 DPI (screen resolution)
- **Clarity:** All text must be readable
- **Completeness:** Capture full page or relevant section

---

## Inserting Screenshots into IRB Appendix

### Option A: Embed in HTML
1. Place images in `IRB_Materials/screenshots/` folder
2. Update `IRB_Screenshots_Appendix.html`:
```html
<div class="screenshot">
    <h3>Figure 1: Welcome Page</h3>
    <p><strong>Description:</strong> ...</p>
    <img src="screenshots/01_welcome_page.png" alt="Welcome Page Screenshot">
</div>
```

### Option B: Separate PDF Document
1. Create new document (Word, Google Docs, etc.)
2. Insert screenshots with captions
3. Export as PDF: "IRB_Application_Screenshots.pdf"
4. Include with IRB submission

### Option C: Direct Submission
1. Save all screenshots to folder
2. Name clearly: `Fig1_WelcomePage.png`, etc.
3. Submit folder with IRB application
4. Reference in application: "See attached screenshots folder"

---

## Verification Checklist

Before submitting screenshots, verify:

- [ ] All 9 screenshots captured
- [ ] Images are clear and readable
- [ ] Text is not blurry or cut off
- [ ] Charts and visuals are visible
- [ ] Color coding is apparent (BLUE/GREY, GREEN/RED)
- [ ] Budget references show $59K (not $150K or outdated amounts)
- [ ] Baseline shows $64,000 total
- [ ] All 9 assessment items visible
- [ ] Mobile responsiveness shown (if applicable)
- [ ] File names are descriptive
- [ ] Images are properly formatted (PNG or high-quality JPG)

---

## Troubleshooting

### Automated Script Issues

**Error: "selenium not found"**
```bash
pip install selenium
```

**Error: "chromedriver not found"**
- Download from: https://chromedriver.chromium.org/downloads
- Place in PATH or same directory as script

**Error: "Connection refused" on localhost:8080**
- Make sure local server is running: `python -m http.server 8080`
- Check port 8080 is not in use by another app

**Error: "Element not found"**
- HTML structure may have changed
- Use manual method instead

### Manual Screenshot Issues

**Charts not displaying**
- Ensure internet connection (for Chart.js CDN)
- Refresh page (Ctrl+F5 / Cmd+Shift+R)
- Try different browser

**Images too large**
- Use image editing tool to resize
- Maintain aspect ratio
- Keep width around 1200px

**Text not readable**
- Capture at higher resolution
- Use browser zoom (Ctrl+Plus / Cmd+Plus)
- Save as PNG instead of JPG

---

## Contact for Help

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

**Automated:**
```bash
# Terminal 1
cd "cnjoint analysis"
python -m http.server 8080

# Terminal 2
cd "cnjoint analysis"
python take_screenshots.py
```

**Manual:**
```bash
cd "Gmail_Safe_Bundle_Oct2025/HTML_Apps"
open student_survey.html
open instructor_dashboard.html
# Take screenshots with system tool
```

---

**Last Updated:** October 13, 2025  
**Bundle Version:** Gmail_Safe_Bundle_Oct2025  
**For:** IRB Application Appendix E

