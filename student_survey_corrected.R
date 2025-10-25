# Corrected Student Survey - Following Slade Methodology
# Students build their preferred package, then indicate retention probability for specific scenarios

library(shiny)
library(tidyverse)
library(DT)
library(plotly)
library(mlogit)

# Set up choice sets for the conjoint experiment
salary_levels <- c(80, 100, 120) # in $K
training_levels <- c(0, 2, 5)    # in $K per employee
manager_levels <- c("average", "good")
flex_levels <- c("onsite", "hybrid", "remote")

attrs <- expand_grid(
  salary = salary_levels,
  training = training_levels,
  manager = manager_levels,
  flexibility = flex_levels
)

# Generate choice sets (2 alternatives per task)
num_tasks <- 8
alts_per_task <- 2

# Function to generate choice sets for a respondent
generate_choice_sets <- function(resp_id, seed = NULL) {
  if (!is.null(seed)) set.seed(seed + resp_id)
  
  choice_sets <- tibble(resp_id = resp_id) %>%
    group_by(resp_id) %>%
    group_modify(~{
      map_dfr(1:num_tasks, function(task_id){
        sample_rows <- sample(nrow(attrs), alts_per_task)
        tibble(task_id = task_id, alt_id = 1:alts_per_task) %>%
          bind_cols(attrs[sample_rows, ])
      })
    }) %>%
    ungroup()
  
  return(choice_sets)
}

# Function to format attribute display with detailed descriptions
format_attribute <- function(attr, value) {
  case_when(
    attr == "salary" ~ paste0("💵 $", value, "K annually"),
    attr == "training" ~ case_when(
      value == 0 ~ "📚 No formal training budget - you learn on your own time",
      value == 2 ~ "📚 $2K training budget - covers online courses, books, and some conferences",
      value == 5 ~ "📚 $5K training budget - covers conferences, workshops, certifications, and advanced courses"
    ),
    attr == "manager" ~ case_when(
      value == "average" ~ "👥 Average manager - gives basic feedback, limited career guidance, mostly hands-off approach",
      value == "good" ~ "👥 Good manager - provides regular feedback, career mentoring, helps with development goals, supportive leadership"
    ),
    attr == "flexibility" ~ case_when(
      value == "onsite" ~ "🏢 Full-time in office - 5 days/week at company location",
      value == "hybrid" ~ "🏢 Hybrid - 2-3 days in office, 2-3 days work from home",
      value == "remote" ~ "🏢 Fully remote - work from anywhere, occasional office visits"
    )
  )
}

# Function to build preferred package from choices
build_preferred_package <- function(choice_data) {
  if (nrow(choice_data) == 0) return(NULL)
  
  # Calculate preferences based on choices
  preferences <- choice_data %>%
    filter(chosen == 1) %>%
    group_by(salary, training, manager, flexibility) %>%
    summarise(choices = n(), .groups = "drop") %>%
    arrange(desc(choices))
  
  # Get most preferred level for each attribute
  preferred_salary <- preferences %>%
    group_by(salary) %>%
    summarise(total_choices = sum(choices), .groups = "drop") %>%
    arrange(desc(total_choices)) %>%
    slice(1) %>% pull(salary)
  
  preferred_training <- preferences %>%
    group_by(training) %>%
    summarise(total_choices = sum(choices), .groups = "drop") %>%
    arrange(desc(total_choices)) %>%
    slice(1) %>% pull(training)
  
  preferred_manager <- preferences %>%
    group_by(manager) %>%
    summarise(total_choices = sum(choices), .groups = "drop") %>%
    arrange(desc(total_choices)) %>%
    slice(1) %>% pull(manager)
  
  preferred_flexibility <- preferences %>%
    group_by(flexibility) %>%
    summarise(total_choices = sum(choices), .groups = "drop") %>%
    arrange(desc(total_choices)) %>%
    slice(1) %>% pull(flexibility)
  
  return(list(
    salary = preferred_salary,
    training = preferred_training,
    manager = preferred_manager,
    flexibility = preferred_flexibility
  ))
}

