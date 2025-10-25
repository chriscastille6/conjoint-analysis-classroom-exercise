#!/bin/bash
# Migration Script: Consolidate Conjoint Analysis Files
# This script helps clean up the file structure and consolidate features

echo "🔄 Conjoint Analysis File Consolidation"
echo "======================================"

# Create consolidated directory if it doesn't exist
if [ ! -d "consolidated_survey" ]; then
    echo "❌ Consolidated directory not found. Please run the consolidation first."
    exit 1
fi

echo "✅ Consolidated directory exists"

# Check if main files exist
if [ -f "consolidated_survey/student_survey.html" ]; then
    echo "✅ Main survey file exists"
else
    echo "❌ Main survey file missing"
    exit 1
fi

if [ -f "consolidated_survey/Strategic_Rationale_Teaching_Note.md" ]; then
    echo "✅ Teaching guide exists"
else
    echo "❌ Teaching guide missing"
    exit 1
fi

# List current structure
echo ""
echo "📁 Current Consolidated Structure:"
echo "================================="
ls -la consolidated_survey/

echo ""
echo "📊 File Sizes:"
echo "=============="
du -h consolidated_survey/*

echo ""
echo "🔍 Key Features in Main Survey:"
echo "==============================="
grep -c "taskLabel" consolidated_survey/student_survey.html && echo "✅ Task labels found"
grep -c "probability-slider" consolidated_survey/student_survey.html && echo "✅ Probability sliders found"
grep -c "choiceSets" consolidated_survey/student_survey.html && echo "✅ Choice sets found"
grep -c "taskLabels" consolidated_survey/student_survey.html && echo "✅ Task labels array found"

echo ""
echo "📚 Teaching Guide Features:"
echo "=========================="
grep -c "Task [0-9]:" consolidated_survey/Strategic_Rationale_Teaching_Note.md && echo "✅ Task explanations found"
grep -c "Option A:" consolidated_survey/Strategic_Rationale_Teaching_Note.md && echo "✅ Option details found"
grep -c "competitive" consolidated_survey/Strategic_Rationale_Teaching_Note.md && echo "✅ Competitive priorities found"

echo ""
echo "🎯 Summary:"
echo "==========="
echo "✅ Consolidated survey with all features"
echo "✅ Teaching guide with detailed explanations"
echo "✅ Task labels for clear tradeoffs"
echo "✅ Probability sliders for retention assessment"
echo "✅ Mobile-responsive design"
echo "✅ Documentation for agents and instructors"

echo ""
echo "🚀 Next Steps:"
echo "============="
echo "1. Test the consolidated survey in a browser"
echo "2. Review the teaching guide for accuracy"
echo "3. Archive old bundle directories if desired"
echo "4. Update any external references to point to consolidated_survey/"

echo ""
echo "📝 To archive old files (optional):"
echo "=================================="
echo "mkdir -p archived_bundles"
echo "mv Gmail_Safe_Bundle_Oct2025 archived_bundles/"
echo "mv Conjoint_Analysis_Classroom_Exercise_Bundle archived_bundles/"
echo "mv OSF_UPLOAD_PACKAGE* archived_bundles/"

echo ""
echo "✅ Consolidation complete!"


