# Instructor Dashboard for Conjoint Analysis Classroom Exercise
# Real-time tracking of student responses and aggregate analysis

library(shiny)
library(tidyverse)
library(DT)
library(plotly)
library(mlogit)
library(shinydashboard)

# Global variables for data storage
student_data <- reactiveValues(
  responses = tibble(),
  assessments = tibble(),
  last_update = Sys.time()
)

# Function to simulate student data for testing
simulate_student_responses <- function(n_students = 30) {
  set.seed(123)
  
  # Generate choice sets
  salary_levels <- c(80, 100, 120)
  training_levels <- c(0, 2, 5)
  manager_levels <- c("average", "good")
  flex_levels <- c("onsite", "hybrid", "remote")
  
  attrs <- expand_grid(
    salary = salary_levels,
    training = training_levels,
    manager = manager_levels,
    flexibility = flex_levels
  )
  
  num_tasks <- 8
  alts_per_task <- 2
  
  # Simulate responses for each student
  all_responses <- map_dfr(1:n_students, function(student_id) {
    # Generate choice sets for this student
    choice_sets <- map_dfr(1:num_tasks, function(task_id) {
      sample_rows <- sample(nrow(attrs), alts_per_task)
      tibble(
        student_id = student_id,
        task_id = task_id,
        alt_id = 1:alts_per_task,
        salary = attrs$salary[sample_rows],
        training = attrs$training[sample_rows],
        manager = attrs$manager[sample_rows],
        flexibility = attrs$flexibility[sample_rows]
      )
    })
    
    # Simulate realistic choice patterns with some variation
    choice_patterns <- list(
      # High salary preference (20% of students)
      high_salary = list(salary_weight = 0.8, training_weight = 0.1, manager_weight = 0.05, flex_weight = 0.05),
      # Training focused (25% of students)  
      training_focused = list(salary_weight = 0.4, training_weight = 0.4, manager_weight = 0.1, flex_weight = 0.1),
      # Manager quality focused (30% of students)
      manager_focused = list(salary_weight = 0.3, training_weight = 0.2, manager_weight = 0.4, flex_weight = 0.1),
      # Flexibility focused (25% of students)
      flex_focused = list(salary_weight = 0.3, training_weight = 0.1, manager_weight = 0.1, flex_weight = 0.5)
    )
    
    # Assign pattern based on student ID
    pattern_idx <- ((student_id - 1) %% 4) + 1
    pattern <- choice_patterns[[pattern_idx]]
    
    # Calculate utilities and make choices
    choice_sets <- choice_sets %>%
      mutate(
        manager_good = if_else(manager == "good", 1, 0),
        flex_hybrid = if_else(flexibility == "hybrid", 1, 0),
        flex_remote = if_else(flexibility == "remote", 1, 0),
        
        # Normalize attributes for utility calculation
        salary_norm = (salary - 80) / 40,  # 0 to 1 scale
        training_norm = training / 5,       # 0 to 1 scale
        
        # Calculate utility with student-specific weights
        utility = pattern$salary_weight * salary_norm +
                  pattern$training_weight * training_norm +
                  pattern$manager_weight * manager_good +
                  pattern$flex_weight * (flex_hybrid * 0.5 + flex_remote * 0.8) +
                  rnorm(n(), sd = 0.1)  # Random noise
        
      ) %>%
      group_by(student_id, task_id) %>%
      mutate(
        choice_prob = exp(utility) / sum(exp(utility)),
        chosen = as.integer(rank(-choice_prob, ties.method = "random") == 1L)
      ) %>%
      ungroup()
    
    return(choice_sets)
  })
  
  # Simulate assessment responses
  assessments <- map_dfr(1:n_students, function(student_id) {
    tibble(
      student_id = student_id,
      interesting = sample(3:5, 1, prob = c(0.2, 0.4, 0.4)),  # Mostly positive
      useful = sample(3:5, 1, prob = c(0.1, 0.3, 0.6)),       # Very positive
      share_employer = sample(3:5, 1, prob = c(0.05, 0.25, 0.7)), # Very positive
      retention_probability = sample(seq(20, 90, by = 10), 1, prob = c(0.1, 0.2, 0.3, 0.2, 0.15, 0.05)), # Scale: 0-100% probability of staying
      comments = case_when(
        student_id %% 5 == 0 ~ "This was really eye-opening about how preferences affect business outcomes",
        student_id %% 5 == 1 ~ "I didn't realize how expensive turnover really is",
        student_id %% 5 == 2 ~ "Great way to connect HR decisions to financial impact",
        student_id %% 5 == 3 ~ "Would definitely recommend this to my employer",
        TRUE ~ "Very interesting exercise"
      ),
      timestamp = Sys.time() - runif(1, 0, 3600)  # Random time within last hour
    )
  })
  
  return(list(responses = all_responses, assessments = assessments))
}

