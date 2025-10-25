# Acceptance Test Protocol - Conjoint Analysis Exercise

**Date:** October 13, 2025  
**Bundle:** Gmail_Safe_Bundle_Oct2025  
**Tester:** Pre-deployment verification  
**Browser:** Chrome, Firefox, Safari, or Edge (clean session)

---

## Pre-Test Setup

1. ✅ Close all browser windows
2. ✅ Open new private/incognito window
3. ✅ Clear cache and cookies (optional, but recommended)
4. ✅ Ensure JavaScript is enabled (default)
5. ✅ Check internet connection (for Chart.js CDN)

---

## Test 1: Student App - Baseline Page

**File:** `HTML_Apps/student_survey.html`

### 1.1 Load Page
- [ ] Page loads without errors
- [ ] No console errors (check Developer Tools, F12)
- [ ] Header displays correctly
- [ ] Styling loads properly (no unstyled content)

### 1.2 Baseline Chart
- [ ] Chart.js loads successfully
- [ ] Baseline rewards chart displays
- [ ] All 9 components visible:
  - Flexibility
  - Certifications
  - Tuition
  - PTO
  - Retirement
  - Health
  - Annual Raises
  - Base Salary
  - Managerial Training
- [ ] Chart shows dollar values on X-axis
- [ ] Component labels readable on Y-axis

### 1.3 Content Verification
- [ ] Welcome message displays
- [ ] Context box shows:
  - Current baseline: ~$64K
  - Challenge: $5K cut required
  - New budget: $59K
- [ ] Baseline package lists all components
- [ ] Instructions clear and complete
- [ ] "Start Survey" button visible and enabled

**Expected Results:**
- Chart should render within 2 seconds
- All text should be readable
- No JavaScript errors in console
- Baseline total should be $64,000

---

## Test 2: Student App - Choice Tasks

### 2.1 First Choice Task
- [ ] Click "Start Survey" button
- [ ] Page transitions to Task 1
- [ ] Progress bar shows 12.5% (Task 1 of 8)
- [ ] Both Option A and Option B display

### 2.2 Option Display
**Check Option A:**
- [ ] Shows only CHANGES from baseline
- [ ] Changed components listed with $ amounts
- [ ] Gain/loss indicators clear (green/red text)
- [ ] "Total Rewards (Absolute $)" chart displays
- [ ] "Change vs Baseline (% difference)" chart displays

**Check Option B:**
- [ ] Same structure as Option A
- [ ] Different values from Option A
- [ ] Both charts display correctly

### 2.3 Chart Alignment
- [ ] Option A and Option B charts sit at SAME horizontal level
- [ ] Charts don't shift when hovering
- [ ] Content areas are equalized in height
- [ ] Visual comparison easy

### 2.4 Chart Colors
**Absolute $ Chart:**
- [ ] Changed components are BLUE
- [ ] Unchanged components are GREY
- [ ] Colors clearly distinguishable

**% Difference Chart:**
- [ ] Positive changes are GREEN
- [ ] Negative changes are RED
- [ ] Zero change (baseline) components visible

### 2.5 Selection
- [ ] Click Option A
- [ ] Option A highlights with green border
- [ ] "Next Task" button becomes enabled
- [ ] Click Option B
- [ ] Option B highlights, Option A unhighlights
- [ ] Selection works smoothly

### 2.6 Progress Through Tasks
- [ ] Click "Next Task"
- [ ] Task 2 loads
- [ ] Progress bar updates to 25%
- [ ] Previous selection is saved (not displayed)
- [ ] Repeat for Tasks 2-8

**Expected Results:**
- All 8 tasks should load without errors
- Charts should render consistently
- Selection should be intuitive
- Progress should track correctly

---

## Test 3: Student App - Retention Questions

### 3.1 Navigation
- [ ] After Task 8, page automatically goes to retention questions
- [ ] Page title: "Your Preferred Package & Retention Questions"
- [ ] Four retention scenarios display

### 3.2 Sliders
**Baseline Package:**
- [ ] Slider starts at 50%
- [ ] Slider moves smoothly from 0-100%
- [ ] Value updates as slider moves
- [ ] Current value displays correctly

**Repeat for:**
- [ ] Preferred Package slider
- [ ] Training-Focused Package slider
- [ ] Manager-Focused Package slider

### 3.3 Content
- [ ] Package descriptions display
- [ ] Values shown are examples (not dynamic yet)
- [ ] "Continue" button visible
- [ ] Click "Continue" advances to wait page

**Expected Results:**
- All four sliders should work smoothly
- Values should update in real-time
- No lag or stuttering

---

## Test 4: Student App - Wait Page & Group Work

### 4.1 Wait Page
- [ ] Page displays "Please Wait" message
- [ ] Instructions clear
- [ ] Hourglass icon displays
- [ ] "Waiting for instructor..." text visible
- [ ] Hidden button (not shown initially)

