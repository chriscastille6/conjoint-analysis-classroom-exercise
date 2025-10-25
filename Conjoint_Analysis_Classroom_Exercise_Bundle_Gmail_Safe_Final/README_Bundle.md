# Conjoint Analysis Classroom Exercise - Complete Bundle

## Overview
This bundle contains all materials for conducting the **Theory of Optimal Fringe Benefits Using Conjoint Analysis** classroom exercise for undergraduate Labor Economics students.

**Principal Investigator:** Dr. Martin Meder  
**Co-Investigator:** Dr. Christopher Castille  
**Department:** Business Administration and Computer Information Systems  
**College:** Al Danos College of Business Administration, Nicholls State University

---

## Bundle Contents

### 1. HTML_Apps/
Interactive web applications for the classroom exercise:

- **student_survey.html** - Student-facing survey application
  - 8 choice tasks with $64K baseline → $59K options (representing $5K cuts)
  - Color-coded changes (green = gains, red = losses)
  - Retention probability questions
  - Wait page and group work instructions
  - Final choice round
  - 9 assessment questions
  
- **instructor_dashboard.html** - Instructor-facing dashboard
  - Real-time student tracking
  - Aggregate preference analysis
  - Stated vs. revealed preferences comparison
  - Turnover cost calculations
  - Focus group management controls
  - Teaching notes for class discussion

### 2. IRB_Materials/
All IRB application documents:

- **IRB_Application_Updated_Text_Version.md** - Complete IRB application (text format)
  - Updated with current exercise flow
  - Reflects undergraduate student population
  - Includes all 9 assessment questions
  - Exemption basis: A, D, and 3
  - Requested exemption: (i) and (ii)
  
- **IRB_Application_Addendum_Assessment_Items.md** - Assessment items addendum
  - 5 new assessment questions with Moryl (2013) citation
  - Rationale for economic concepts and cross-teaching questions
  
- **IRB_Screenshots_Appendix.html** - Visual documentation
  - Screenshots and descriptions of the application flow

### 3. Documentation/
Supporting materials:

- **README_classroom.md** - Classroom implementation guide
  - Setup instructions
  - Exercise flow
  - Discussion questions
  
- **Slade_Microsoft_people_investment.txt** - Reference article
  - Microsoft case study on total rewards optimization

---

## Quick Start Guide

### For Instructors

1. **Open the HTML Apps**
   - Double-click `HTML_Apps/student_survey.html` to preview the student experience
   - Double-click `HTML_Apps/instructor_dashboard.html` to see the instructor view
   
2. **Review IRB Materials**
   - Read `IRB_Materials/IRB_Application_Updated_Text_Version.md` for complete protocol
   - Review assessment questions in the addendum
   
3. **Prepare for Class**
   - Read `Documentation/README_classroom.md` for implementation guidance
   - Plan discussion questions based on teaching notes in instructor dashboard

### Running the Exercise

**Option 1: Local Files (Simplest)**
- Students can open `student_survey.html` directly in their browser
- No server required
- Data stored locally in browser (anonymous)

**Option 2: Simple HTTP Server (Recommended for Class)**
```bash
# Navigate to the HTML_Apps directory
cd HTML_Apps

# Start a simple Python server
python3 -m http.server 8083

# Students navigate to: http://localhost:8083/student_survey.html
# Instructor navigates to: http://localhost:8083/instructor_dashboard.html
```

---

## Exercise Flow

1. **Introduction** (5 min)
   - Explain the exercise purpose and voluntary nature
   - Present the $64K baseline and $5K cut scenario
   
2. **Choice Tasks** (10 min)
   - Students complete 8 choice tasks
   - Each task shows changes from baseline (color-coded)
   
3. **Retention Questions** (5 min)
   - Students indicate probability of staying for 4 packages
   
4. **Wait & Group Work** (10 min)
   - Students wait for instructions
   - Form groups and design a new benefit package
   - Instructor enters group packages into system
   
5. **Final Choice Round** (5 min)
   - Students choose between baseline, preferred, and focus group packages
   - Answer final retention questions
   
