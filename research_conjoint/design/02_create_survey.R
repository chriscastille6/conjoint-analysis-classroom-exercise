# Survey Generation from Design Matrices
# Converts design matrices into HTML survey templates

library(tidyverse)
library(yaml)
library(jsonlite)

# Load design utilities
source("design/design_utils.R")

# Load configuration
config <- load_config("config")
study_config <- config$study
attributes_config <- config$attributes

cat("Generating HTML survey from design matrices...\n")

# Load design results
design_dir <- "design"
if (!file.exists(file.path(design_dir, "choice_sets.json"))) {
  stop("Choice sets not found. Please run 01_generate_design.R first.")
}

choice_sets <- jsonlite::fromJSON(file.path(design_dir, "choice_sets.json"))
design_summary <- jsonlite::fromJSON(file.path(design_dir, "design_summary.json"))

cat("Loaded", length(choice_sets), "choice sets\n")

# Create HTML survey template
create_survey_html <- function(choice_sets, attributes_config, study_config) {
  
  # Extract regular choice sets (exclude holdout and attention checks)
  regular_sets <- choice_sets[!grepl("holdout_|attention_", names(choice_sets))]
  holdout_sets <- choice_sets[grepl("holdout_", names(choice_sets))]
  attention_sets <- choice_sets[grepl("attention_", names(choice_sets))]
  
  # Create JavaScript data structure
  js_choice_sets <- list()
  js_holdout_sets <- list()
  js_attention_sets <- list()
  
  # Process regular choice sets
  for (set_name in names(regular_sets)) {
    set_data <- regular_sets[[set_name]]
    js_set <- list()
    
    for (alt_name in names(set_data$alternatives)) {
      alt_data <- set_data$alternatives[[alt_name]]
      js_alt <- list()
      
      for (attr_name in names(alt_data)) {
        js_alt[[attr_name]] <- alt_data[[attr_name]]$value
      }
      
      js_set[[alt_name]] <- js_alt
    }
    
    js_choice_sets[[set_name]] <- js_set
  }
  
  # Process holdout sets
  for (set_name in names(holdout_sets)) {
    set_data <- holdout_sets[[set_name]]
    js_set <- list()
    
    for (alt_name in names(set_data$alternatives)) {
      alt_data <- set_data$alternatives[[alt_name]]
      js_alt <- list()
      
      for (attr_name in names(alt_data)) {
        js_alt[[attr_name]] <- alt_data[[attr_name]]$value
      }
      
      js_set[[alt_name]] <- js_alt
    }
    
    js_holdout_sets[[set_name]] <- js_set
  }
  
  # Process attention check sets
  for (set_name in names(attention_sets)) {
    set_data <- attention_sets[[set_name]]
    js_set <- list()
    
    for (alt_name in names(set_data$alternatives)) {
      alt_data <- set_data$alternatives[[alt_name]]
      js_alt <- list()
      
      for (attr_name in names(alt_data)) {
        js_alt[[attr_name]] <- alt_data[[attr_name]]$value
      }
      
      js_set[[alt_name]] <- js_alt
    }
    
    js_attention_sets[[set_name]] <- js_set
  }
  
  # Create HTML template
  html_template <- sprintf('
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Research-Grade Conjoint Analysis Survey</title>
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }
        
        body {
            font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif;
            line-height: 1.6;
            color: #333;
            background-color: #f8f9fa;
        }
        
        .container {
            max-width: 1200px;
            margin: 0 auto;
            padding: 20px;
        }
        
        .header {
            background: linear-gradient(135deg, #667eea 0%%, #764ba2 100%%);
            color: white;
            padding: 40px 20px;
            text-align: center;
            border-radius: 12px;
            margin-bottom: 30px;
            box-shadow: 0 8px 32px rgba(0,0,0,0.1);
        }
        
        .header h1 {
            font-size: 2.5rem;
            margin-bottom: 10px;
            font-weight: 700;
        }
        
        .header p {
            font-size: 1.2rem;
            opacity: 0.9;
        }
        
        .progress-bar {
            background-color: #e9ecef;
            border-radius: 10px;
            height: 20px;
            margin-bottom: 30px;
            overflow: hidden;
        }
        
        .progress-fill {
            background: linear-gradient(90deg, #28a745, #20c997);
            height: 100%%;
            width: 0%%;
            transition: width 0.3s ease;
            border-radius: 10px;
        }
        
        .progress-text {
            text-align: center;
            margin-top: 10px;
            font-weight: 600;
            color: #495057;
        }
        
        .task-container {
            background: white;
            border-radius: 12px;
            padding: 30px;
            margin-bottom: 30px;
            box-shadow: 0 4px 20px rgba(0,0,0,0.08);
            border: 1px solid #e9ecef;
        }
        
        .task-header {
            text-align: center;
            margin-bottom: 30px;
            padding-bottom: 20px;
            border-bottom: 2px solid #f8f9fa;
        }
        
        .task-title {
            font-size: 1.8rem;
            color: #495057;
            margin-bottom: 10px;
        }
        
        .task-instruction {
            font-size: 1.1rem;
            color: #6c757d;
            max-width: 600px;
            margin: 0 auto;
        }
        
        .choice-container {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 30px;
            margin: 30px 0;
        }
        
        .alternative {
            border: 2px solid #dee2e6;
            border-radius: 12px;
            padding: 25px;
            cursor: pointer;
            transition: all 0.3s ease;
            background: white;
            position: relative;
        }
        
        .alternative:hover {
            border-color: #007bff;
            box-shadow: 0 8px 25px rgba(0,123,255,0.15);
            transform: translateY(-2px);
        }
        
        .alternative.selected {
            border-color: #007bff;
            background: linear-gradient(135deg, #e3f2fd 0%%, #f3e5f5 100%%);
            box-shadow: 0 8px 25px rgba(0,123,255,0.2);
        }
        
        .alternative input[type="radio"] {
            position: absolute;
            top: 15px;
            right: 15px;
            transform: scale(1.5);
        }
        
        .alternative-header {
            font-size: 1.3rem;
            font-weight: 700;
            color: #007bff;
            text-align: center;
            margin-bottom: 20px;
            padding-bottom: 15px;
            border-bottom: 2px solid #e9ecef;
        }
        
        .attribute {
            margin: 15px 0;
            padding: 15px;
            border-radius: 8px;
            background: #f8f9fa;
            border-left: 4px solid #6c757d;
        }
        
        .attribute-label {
            font-weight: 600;
            color: #495057;
            margin-bottom: 5px;
            font-size: 0.95rem;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }
        
        .attribute-value {
            font-size: 1.1rem;
            color: #212529;
            font-weight: 500;
        }
        
        .attribute.increase {
            background: linear-gradient(135deg, #d4edda 0%%, #c3e6cb 100%%);
            border-left-color: #28a745;
        }
        
        .attribute.decrease {
            background: linear-gradient(135deg, #f8d7da 0%%, #f5c6cb 100%%);
            border-left-color: #dc3545;
        }
        
        .attribute.neutral {
            background: linear-gradient(135deg, #e2e3e5 0%%, #d6d8db 100%%);
            border-left-color: #6c757d;
        }
        
        .button-container {
            text-align: center;
            margin-top: 40px;
        }
        
        .btn {
            background: linear-gradient(135deg, #007bff 0%%, #0056b3 100%%);
            color: white;
            border: none;
            padding: 15px 40px;
            font-size: 1.1rem;
            font-weight: 600;
            border-radius: 8px;
            cursor: pointer;
            transition: all 0.3s ease;
            box-shadow: 0 4px 15px rgba(0,123,255,0.3);
        }
        
        .btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 20px rgba(0,123,255,0.4);
        }
        
        .btn:disabled {
            background: #6c757d;
            cursor: not-allowed;
            transform: none;
            box-shadow: none;
        }
        
        .demographics-container {
            background: white;
            border-radius: 12px;
            padding: 30px;
            margin-bottom: 30px;
            box-shadow: 0 4px 20px rgba(0,0,0,0.08);
        }
        
        .form-group {
            margin-bottom: 25px;
        }
        
        .form-label {
            display: block;
            font-weight: 600;
            margin-bottom: 8px;
            color: #495057;
        }
        
        .form-control {
            width: 100%%;
            padding: 12px 15px;
            border: 2px solid #e9ecef;
            border-radius: 8px;
            font-size: 1rem;
            transition: border-color 0.3s ease;
        }
        
        .form-control:focus {
            outline: none;
            border-color: #007bff;
            box-shadow: 0 0 0 3px rgba(0,123,255,0.1);
        }
        
        .completion-message {
            text-align: center;
            padding: 40px;
            background: linear-gradient(135deg, #28a745 0%%, #20c997 100%%);
            color: white;
            border-radius: 12px;
            margin-top: 30px;
        }
        
        .completion-message h2 {
            font-size: 2rem;
            margin-bottom: 15px;
        }
        
        .completion-message p {
            font-size: 1.1rem;
            margin-bottom: 20px;
        }
        
        .download-btn {
            background: white;
            color: #28a745;
            border: 2px solid white;
            padding: 12px 30px;
            font-size: 1rem;
            font-weight: 600;
            border-radius: 8px;
            cursor: pointer;
            transition: all 0.3s ease;
        }
        
        .download-btn:hover {
            background: transparent;
            color: white;
        }
        
        @media (max-width: 768px) {
            .choice-container {
                grid-template-columns: 1fr;
                gap: 20px;
            }
            
            .header h1 {
                font-size: 2rem;
            }
            
            .container {
                padding: 10px;
            }
        }
        
        .hidden {
            display: none;
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <h1>Employee Preferences Research</h1>
            <p>Conjoint Analysis Survey - Research Study</p>
        </div>
        
        <div class="progress-bar">
            <div class="progress-fill" id="progressFill"></div>
        </div>
        <div class="progress-text" id="progressText">Task 1 of %d</div>
        
        <!-- Demographics Section -->
        <div class="demographics-container" id="demographicsSection">
            <h2 style="text-align: center; margin-bottom: 30px; color: #495057;">Demographics</h2>
            <p style="text-align: center; margin-bottom: 30px; color: #6c757d;">
                Please provide some basic information about yourself. This information will be kept confidential.
            </p>
            
            <div class="form-group">
                <label class="form-label" for="age">Age</label>
                <input type="number" class="form-control" id="age" min="18" max="100" required>
            </div>
            
            <div class="form-group">
                <label class="form-label" for="gender">Gender</label>
                <select class="form-control" id="gender" required>
                    <option value="">Select...</option>
                    <option value="male">Male</option>
                    <option value="female">Female</option>
                    <option value="non-binary">Non-binary</option>
                    <option value="prefer-not-to-say">Prefer not to say</option>
                </select>
            </div>
            
            <div class="form-group">
                <label class="form-label" for="education">Education Level</label>
                <select class="form-control" id="education" required>
                    <option value="">Select...</option>
                    <option value="high-school">High School</option>
                    <option value="some-college">Some College</option>
                    <option value="bachelors">Bachelor\'s Degree</option>
                    <option value="masters">Master\'s Degree</option>
                    <option value="phd">PhD/Doctorate</option>
                </select>
            </div>
            
            <div class="form-group">
                <label class="form-label" for="work-experience">Years of Work Experience</label>
                <select class="form-control" id="workExperience" required>
                    <option value="">Select...</option>
                    <option value="0-2">0-2 years</option>
                    <option value="3-5">3-5 years</option>
                    <option value="6-10">6-10 years</option>
                    <option value="11-15">11-15 years</option>
                    <option value="16-20">16-20 years</option>
                    <option value="20+">20+ years</option>
                </select>
            </div>
            
            <div class="button-container">
                <button class="btn" onclick="startSurvey()">Start Survey</button>
            </div>
        </div>
        
        <!-- Choice Tasks -->
        <div id="choiceTasksSection" class="hidden">
            <!-- Choice tasks will be dynamically generated here -->
        </div>
        
        <!-- Completion Message -->
        <div class="completion-message hidden" id="completionMessage">
            <h2>Thank You!</h2>
            <p>You have completed the conjoint analysis survey.</p>
            <p>Your responses have been recorded and will be used for research purposes.</p>
            <button class="download-btn" onclick="downloadData()">Download Response Data</button>
        </div>
    </div>

    <script>
        // Configuration
        const CONFIG = {
            studyName: "%s",
            totalTasks: %d,
            randomizeOrder: %s
        };
        
        // Choice sets data
        const CHOICE_SETS = %s;
        const HOLDOUT_SETS = %s;
        const ATTENTION_SETS = %s;
        
        // Survey state
        let currentTask = 0;
        let responses = [];
        let demographics = {};
        let startTime = null;
        
        // Initialize survey
        function initSurvey() {
            // Set up progress tracking
            updateProgress();
            
            // Randomize task order if configured
            if (CONFIG.randomizeOrder) {
                shuffleArray(Object.keys(CHOICE_SETS));
            }
        }
        
        // Start survey after demographics
        function startSurvey() {
            // Collect demographics
            demographics = {
                age: document.getElementById("age").value,
                gender: document.getElementById("gender").value,
                education: document.getElementById("education").value,
                workExperience: document.getElementById("workExperience").value,
                startTime: new Date().toISOString()
            };
            
            // Validate demographics
            if (!demographics.age || !demographics.gender || !demographics.education || !demographics.workExperience) {
                alert("Please complete all demographic fields.");
                return;
            }
            
            // Hide demographics, show choice tasks
            document.getElementById("demographicsSection").classList.add("hidden");
            document.getElementById("choiceTasksSection").classList.remove("hidden");
            
            startTime = Date.now();
            showNextTask();
        }
        
        // Show next task
        function showNextTask() {
            const taskKeys = Object.keys(CHOICE_SETS);
            
            if (currentTask >= taskKeys.length) {
                showCompletionMessage();
                return;
            }
            
            const taskKey = taskKeys[currentTask];
            const taskData = CHOICE_SETS[taskKey];
            
            // Generate task HTML
            const taskHTML = generateTaskHTML(currentTask + 1, taskData);
            
            // Update progress
            updateProgress();
            
            // Show task
            document.getElementById("choiceTasksSection").innerHTML = taskHTML;
            
            // Set up event listeners
            setupTaskEventListeners(taskKey);
        }
        
        // Generate task HTML
        function generateTaskHTML(taskNumber, taskData) {
            const alternatives = Object.values(taskData.alternatives);
            
            let html = `
                <div class="task-container">
                    <div class="task-header">
                        <div class="task-title">Task ${taskNumber}</div>
                        <div class="task-instruction">
                            Please choose the job package you would prefer. Consider all attributes carefully.
                        </div>
                    </div>
                    <div class="choice-container">
            `;
            
            // Generate alternatives
            alternatives.forEach((alt, index) => {
                const altLabel = String.fromCharCode(65 + index); // A, B, C, etc.
                html += generateAlternativeHTML(altLabel, alt, index);
            });
            
            html += `
                    </div>
                    <div class="button-container">
                        <button class="btn" id="nextBtn" onclick="submitTask()" disabled>Continue</button>
                    </div>
                </div>
            `;
            
            return html;
        }
        
        // Generate alternative HTML
        function generateAlternativeHTML(altLabel, altData, index) {
            let html = `
                <div class="alternative" onclick="selectAlternative(${index})">
                    <input type="radio" name="choice" value="${index}" id="alt_${index}">
                    <div class="alternative-header">Option ${altLabel}</div>
            `;
            
            // Generate attributes
            Object.entries(altData).forEach(([attrName, attrValue]) => {
                const attrClass = getAttributeClass(attrName, attrValue);
                const displayValue = formatAttributeValue(attrName, attrValue);
                
                html += `
                    <div class="attribute ${attrClass}">
                        <div class="attribute-label">${formatAttributeLabel(attrName)}</div>
                        <div class="attribute-value">${displayValue}</div>
                    </div>
                `;
            });
            
            html += `
                </div>
            `;
            
            return html;
        }
        
        // Get attribute CSS class
        function getAttributeClass(attrName, attrValue) {
            // This is a simplified version - in practice, you would compare to baseline
            return "neutral";
        }
        
        // Format attribute label
        function formatAttributeLabel(attrName) {
            const labels = {
                "salary": "Base Salary",
                "training": "Training Budget", 
                "manager": "Manager Quality",
                "flexibility": "Work Flexibility"
            };
            return labels[attrName] || attrName;
        }
        
        // Format attribute value
        function formatAttributeValue(attrName, attrValue) {
            if (attrName === "salary") {
                return `$${attrValue},000 per year`;
            } else if (attrName === "training") {
                return attrValue === 0 ? "No training budget" : `$${attrValue},000 training budget`;
            } else if (attrName === "manager") {
                return attrValue === "good" ? "Good manager (high-quality support)" : "Average manager (standard support)";
            } else if (attrName === "flexibility") {
                const labels = {
                    "onsite": "Onsite (5 days per week)",
                    "hybrid": "Hybrid (3 days per week)", 
                    "remote": "Remote (work from home)"
                };
                return labels[attrValue] || attrValue;
            }
            return attrValue;
        }
        
        // Setup task event listeners
        function setupTaskEventListeners(taskKey) {
            // Alternative selection
            document.querySelectorAll(".alternative").forEach((alt, index) => {
                alt.addEventListener("click", () => selectAlternative(index));
            });
        }
        
        // Select alternative
        function selectAlternative(index) {
            // Clear previous selection
            document.querySelectorAll(".alternative").forEach(alt => {
                alt.classList.remove("selected");
            });
            
            // Select current alternative
            document.querySelectorAll(".alternative")[index].classList.add("selected");
            document.getElementById(`alt_${index}`).checked = true;
            
            // Enable next button
            document.getElementById("nextBtn").disabled = false;
        }
        
        // Submit task
        function submitTask() {
            const selectedRadio = document.querySelector("input[name=\'choice\']:checked");
            if (!selectedRadio) {
                alert("Please select an option before continuing.");
                return;
            }
            
            const selectedIndex = parseInt(selectedRadio.value);
            const taskKeys = Object.keys(CHOICE_SETS);
            const taskKey = taskKeys[currentTask];
            const taskData = CHOICE_SETS[taskKey];
            
            // Record response
            const response = {
                taskId: taskKey,
                taskNumber: currentTask + 1,
                selectedAlternative: selectedIndex,
                selectedOption: String.fromCharCode(65 + selectedIndex),
                responseTime: Date.now() - startTime,
                timestamp: new Date().toISOString()
            };
            
            responses.push(response);
            currentTask++;
            
            // Show next task
            setTimeout(() => {
                showNextTask();
            }, 500);
        }
        
        // Update progress
        function updateProgress() {
            const progress = (currentTask / CONFIG.totalTasks) * 100;
            document.getElementById("progressFill").style.width = progress + "%%";
            document.getElementById("progressText").textContent = 
                `Task ${currentTask + 1} of ${CONFIG.totalTasks}`;
        }
        
        // Show completion message
        function showCompletionMessage() {
            document.getElementById("choiceTasksSection").classList.add("hidden");
            document.getElementById("completionMessage").classList.remove("hidden");
            
            // Update progress to 100%%
            document.getElementById("progressFill").style.width = "100%%";
            document.getElementById("progressText").textContent = "Complete!";
        }
        
        // Download data
        function downloadData() {
            const surveyData = {
                studyName: CONFIG.studyName,
                demographics: demographics,
                responses: responses,
                completionTime: new Date().toISOString(),
                totalTime: Date.now() - startTime
            };
            
            const dataStr = JSON.stringify(surveyData, null, 2);
            const dataBlob = new Blob([dataStr], {type: "application/json"});
            
            const link = document.createElement("a");
            link.href = URL.createObjectURL(dataBlob);
            link.download = `conjoint_survey_response_${Date.now()}.json`;
            link.click();
        }
        
        // Utility functions
        function shuffleArray(array) {
            for (let i = array.length - 1; i > 0; i--) {
                const j = Math.floor(Math.random() * (i + 1));
                [array[i], array[j]] = [array[j], array[i]];
            }
        }
        
        // Initialize survey when page loads
        document.addEventListener("DOMContentLoaded", function() {
            initSurvey();
        });
    </script>
</body>
</html>',
    study_config$study$name,
    length(regular_sets),
    tolower(study_config$design$randomize_task_order),
    jsonlite::toJSON(js_choice_sets, auto_unbox = TRUE),
    jsonlite::toJSON(js_holdout_sets, auto_unbox = TRUE),
    jsonlite::toJSON(js_attention_sets, auto_unbox = TRUE)
  )
  
  return(html_template)
}

# Generate HTML survey
survey_html <- create_survey_html(choice_sets, attributes_config, study_config)

# Save survey HTML
survey_dir <- "survey"
if (!dir.exists(survey_dir)) dir.create(survey_dir, recursive = TRUE)

writeLines(survey_html, file.path(survey_dir, "conjoint_survey.html"))

# Create survey metadata
survey_metadata <- list(
  study_name = study_config$study$name,
  version = study_config$study$version,
  generated_date = Sys.time(),
  total_tasks = length(choice_sets),
  regular_tasks = sum(!grepl("holdout_|attention_", names(choice_sets))),
  holdout_tasks = sum(grepl("holdout_", names(choice_sets))),
  attention_checks = sum(grepl("attention_", names(choice_sets))),
  attributes = names(attributes_config$attributes),
  target_sample_size = study_config$sample$target_n
)

writeLines(jsonlite::toJSON(survey_metadata, pretty = TRUE, auto_unbox = TRUE),
           file.path(survey_dir, "survey_metadata.json"))

cat("Survey generation complete!\n")
cat("Files saved to:", survey_dir, "\n")
cat("  - conjoint_survey.html: Main survey file\n")
cat("  - survey_metadata.json: Survey configuration and metadata\n")
cat("\nSurvey Summary:\n")
cat("  Study:", survey_metadata$study_name, "\n")
cat("  Total tasks:", survey_metadata$total_tasks, "\n")
cat("  Regular tasks:", survey_metadata$regular_tasks, "\n")
cat("  Holdout tasks:", survey_metadata$holdout_tasks, "\n")
cat("  Attention checks:", survey_metadata$attention_checks, "\n")
cat("  Attributes:", paste(survey_metadata$attributes, collapse = ", "), "\n")
cat("  Target sample size:", survey_metadata$target_sample_size, "\n")

cat("\nTo use the survey:\n")
cat("1. Open conjoint_survey.html in a web browser\n")
cat("2. Complete the demographics section\n")
cat("3. Complete all choice tasks\n")
cat("4. Download the response data as JSON\n")
cat("5. Use the analysis pipeline to process responses\n")