### 4.2 Group Work Page
- [ ] Manually check page exists (not auto-navigated)
- [ ] Instructions for group work clear
- [ ] References $59K per-employee budget (not $150K)
- [ ] Discussion points listed
- [ ] "I'm Ready for Group Work" button visible

**Expected Results:**
- Wait page should prevent premature advancement
- Group work instructions should be clear
- Budget reference should be $59K

---

## Test 5: Student App - Assessment Questions

### 5.1 Navigation
- [ ] Navigate to assessment page (page 14)
- [ ] Title: "Assessment Questions"
- [ ] All 9 questions display

### 5.2 Question Content
**Verify all questions present:**
1. [ ] How interesting? (1-5 scale)
2. [ ] How useful for measuring preferences? (1-5 scale)
3. [ ] Would recommend to employers? (1-5 scale)
4. [ ] Helped understand economic concepts? (1-5 scale)
5. [ ] Helped understand labor economics relevance? (1-5 scale)
6. [ ] Discussion helped understand economic concepts? (1-5 scale)
7. [ ] Discussion helped understand labor economics relevance? (1-5 scale)
8. [ ] Cross-teaching helped understand integration? (1-5 scale)
9. [ ] Additional comments? (text area)

### 5.3 Functionality
- [ ] Radio buttons work for each question
- [ ] Only one selection per question
- [ ] Text area accepts input
- [ ] "Submit Assessment" button visible
- [ ] Cannot submit without answering all required questions

### 5.4 Submission
- [ ] Click "Submit Assessment"
- [ ] If incomplete, shows error message
- [ ] If complete, navigates to thank you page
- [ ] Thank you page displays properly

**Expected Results:**
- All 9 assessment items should be present
- Validation should work correctly
- Submission should complete successfully

---

## Test 6: Student App - Mobile Responsiveness

### 6.1 Resize Browser
- [ ] Resize to mobile size (375px width)
- [ ] Layout switches to single column
- [ ] Charts stack vertically
- [ ] Text remains readable
- [ ] Buttons fill width
- [ ] No horizontal scrolling

### 6.2 Tablet Size
- [ ] Resize to tablet size (768px width)
- [ ] Layout adjusts appropriately
- [ ] Charts display well
- [ ] Touch interactions work (if testing on device)

**Expected Results:**
- Responsive design should adapt smoothly
- No broken layouts
- All content accessible

---

## Test 7: Instructor Dashboard

**File:** `HTML_Apps/instructor_dashboard.html`

### 7.1 Load Page
- [ ] Page loads without errors
- [ ] Title: "Conjoint Analysis - Instructor Dashboard"
- [ ] Control buttons visible
- [ ] No console errors

### 7.2 Load Sample Data
- [ ] Click "Load Sample Data"
- [ ] Alert confirms data loaded
- [ ] Status updates: "✅ Data loaded"
- [ ] Results section becomes visible

### 7.3 Results Display
**Retention by Package Type:**
- [ ] Bar chart displays
- [ ] Four bars: Baseline, Preferred, Training, Manager
- [ ] Percentages visible
- [ ] Visual comparison clear

**Cost Allocation Analysis:**
- [ ] Table displays correctly
- [ ] Header: "$59K per employee budget, down from $64K"
- [ ] Four rows: Baseline, Preferred, Training-Focused, Manager-Focused
- [ ] All columns populated
- [ ] Preferred row highlighted in green

**Three-Panel Comparison:**
- [ ] Three charts side-by-side
- [ ] Left: Baseline (Absolute $ Values)
- [ ] Middle: Salary-First vs Baseline (% diff)
- [ ] Right: Flexibility/Lifestyle vs Baseline (% diff)
- [ ] All show 9 components (including Managerial Training)
- [ ] Baseline totals $64,000

### 7.4 Verify Baseline
**Components shown:**
- [ ] Flexibility: $1,500
- [ ] Certifications: $1,000
- [ ] Tuition: $1,500
- [ ] PTO: $2,500
- [ ] Retirement: $3,500
- [ ] Health: $5,000
- [ ] Annual Raises: $2,000
- [ ] Base Salary: $45,000
- [ ] Managerial Training: $2,000
- [ ] **Total: $64,000** ✅

### 7.5 Teaching Points
- [ ] Key Cost Trade-off Insights box displays
- [ ] References "$59K per-employee budget"
- [ ] Mentions "$5K cut from original $64K"
- [ ] ROI Winner shows $26M savings (not $23M)

### 7.6 Stated vs Revealed Preferences
- [ ] Section displays
- [ ] Table with predictions vs actuals
- [ ] Teaching points clear
- [ ] Turnover cost formula correct

### 7.7 Three-Way Comparison
- [ ] Final round analysis table
- [ ] Focus group packages shown
- [ ] Net savings calculated
- [ ] Insights clear