# UI
ui <- fluidPage(
  titlePanel("Employee Preference Assessment - Classroom Exercise"),
  
  # Add custom CSS for better styling
  tags$head(
    tags$style(HTML("
      .well {
        background-color: #f8f9fa;
        border: 1px solid #dee2e6;
        border-radius: 0.375rem;
        padding: 1rem;
        margin-bottom: 1rem;
      }
      .btn-primary {
        background-color: #3B82F6;
        border-color: #3B82F6;
      }
      .btn-success {
        background-color: #10B981;
        border-color: #10B981;
      }
      .progress-bar {
        background-color: #3B82F6;
      }
      .instruction-box {
        background-color: #e3f2fd;
        border-left: 4px solid #2196f3;
        padding: 15px;
        margin-bottom: 20px;
      }
      .package-box {
        background-color: #f0f8ff;
        border: 2px solid #3B82F6;
        border-radius: 8px;
        padding: 20px;
        margin: 10px 0;
      }
    "))
  ),
  
  sidebarLayout(
    sidebarPanel(
      width = 4,
      
      # Instructions
      div(class = "instruction-box",
        h3("📋 Instructions"),
        p("You're about to participate in a workplace preference study! You'll see 8 pairs of job offers and choose which one you'd prefer."),
        p("After your choices, we'll show you your preferred package and ask about retention probability.")
      ),
      
      # Progress indicator
      conditionalPanel(
        condition = "!output.show_preferred_package",
        div(
          h4("Progress"),
          div(class = "progress",
            div(class = "progress-bar", role = "progressbar", 
                style = "width: 0%", id = "progress_bar")
          ),
          p(id = "progress_text", "Task 1 of 8")
        )
      )
    ),
    
    mainPanel(
      width = 8,
      
      # Choice task interface
      conditionalPanel(
        condition = "!output.show_preferred_package",
        h3("Choose Your Preferred Job Scenario"),
        p(em("Imagine you're starting your career. Which of these two job offers would you prefer?")),
        
        fluidRow(
          column(6,
            wellPanel(
              h4("💼 Option A"),
              uiOutput("option_a"),
              br(),
              actionButton("choose_a", "I'd Choose Option A", class = "btn-primary btn-lg", style = "width: 100%;")
            )
          ),
          column(6,
            wellPanel(
              h4("💼 Option B"),
              uiOutput("option_b"),
              actionButton("choose_b", "I'd Choose Option B", class = "btn-primary btn-lg", style = "width: 100%;")
            )
          )
        ),
        
        # Context information
        div(class = "instruction-box",
          h5("🏢 Company Context"),
          p("You're considering job offers from a mid-size company (1,000 employees) where 15% of employees leave each year."),
          p("When someone quits, it costs the company $200,000 to hire and train their replacement. 
            That's $30 million per year in turnover costs!"),
          p("The company wants to invest in programs that make employees want to stay. 
            Your choices will help them decide what's worth investing in.")
        )
      ),
      
      # Preferred package and retention questions
      conditionalPanel(
        condition = "output.show_preferred_package",
        h3("Your Preferred Reward Package"),
        p("Based on your choices, here's the reward package you prefer most:"),
        
        div(class = "package-box",
          h4("🎯 Your Preferred Package"),
          uiOutput("preferred_package_display")
        ),
        
        h4("Retention Probability Questions"),
        p(strong("Now, imagine you're offered each of these specific packages. What's the probability (0-100%) you'd stay with the company for the next year?")),
        
        # Baseline package
        div(class = "well",
          h5("📊 Baseline Package (Current Company Offer)"),
          p("💵 $100K annually"),
          p("📚 No formal training budget - you learn on your own time"),
          p("👥 Average manager - gives basic feedback, limited career guidance, mostly hands-off approach"),
          p("🏢 Full-time in office - 5 days/week at company location"),
          br(),
          sliderInput("baseline_retention", "Probability you'd stay (0-100%)", 
                     min = 0, max = 100, value = 50, step = 5,
                     post = "%")
        ),
        
        # Preferred package
        div(class = "well",
          h5("🎯 Your Preferred Package"),
          uiOutput("preferred_package_retention"),
          br(),
          sliderInput("preferred_retention", "Probability you'd stay (0-100%)", 
                     min = 0, max = 100, value = 70, step = 5,
                     post = "%")
        ),
        
        # Alternative packages
        div(class = "well",
          h5("💼 Training-Focused Package"),
          p("💵 $100K annually"),
          p("📚 $5K training budget - covers conferences, workshops, certifications, and advanced courses"),
          p("👥 Average manager - gives basic feedback, limited career guidance, mostly hands-off approach"),
          p("🏢 Full-time in office - 5 days/week at company location"),
          br(),
          sliderInput("training_retention", "Probability you'd stay (0-100%)", 
                     min = 0, max = 100, value = 60, step = 5,
                     post = "%")
        ),
        
        div(class = "well",
          h5("👥 Manager-Focused Package"),
          p("💵 $100K annually"),
          p("📚 No formal training budget - you learn on your own time"),
          p("👥 Good manager - provides regular feedback, career mentoring, helps with development goals, supportive leadership"),
          p("🏢 Full-time in office - 5 days/week at company location"),
          br(),
          sliderInput("manager_retention", "Probability you'd stay (0-100%)", 
                     min = 0, max = 100, value = 65, step = 5,
                     post = "%")
        ),
        
        # Assessment questions
        h4("Assessment Questions"),
        
        radioButtons("interesting", "How interesting did you find this exercise?", 
                    choices = list("Very interesting" = 5, 
                                  "Somewhat interesting" = 4,
                                  "Neutral" = 3,
                                  "Somewhat boring" = 2,
                                  "Very boring" = 1),
                    selected = character(0)),
        
        radioButtons("useful", "How useful was this exercise for understanding employee preferences?", 
                    choices = list("Very useful" = 5, 
                                  "Somewhat useful" = 4,
                                  "Neutral" = 3,
                                  "Somewhat useless" = 2,
                                  "Very useless" = 1),
                    selected = character(0)),
        
        radioButtons("share_employer", "Would you recommend this type of analysis to your current/future employer?", 
                    choices = list("Definitely yes" = 5, 
                                  "Probably yes" = 4,
                                  "Not sure" = 3,
                                  "Probably no" = 2,
                                  "Definitely no" = 1),
                    selected = character(0)),
        
        textAreaInput("comments", "Any additional comments about this exercise?", 
                     placeholder = "Optional feedback...", 
                     rows = 3),
        
        actionButton("submit_assessment", "Submit Assessment", class = "btn-success btn-lg")
      ),
      
      # Thank you message
      conditionalPanel(
        condition = "output.assessment_submitted",
        div(class = "well",
          h3("Thank you for completing the assessment!"),
          p("Your responses have been recorded and will be included in the class analysis."),
          p("The instructor will now show the aggregate results and cost analysis for different employee preference profiles."),
          br(),
          h4("What happens next?"),
          p("• Your responses will be combined with other students' data"),
          p("• The class will see which workplace programs are most valued"),
          p("• We'll calculate the potential cost savings from reducing turnover"),
          p("• The instructor will show the top 3 employee preference profiles and their business impact"),
          br(),
          p(strong("Key insight: Every 1% reduction in turnover saves the company $2 million annually!"))
        )
      )
    )
  )
)

# Server
server <- function(input, output, session) {
  
  # Initialize reactive values
  values <- reactiveValues(
    current_task = 1,
    choice_data = tibble(),
    student_id = paste0("student_", round(runif(1, 1000, 9999))),
    assessment_submitted = FALSE
  )
  
  # Generate choice sets for this student
  student_choices <- reactive({
    generate_choice_sets(1, seed = 12345)
  })
  
  # Show preferred package when all tasks completed
  output$show_preferred_package <- reactive({
    values$current_task > num_tasks
  })
  outputOptions(output, "show_preferred_package", suspendWhenHidden = FALSE)
  
  # Show thank you message when assessment submitted
  output$assessment_submitted <- reactive({
    values$assessment_submitted
  })
  outputOptions(output, "assessment_submitted", suspendWhenHidden = FALSE)
  
  # Update progress
  observe({
    if (values$current_task <= num_tasks) {
      progress_pct <- (values$current_task - 1) / num_tasks * 100
      session$sendCustomMessage(type = "update_progress", 
                               message = list(progress = progress_pct, 
                                            text = paste("Task", values$current_task, "of", num_tasks)))
    }
  })
  
  # Display current choice task
  current_task_data <- reactive({
    student_choices() %>%
      filter(task_id == values$current_task) %>%
      arrange(alt_id)
  })
  
  output$option_a <- renderUI({
    task <- current_task_data() %>% filter(alt_id == 1)
    if (nrow(task) > 0) {
      tagList(
        div(style = "font-size: 16px; line-height: 1.6;",
          p(format_attribute("salary", task$salary)),
          p(format_attribute("training", task$training)),
          p(format_attribute("manager", task$manager)),
          p(format_attribute("flexibility", task$flexibility))
        )
      )
    }
  })
  
  output$option_b <- renderUI({
    task <- current_task_data() %>% filter(alt_id == 2)
    if (nrow(task) > 0) {
      tagList(
        div(style = "font-size: 16px; line-height: 1.6;",
          p(format_attribute("salary", task$salary)),
          p(format_attribute("training", task$training)),
          p(format_attribute("manager", task$manager)),
          p(format_attribute("flexibility", task$flexibility))
        )
      )
    }
  })
  
  # Handle choice selection
  observeEvent(input$choose_a, {
    record_choice(1)
  })
  
  observeEvent(input$choose_b, {
    record_choice(2)
  })
  
  record_choice <- function(chosen_alt) {
    task_data <- current_task_data() %>%
      mutate(
        chosen = if_else(alt_id == chosen_alt, 1, 0),
        resp_id = values$student_id
      )
    
    values$choice_data <- bind_rows(values$choice_data, task_data)
    values$current_task <- values$current_task + 1
  }
  
  # Build and display preferred package
  preferred_package <- reactive({
    build_preferred_package(values$choice_data)
  })
  
  output$preferred_package_display <- renderUI({
    pkg <- preferred_package()
    if (!is.null(pkg)) {
      tagList(
        p(format_attribute("salary", pkg$salary)),
        p(format_attribute("training", pkg$training)),
        p(format_attribute("manager", pkg$manager)),
        p(format_attribute("flexibility", pkg$flexibility))
      )
    }
  })
  
  output$preferred_package_retention <- renderUI({
    pkg <- preferred_package()
    if (!is.null(pkg)) {
      tagList(
        p(format_attribute("salary", pkg$salary)),
        p(format_attribute("training", pkg$training)),
        p(format_attribute("manager", pkg$manager)),
        p(format_attribute("flexibility", pkg$flexibility))
      )
    }
  })
  
  # Handle assessment submission
  observeEvent(input$submit_assessment, {
    if (!is.null(input$interesting) && !is.null(input$useful) && 
        !is.null(input$share_employer) && !is.null(input$baseline_retention) &&
        !is.null(input$preferred_retention) && !is.null(input$training_retention) &&
        !is.null(input$manager_retention)) {
      
      # In a real implementation, this would send data to the instructor dashboard
      # For now, we'll just show the thank you message
      
      values$assessment_submitted <- TRUE
      
      showNotification("Assessment submitted successfully! Thank you for participating.", 
                      type = "success", duration = 5)
    } else {
      showNotification("Please answer all questions.", type = "error")
    }
  })
}

# Add JavaScript for progress bar updates
ui <- tagList(
  ui,
  tags$script(HTML("
    Shiny.addCustomMessageHandler('update_progress', function(message) {
      $('#progress_bar').css('width', message.progress + '%');
      $('#progress_text').text(message.text);
    });
  "))
)

# Run the application
shinyApp(ui = ui, server = server)
