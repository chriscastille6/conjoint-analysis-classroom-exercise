# File Organization Guide for AI Agents

## 🎯 Current Active Files

### Primary Files (Use These)
- **`consolidated_survey/student_survey.html`** - Main survey file with all features
- **`consolidated_survey/Strategic_Rationale_Teaching_Note.md`** - Teaching guide
- **`consolidated_survey/README.md`** - Overview and instructions

### Secondary Files (Reference Only)
- **`consolidated_survey/Teaching_Notes_Conjoint_Analysis_Exercise.md`** - Original notes
- **`consolidated_survey/README_classroom.md`** - Setup instructions

## 📁 Directory Structure

```
consolidated_survey/
├── student_survey.html                    # ← MAIN FILE - Use this
├── Strategic_Rationale_Teaching_Note.md   # ← TEACHING GUIDE - Use this
├── README.md                              # ← OVERVIEW - Use this
├── Teaching_Notes_Conjoint_Analysis_Exercise.md  # Reference only
└── README_classroom.md                    # Reference only
```

## 🚫 Deprecated Files (Do Not Use)

These files are outdated versions or duplicates:
- `Gmail_Safe_Bundle_Oct2025/` - Old bundle version
- `Conjoint_Analysis_Classroom_Exercise_Bundle/` - Old bundle version
- `OSF_UPLOAD_PACKAGE/` - Upload package version
- Multiple other `student_survey.html` files in subdirectories

## ✅ Current Features in Main File

### Student Survey (`student_survey.html`)
- ✅ 8 choice tasks with tradeoff labels
- ✅ Probability sliders for retention assessment
- ✅ Interactive charts and visualizations
- ✅ Mobile-responsive design
- ✅ Real-time progress tracking
- ✅ Demographic collection
- ✅ Final assessment questions

### Teaching Guide (`Strategic_Rationale_Teaching_Note.md`)
- ✅ Detailed rationale for each profile type
- ✅ Specific option explanations for all 8 tasks
- ✅ Competitive priorities framework
- ✅ Teaching moments and discussion prompts
- ✅ Expected results and interpretations

## 🔄 Recent Changes

### Latest Updates
1. **Added task labels** - Each task now shows clear tradeoff description
2. **Added within-option explanations** - Each option explains its priorities and tradeoffs
3. **Integrated probability sliders** - Students assess retention probability for each option
4. **Enhanced teaching notes** - Specific explanations for each option combination
5. **Consolidated files** - Single source of truth for all features

### Task Labels Added
- Task 1: "Higher Salary vs Better Development"
- Task 2: "More Pay vs Work Flexibility"
- Task 3: "Career Growth vs Work-Life Balance"
- Task 4: "Good Management vs Remote Work"
- Task 5: "Competitive Pay vs Skill Development"
- Task 6: "Flexibility vs Mentorship"
- Task 7: "Financial Rewards vs Quality of Life"
- Task 8: "Maximum Training vs Balanced Package"

## 🎓 Teaching Strategy

### For Instructors
1. **Read**: `Strategic_Rationale_Teaching_Note.md` for complete teaching guidance
2. **Use**: `student_survey.html` for student interface
3. **Reference**: `README.md` for overview and features

### For Students
1. **Open**: `student_survey.html` in web browser
2. **Complete**: 8 choice tasks with probability assessments
3. **Submit**: Final demographic and assessment questions

## 🔧 Technical Details

### Survey Structure
- **Pages 1-3**: Demographics and baseline
- **Pages 4-11**: Choice tasks (8 tasks)
- **Page 12**: Final assessment and retention questions

### Data Collected
- Choice data for conjoint analysis
- Probability assessments for retention modeling
- Demographic information for segmentation
- Student feedback on exercise value

### File Dependencies
- **Single HTML file** - No external dependencies
- **Chart.js** - Embedded for visualizations
- **Pure JavaScript** - No server required
- **Local storage** - Saves progress automatically

## 🚀 Quick Start for Agents

### To Modify Survey
1. Edit `consolidated_survey/student_survey.html`
2. Test changes in browser
3. Update documentation if needed

### To Update Teaching Notes
1. Edit `consolidated_survey/Strategic_Rationale_Teaching_Note.md`
2. Ensure consistency with survey changes
3. Update README if needed

### To Add Features
1. Modify main survey file
2. Update teaching notes if applicable
3. Test thoroughly
4. Update documentation

## 📊 Expected Results

### Typical Student Preferences
- **Balanced packages**: 35-40% (highest retention ~78%)
- **Salary-first packages**: 25-30% (retention ~72%)
- **Development-heavy packages**: 20-25% (retention ~75%)
- **Flexibility packages**: 15-20% (retention ~70%)

### Key Insights
- Most students prefer balanced improvements over maximizing any single benefit
- Training and management quality matter more than expected
- Flexibility is valued but not at the expense of other benefits
- Stated preferences often overemphasize salary importance

---

*This guide helps AI agents understand the current file organization and avoid working with outdated versions.*