### 7.8 Modal
- [ ] Click "Show Results"
- [ ] Modal pops up
- [ ] Content displays correctly
- [ ] References $59K budget constraint
- [ ] Close button works

### 7.9 Focus Group Controls
- [ ] "Enable Group Work Phase" button works
- [ ] "Add Focus Group Bundle" button works
- [ ] "Start Final Choice Round" button works
- [ ] Alerts display appropriately

**Expected Results:**
- All charts should render correctly
- Baseline should total $64,000
- All dollar references should be $59K (not $150K)
- No console errors

---

## Test 8: Console Error Check

### 8.1 Student App
**Open Developer Tools (F12) → Console:**
- [ ] No errors on load
- [ ] Chart.js loads successfully
- [ ] Message: "Chart.js loaded successfully, version: 4.4.1"
- [ ] No 404 errors (favicon added)
- [ ] No JavaScript errors during interaction

### 8.2 Instructor Dashboard
**Open Developer Tools (F12) → Console:**
- [ ] No errors on load
- [ ] Chart.js loads successfully
- [ ] No errors when loading sample data
- [ ] No errors when rendering charts

**Expected Results:**
- Clean console with no red errors
- Only informational messages
- Chart.js version confirms CDN load

---

## Test 9: Cross-Browser Testing

### 9.1 Chrome
- [ ] Student app works
- [ ] Instructor dashboard works
- [ ] Charts render correctly
- [ ] No browser-specific issues

### 9.2 Firefox
- [ ] Student app works
- [ ] Instructor dashboard works
- [ ] Charts render correctly
- [ ] No browser-specific issues

### 9.3 Safari
- [ ] Student app works
- [ ] Instructor dashboard works
- [ ] Charts render correctly
- [ ] No browser-specific issues

### 9.4 Edge
- [ ] Student app works
- [ ] Instructor dashboard works
- [ ] Charts render correctly
- [ ] No browser-specific issues

**Expected Results:**
- Consistent behavior across all browsers
- No browser-specific workarounds needed

---

## Test 10: Offline Capability

### 10.1 Initial Load
- [ ] Load student app with internet connection
- [ ] Allow Chart.js to cache
- [ ] Disconnect internet
- [ ] Refresh page

### 10.2 Offline Test
- [ ] Page loads from cache
- [ ] Charts may not load (CDN dependency)
- [ ] Basic functionality still works
- [ ] Choice tasks still functional

**Expected Results:**
- Page should work offline for basic tasks
- Charts require internet (CDN dependency)
- Could add local Chart.js for full offline support

---

## Test 11: Performance Testing

### 11.1 Load Times
- [ ] Student app loads in < 3 seconds
- [ ] Charts render in < 2 seconds after page load
- [ ] Navigation between tasks is instant
- [ ] No noticeable lag or stuttering

### 11.2 Interaction
- [ ] Clicking options is responsive
- [ ] Sliders move smoothly
- [ ] Page transitions are smooth
- [ ] No freezing or hanging

**Expected Results:**
- Fast load times
- Smooth interactions
- No performance issues

---

## Acceptance Criteria

### All Tests Must Pass ✅

**Critical Issues (Must Fix):**
- Budget calculations incorrect
- Charts not displaying
- JavaScript errors
- Broken navigation
- Assessment questions missing

**Moderate Issues (Should Fix):**
- Slow loading
- Minor styling issues
- Inconsistent terminology
- Unclear instructions

**Minor Issues (Can Document):**
- Cosmetic improvements
- Enhancement suggestions
- Future feature ideas

---

## Test Results Summary

### Automated Verification
- ✅ Budget calculations: All 16 options = $59K
- ✅ Baseline total: $64,000
- ✅ Terminology: Consistent across files
- ✅ IRB documents: Synchronized

### Manual Testing Required
- [ ] Browser testing (student app)
- [ ] Browser testing (instructor dashboard)
- [ ] Mobile responsiveness
- [ ] Console error check
- [ ] Cross-browser compatibility

---

## Sign-Off

**Tester Name:** _________________________  
**Date:** _________________________  
**Result:** ☐ PASS - Ready for deployment  
           ☐ CONDITIONAL PASS - Minor issues documented  
           ☐ FAIL - Issues must be resolved  

**Notes:**
_____________________________________________________________
_____________________________________________________________
_____________________________________________________________

---

## Next Steps After Testing

### If All Tests Pass:
1. ✅ Mark bundle as "Approved for Classroom Use"
2. ✅ Deploy to instructor
3. ✅ Provide quick start guide
4. ✅ Schedule pre-class test session

### If Issues Found:
1. ❌ Document all issues with screenshots
2. ❌ Prioritize by severity
3. ❌ Fix critical and moderate issues
4. ❌ Retest after fixes
5. ❌ Update verification report

---

**Protocol Version:** 1.0  
**Last Updated:** October 13, 2025  
**Bundle:** Gmail_Safe_Bundle_Oct2025

