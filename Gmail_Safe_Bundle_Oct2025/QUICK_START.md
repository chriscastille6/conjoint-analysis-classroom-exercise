# Quick Start Guide - Conjoint Analysis Exercise

**Goal:** Get the exercise running in under 2 minutes.

## Method 1: Direct Browser Access (Easiest)

### For Students
1. Open `HTML_Apps/student_survey.html` in any web browser
2. Complete the exercise (30 minutes)

### For Instructors
1. Open `HTML_Apps/instructor_dashboard.html` in any web browser
2. Click "Load Sample Data" to see example results
3. Use controls to manage group work and final round

**That's it!** No setup required.

---

## Method 2: Local Web Server (Best for Class)

### Option A: Python (Mac/Linux/Windows with Python)

```bash
# Navigate to the bundle directory
cd Gmail_Safe_Bundle_Oct2025/HTML_Apps

# Start server (Python 3)
python -m http.server 8000

# Or Python 2
python -m SimpleHTTPServer 8000
```

Then share with students:
- **Student URL:** `http://localhost:8000/student_survey.html`
- **Instructor URL:** `http://localhost:8000/instructor_dashboard.html`

### Option B: Node.js (if you have it)

```bash
cd Gmail_Safe_Bundle_Oct2025/HTML_Apps
npx http-server -p 8000
```

### Option C: PHP (if you have it)

```bash
cd Gmail_Safe_Bundle_Oct2025/HTML_Apps
php -S localhost:8000
```

---

## Method 3: LMS Upload (Canvas/Blackboard/Moodle)

### Canvas
1. Go to your course → Files
2. Upload `student_survey.html`
3. Click the file → "Copy Link"
4. Share link with students

### Blackboard
1. Content → Build Content → File
2. Upload `student_survey.html`
3. Make available to students
4. Students click to open

### Moodle
1. Turn editing on
2. Add an activity or resource → File
3. Upload `student_survey.html`
4. Save and display

---

## During Class Exercise

### Phase 1: Individual Choices (15 minutes)
1. Students open `student_survey.html`
2. Read introduction and baseline package
3. Complete 8 choice tasks
4. Answer retention questions
5. Wait at wait page

### Phase 2: Group Work (10 minutes)
1. Instructor clicks "Enable Group Work Phase"
2. Break class into groups of 3-5
3. Groups design one class-friendly package
4. Instructor enters each group's package

### Phase 3: Final Round (5 minutes)
1. Instructor clicks "Start Final Choice Round"
2. Students see all packages
3. Students make final choice
4. Students complete 9 assessment questions

### Phase 4: Results Discussion (as needed)
1. Instructor opens `instructor_dashboard.html`
2. Shows class results
3. Discusses preference patterns
4. Explains turnover cost calculations
5. Connects to labor economics theory

---

## Sharing Options for Students

### Option 1: Same Room
- Instructor starts local server
- Students connect to instructor's computer IP
- Example: `http://192.168.1.100:8000/student_survey.html`

### Option 2: File Distribution
- Email the `student_survey.html` file
- Students download and open locally
- Works completely offline

### Option 3: Cloud Storage
- Upload to Google Drive / Dropbox / OneDrive
- Share the link
- Students download and open

### Option 4: Web Hosting
- Upload to any web hosting service
- Share the URL
- Most professional option

---

## Troubleshooting (2 minutes)

**Charts not showing?**
```
1. Check internet connection (for Chart.js CDN)
2. Refresh page (Ctrl+F5 or Cmd+Shift+R)
3. Try different browser
```

**Can't find IP address for local server?**
```bash
# Mac/Linux
ifconfig | grep "inet "

# Windows
ipconfig
```

**Students can't connect to local server?**
```
1. Check firewall isn't blocking port 8000
2. Make sure you're on same network
3. Use file distribution method instead
```

**Need to stop the server?**
```
Press Ctrl+C in the terminal
```

---

## Tips for Success

✅ **Test before class:** Open both files 5 minutes before class  
✅ **Backup plan:** Have files ready for email if server fails  
✅ **Mobile works:** Students can use phones/tablets if needed  
✅ **No login:** Completely anonymous, no accounts required  
✅ **Offline capable:** Works without internet after initial load

---

## What Students Need to Know

Share this with your class:

> **Instructions for Students:**
> 
> 1. Open the student survey file/link
> 2. You'll see 8 pairs of job scenarios
> 3. Choose your preferred option each time
> 4. Answer retention questions honestly
> 5. Participate in group work when prompted
> 6. Complete the final assessment
> 
> **Time:** 30 minutes  
> **Device:** Any - computer, tablet, or phone  
> **Privacy:** Completely anonymous
> 
> **Questions?** Wait for instructions from Dr. Meder

---

## After the Exercise

1. Save instructor dashboard results (screenshot or print)
2. Discuss key findings with class
3. Connect to labor economics concepts
4. Optional: Collect feedback from students

---

**Need more details?** See `README_Bundle.md` or `Setup_Instructions.txt`

**Ready to go!** Open `HTML_Apps/student_survey.html` right now to test it.