6. **Assessment** (5 min)
   - Students complete 9 assessment questions
   
7. **Class Discussion** (15-20 min)
   - Instructor presents aggregate results
   - Discuss stated vs. revealed preferences
   - Analyze turnover cost implications
   - Connect to labor economics theory

---

## Key Features

### Student Experience
- **Clear Cost Constraints**: All options represent $59K total (down from $64K baseline)
- **Focused Descriptions**: Only shows changes from baseline
- **Color-Coded Trade-offs**: Green for gains, red for losses
- **Mobile-Ready**: Works on smartphones and tablets
- **Anonymous**: No identifying information collected

### Instructor Tools
- **Real-Time Tracking**: See student progress
- **Aggregate Analysis**: View class-wide preferences
- **Teaching Points**: 
  - Stated vs. revealed preferences
  - Turnover cost calculations (500 workers × $50K avg salary × 50% replacement cost × turnover rate)
  - Cost-benefit analysis of different packages
- **Focus Group Management**: Add student-designed packages
- **Discussion Prompts**: Built-in teaching notes

### Educational Goals
1. Understand how conjoint analysis can be used as an application of the theory of optimal fringe benefits
2. Quantify employee preferences and inform total rewards decisions
3. Connect theoretical labor economics concepts to practical HR applications
4. Demonstrate how employee preferences translate to business value through turnover cost analysis
5. Show how people analytics can inform HR decision-making

---

## Assessment Questions

The exercise includes 9 assessment questions (1-5 Likert scale):

1. How interesting did you find this exercise?
2. How useful was this exercise for understanding measuring employee preferences?
3. Would you recommend this process to employers?
4. This exercise helped me understand economic concepts.
5. This exercise helped me understand how labor economics is relevant to business applications.
6. The discussion on this exercise helped me understand economic concepts.
7. The discussion on this exercise helped me understand how labor economics is relevant to business applications.
8. Cross-teaching (the participation of a Management professor in this activity) helped me understand how labor economics is integrated into my business education.
9. Optional comments

Questions 4-8 are adapted from Moryl (2013) to assess the effectiveness of interdisciplinary teaching approaches.

---

## Technical Requirements

- **Web Browser**: Modern browser (Chrome, Firefox, Safari, Edge)
- **JavaScript**: Must be enabled
- **Screen Size**: Responsive design works on all devices
- **Internet**: Not required (files run locally)
- **Server** (optional): Python 3 for simple HTTP server

---

## IRB Exemption Details

**Basis of Request for Exemption:**
- ☑ A: Educational settings with normal educational practices
- ☑ D: Data collection with anonymous recording
- ☑ 3: Benign behavioral interventions with prospective agreement

**Requested Exemption:**
- ☑ (i) Educational tests (cognitive, diagnostic, aptitude, achievement)
- ☑ (ii) Survey procedures, interview procedures, or observation of public behavior

---

## Contact Information

**Principal Investigator:**  
Dr. Martin Meder  
Phone: 985-448-4237  
Department: Business Administration and Computer Information Systems  
Nicholls State University

**Co-Investigator:**  
Dr. Christopher Castille  
Phone: 985-449-7015  
Email: christopher.castille@nicholls.edu  
Department: Business Administration and Computer Information Systems  
Nicholls State University

---

## Version Information

**Bundle Version:** Final (October 2025)  
**Last Updated:** October 10, 2025  
**IRB Status:** Pending approval

---

## References

Moryl, R. (2013). T-shirts, moonshine, and autopsies: Using podcasts to engage undergraduate microeconomics students. *International Review of Economics Education, 13*(1), 67–74. https://doi.org/10.1016/j.iree.2013.02.001

Slade, L. A., Schwartz, C. R., & Schreiber, J. B. (2002). How Microsoft optimized its investment in people after the dot-com era. *Journal of Organizational Excellence, 21*(2), 43-52.

---

## License

This educational material is provided for academic use at Nicholls State University. Please contact the investigators for permission to adapt or use in other contexts.