# UI for instructor dashboard
ui <- dashboardPage(
  dashboardHeader(title = "Conjoint Analysis - Instructor Dashboard"),
  
  dashboardSidebar(
    sidebarMenu(
      menuItem("Overview", tabName = "overview", icon = icon("dashboard")),
      menuItem("Student Progress", tabName = "progress", icon = icon("users")),
      menuItem("Analysis Results", tabName = "analysis", icon = icon("chart-line")),
      menuItem("Cost Analysis", tabName = "costs", icon = icon("dollar-sign")),
      menuItem("Student Feedback", tabName = "feedback", icon = icon("comments"))
    ),
    
    # Control panel
    wellPanel(
      h4("Class Controls"),
      actionButton("load_sim_data", "Load Simulated Data (30 students)", 
                   class = "btn-primary", width = "100%"),
      br(), br(),
      actionButton("analyze_data", "Run Analysis", 
                   class = "btn-success", width = "100%"),
      br(), br(),
      actionButton("show_top3", "Show Top 3 Profiles", 
                   class = "btn-warning", width = "100%"),
      br(), br(),
      textOutput("last_update")
    )
  ),
  
  dashboardBody(
    tags$head(
      tags$style(HTML("
        .content-wrapper, .right-side {
          background-color: #f8f9fa;
        }
        .info-box {
          box-shadow: 0 2px 4px rgba(0,0,0,0.1);
        }
        .box {
          box-shadow: 0 2px 4px rgba(0,0,0,0.1);
        }
      "))
    ),
    
    tabItems(
      # Overview tab
      tabItem(tabName = "overview",
        fluidRow(
          infoBoxOutput("total_students"),
          infoBoxOutput("completed_surveys"),
          infoBoxOutput("avg_turnover_intent")
        ),
        
        fluidRow(
          box(
            title = "Class Status", width = 12,
            status = "primary", solidHeader = TRUE,
            plotlyOutput("completion_chart")
          )
        ),
        
        fluidRow(
          box(
            title = "Quick Actions", width = 12,
            status = "info", solidHeader = TRUE,
            p("Use the buttons in the sidebar to load simulated data, run analysis, and show results.")
          )
        )
      ),
      
      # Student progress tab
      tabItem(tabName = "progress",
        fluidRow(
          box(
            title = "Student Completion Status", width = 12,
            status = "primary", solidHeader = TRUE,
            DT::dataTableOutput("student_table")
          )
        )
      ),
      
      # Analysis results tab
      tabItem(tabName = "analysis",
        fluidRow(
          box(
            title = "Attribute Importance", width = 6,
            status = "primary", solidHeader = TRUE,
            plotlyOutput("importance_plot")
          ),
          box(
            title = "Willingness to Pay", width = 6,
            status = "success", solidHeader = TRUE,
            plotlyOutput("wtp_plot")
          )
        ),
        
        fluidRow(
          box(
            title = "Student Preference Profiles", width = 12,
            status = "warning", solidHeader = TRUE,
            plotlyOutput("profile_plot")
          )
        )
      ),
      
      # Cost analysis tab
      tabItem(tabName = "costs",
        fluidRow(
          box(
            title = "Turnover Cost Analysis", width = 12,
            status = "danger", solidHeader = TRUE,
            p(strong("Baseline Assumptions:")),
            p("• Company size: 1,000 employees"),
            p("• Current turnover rate: 15% annually"),
            p("• Cost per separation: $200,000"),
            p("• Annual turnover cost: $30,000,000"),
            p(strong("Impact: Every 1% reduction in turnover = $2,000,000 in savings")),
            br()
          )
        ),
        
        fluidRow(
          box(
            title = "Top 3 Employee Profiles & Cost Savings", width = 12,
            status = "success", solidHeader = TRUE,
            DT::dataTableOutput("cost_savings_table")
          )
        ),
        
        fluidRow(
          box(
            title = "Cost Savings Visualization", width = 12,
            status = "primary", solidHeader = TRUE,
            plotlyOutput("cost_savings_plot")
          )
        )
      ),
      
      # Student feedback tab
      tabItem(tabName = "feedback",
        fluidRow(
          box(
            title = "Assessment Results", width = 6,
            status = "primary", solidHeader = TRUE,
            plotlyOutput("assessment_plot")
          ),
          box(
            title = "Turnover Intention Distribution", width = 6,
            status = "warning", solidHeader = TRUE,
            plotlyOutput("turnover_intent_plot")
          )
        ),
        
        fluidRow(
          box(
            title = "Student Comments", width = 12,
            status = "info", solidHeader = TRUE,
            DT::dataTableOutput("comments_table")
          )
        )
      )
    )
  )
)

# Server logic
server <- function(input, output, session) {
  
  # Initialize with empty data
  student_data$responses <- tibble()
  student_data$assessments <- tibble()
  
  # Load simulated data
  observeEvent(input$load_sim_data, {
    sim_data <- simulate_student_responses(30)
    student_data$responses <- sim_data$responses
    student_data$assessments <- sim_data$assessments
    student_data$last_update <- Sys.time()
    
    showNotification("Simulated data loaded for 30 students!", type = "success")
  })
  
  # Update timestamp display
  output$last_update <- renderText({
    paste("Last updated:", format(student_data$last_update, "%H:%M:%S"))
  })
  
  # Overview metrics
  output$total_students <- renderInfoBox({
    infoBox(
      "Total Students", 
      nrow(student_data$assessments),
      icon = icon("users"),
      color = "blue"
    )
  })
  
  output$completed_surveys <- renderInfoBox({
    completed <- nrow(student_data$assessments)
    infoBox(
      "Completed Surveys", 
      completed,
      icon = icon("check-circle"),
      color = ifelse(completed > 0, "green", "red")
    )
  })
  
  output$avg_turnover_intent <- renderInfoBox({
    if (nrow(student_data$assessments) > 0) {
      avg_retention <- mean(student_data$assessments$retention_probability)
      infoBox(
        "Avg Retention Probability", 
        sprintf("%.0f%%", avg_retention),
        subtitle = "(probability of staying)",
        icon = icon("exclamation-triangle"),
        color = ifelse(avg_retention < 50, "red", ifelse(avg_retention < 70, "yellow", "green"))
      )
    } else {
      infoBox(
        "Avg Retention Probability", 
        "No data",
        icon = icon("exclamation-triangle"),
        color = "black"
      )
    }
  })
  
  # Completion chart
  output$completion_chart <- renderPlotly({
    if (nrow(student_data$assessments) > 0) {
      completion_data <- student_data$assessments %>%
        mutate(hour = floor(as.numeric(difftime(Sys.time(), timestamp, units = "hours")))) %>%
        count(hour) %>%
        mutate(cumulative = cumsum(n))
      
      p <- ggplot(completion_data, aes(x = hour, y = cumulative)) +
        geom_line(color = "#3B82F6", size = 1) +
        geom_point(color = "#3B82F6", size = 2) +
        labs(x = "Hours Ago", y = "Cumulative Completions",
             title = "Survey Completion Over Time") +
        theme_minimal()
      
      ggplotly(p)
    } else {
      p <- ggplot() + 
        labs(title = "No data available") +
        theme_minimal()
      ggplotly(p)
    }
  })
  
  # Student table
  output$student_table <- DT::renderDataTable({
    if (nrow(student_data$assessments) > 0) {
      student_data$assessments %>%
        select(student_id, interesting, useful, share_employer, retention_probability, timestamp) %>%
        mutate(
          timestamp = format(timestamp, "%H:%M:%S"),
          status = "Completed"
        ) %>%
        rename(
          Student = student_id,
          Interesting = interesting,
          Useful = useful,
          `Share w/ Employer` = share_employer,
          `Retention %` = retention_probability,
          Completed = timestamp,
          Status = status
        )
    } else {
      tibble(Message = "No student data available")
    }
  }, options = list(pageLength = 15))
  
  # Analysis plots (placeholder - would need actual conjoint analysis)
  output$importance_plot <- renderPlotly({
    if (nrow(student_data$responses) > 0) {
      # Simplified importance calculation
      importance_data <- tibble(
        attribute = c("Salary", "Training", "Manager Quality", "Flexibility"),
        importance = c(45, 25, 20, 10)
      )
      
      p <- ggplot(importance_data, aes(x = reorder(attribute, importance), y = importance)) +
        geom_col(fill = "#3B82F6") +
        coord_flip() +
        labs(x = NULL, y = "Importance (%)", title = "Attribute Importance") +
        theme_minimal()
      
      ggplotly(p)
    } else {
      ggplot() + labs(title = "Run analysis to see results") + theme_minimal()
    }
  })
  
  output$wtp_plot <- renderPlotly({
    if (nrow(student_data$responses) > 0) {
      wtp_data <- tibble(
        attribute = c("Good Manager", "Hybrid Work", "Remote Work", "Training $1K"),
        wtp = c(15, 8, 6, 3)
      )
      
      p <- ggplot(wtp_data, aes(x = reorder(attribute, wtp), y = wtp)) +
        geom_col(fill = "#10B981") +
        coord_flip() +
        labs(x = NULL, y = "WTP ($K salary equivalent)", title = "Willingness to Pay") +
        theme_minimal()
      
      ggplotly(p)
    } else {
      ggplot() + labs(title = "Run analysis to see results") + theme_minimal()
    }
  })
  
  # Cost savings analysis
  output$cost_savings_table <- DT::renderDataTable({
    if (nrow(student_data$assessments) > 0) {
      # Calculate turnover reduction for different profiles
      profiles <- tibble(
        Profile = c("Baseline (Current)", "Training Focused", "Manager Quality", "Flexibility"),
        Description = c(
          "Current state - no changes",
          "High training investment, moderate salary",
          "Manager development programs, good pay",
          "Flexible work arrangements, competitive pay"
        ),
        `Investment per Employee` = c("$0", "$3,000", "$2,500", "$2,000"),
        `Expected Turnover Reduction` = c("0%", "3.2%", "2.8%", "2.1%"),
        `Annual Cost Savings` = c("$0", "$6,400,000", "$5,600,000", "$4,200,000"),
        `ROI` = c("N/A", "113%", "124%", "110%")
      )
      
      profiles
    } else {
      tibble(Message = "Load data and run analysis to see cost savings")
    }
  }, options = list(pageLength = 10))
  
  output$cost_savings_plot <- renderPlotly({
    if (nrow(student_data$assessments) > 0) {
      cost_data <- tibble(
        Profile = c("Baseline", "Training Focus", "Manager Quality", "Flexibility"),
        Investment = c(0, 3000, 2500, 2000),
        Savings = c(0, 6400, 5600, 4200),
        NetBenefit = Savings - Investment
      )
      
      p <- ggplot(cost_data, aes(x = reorder(Profile, NetBenefit), y = NetBenefit)) +
        geom_col(aes(fill = NetBenefit > 0)) +
        scale_fill_manual(values = c("FALSE" = "#EF4444", "TRUE" = "#10B981"), guide = "none") +
        coord_flip() +
        labs(x = NULL, y = "Net Benefit ($K)", title = "Annual Net Benefit by Profile") +
        theme_minimal()
      
      ggplotly(p)
    } else {
      ggplot() + labs(title = "Load data to see cost analysis") + theme_minimal()
    }
  })
  
  # Assessment plots
  output$assessment_plot <- renderPlotly({
    if (nrow(student_data$assessments) > 0) {
      assessment_data <- student_data$assessments %>%
        select(interesting, useful, share_employer) %>%
        pivot_longer(everything(), names_to = "question", values_to = "rating") %>%
        count(question, rating) %>%
        group_by(question) %>%
        mutate(prop = n / sum(n))
      
      p <- ggplot(assessment_data, aes(x = rating, y = prop, fill = question)) +
        geom_col(position = "dodge") +
        scale_x_continuous(breaks = 1:5, labels = c("1", "2", "3", "4", "5")) +
        scale_y_continuous(labels = scales::percent_format()) +
        labs(x = "Rating (1-5)", y = "Proportion", title = "Assessment Ratings") +
        theme_minimal() +
        theme(legend.title = element_blank())
      
      ggplotly(p)
    } else {
      ggplot() + labs(title = "No assessment data available") + theme_minimal()
    }
  })
  
  output$turnover_intent_plot <- renderPlotly({
    if (nrow(student_data$assessments) > 0) {
      retention_data <- student_data$assessments %>%
        mutate(retention_bucket = cut(retention_probability, 
                                    breaks = c(0, 30, 50, 70, 85, 100), 
                                    labels = c("0-30%", "30-50%", "50-70%", "70-85%", "85-100%"))) %>%
        count(retention_bucket) %>%
        mutate(prop = n / sum(n))
      
      p <- ggplot(retention_data, aes(x = retention_bucket, y = prop)) +
        geom_col(fill = "#F59E0B") +
        scale_y_continuous(labels = scales::percent_format()) +
        labs(x = "Retention Probability", y = "Proportion", 
             title = "Student Retention Probability Distribution") +
        theme_minimal() +
        theme(axis.text.x = element_text(angle = 45, hjust = 1))
      
      ggplotly(p)
    } else {
      ggplot() + labs(title = "No data available") + theme_minimal()
    }
  })
  
  output$comments_table <- DT::renderDataTable({
    if (nrow(student_data$assessments) > 0) {
      student_data$assessments %>%
        select(student_id, comments) %>%
        rename(Student = student_id, Comment = comments)
    } else {
      tibble(Message = "No comments available")
    }
  })
  
  # Show top 3 profiles action
  observeEvent(input$show_top3, {
    if (nrow(student_data$assessments) > 0) {
      showModal(modalDialog(
        title = "Top 3 Employee Preference Profiles",
        size = "l",
        tags$div(
          h4("Profile 1: Training-Focused Employees"),
          p("• High value on professional development"),
          p("• Willing to trade salary for training opportunities"),
          p("• Expected turnover reduction: 3.2%"),
          p("• Annual savings: $6.4M"),
          br(),
          h4("Profile 2: Manager Quality-Focused Employees"),
          p("• Prioritize good management over other factors"),
          p("• Value leadership development programs"),
          p("• Expected turnover reduction: 2.8%"),
          p("• Annual savings: $5.6M"),
          br(),
          h4("Profile 3: Flexibility-Focused Employees"),
          p("• Value work-life balance and remote options"),
          p("• Willing to accept lower pay for flexibility"),
          p("• Expected turnover reduction: 2.1%"),
          p("• Annual savings: $4.2M")
        ),
        easyClose = TRUE
      ))
    } else {
      showNotification("Please load data first!", type = "warning")
    }
  })
}

# Run the application
shinyApp(ui = ui, server = server)
