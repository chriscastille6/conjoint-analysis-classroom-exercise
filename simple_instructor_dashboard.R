# Simple Instructor Dashboard - Working Version
library(shiny)
library(tidyverse)
library(plotly)

ui <- fluidPage(
  titlePanel("Conjoint Analysis - Instructor Dashboard"),
  
  sidebarLayout(
    sidebarPanel(
      width = 4,
      h3("Class Controls"),
      actionButton("load_data", "Load Sample Data (30 students)", 
                   class = "btn-primary", style = "width: 100%; margin-bottom: 10px;"),
      br(),
      actionButton("show_results", "Show Analysis Results", 
                   class = "btn-success", style = "width: 100%; margin-bottom: 10px;"),
      br(),
      h4("Sample Data Summary"),
      verbatimTextOutput("data_summary")
    ),
    
    mainPanel(
      width = 8,
      
      tabsetPanel(
        tabPanel("Overview",
          h3("Class Status"),
          fluidRow(
            column(6, wellPanel(h4("Students"), textOutput("student_count"))),
            column(6, wellPanel(h4("Status"), textOutput("status")))
          ),
          
          h3("Quick Results Preview"),
          plotlyOutput("preview_plot")
        ),
        
        tabPanel("Cost Analysis",
          h3("Turnover Cost Analysis"),
          div(class = "well",
            h4("Baseline Assumptions:"),
            p("• Company size: 1,000 employees"),
            p("• Current turnover rate: 15% annually"),
            p("• Cost per separation: $200,000"),
            p("• Annual turnover cost: $30,000,000"),
            p(strong("• Every 1% reduction in turnover = $2,000,000 in savings"))
          ),
          
          h4("Top 3 Employee Preference Profiles & Cost Savings"),
          DT::dataTableOutput("cost_table")
        ),
        
        tabPanel("Student Feedback",
          h3("Assessment Results"),
          plotlyOutput("feedback_plot"),
          
          h3("Sample Student Comments"),
          verbatimTextOutput("sample_comments")
        )
      )
    )
  )
)

server <- function(input, output, session) {
  
  # Reactive data storage
  class_data <- reactiveValues(
    loaded = FALSE,
    students = 0,
    retention_data = NULL
  )
  
  # Load sample data
  observeEvent(input$load_data, {
    # Simulate student data
    set.seed(123)
    
    class_data$students <- 30
    class_data$loaded <- TRUE
    
    # Simulate retention probabilities for different packages
    class_data$retention_data <- tibble(
      student_id = 1:30,
      baseline_retention = sample(seq(40, 80, by = 5), 30, replace = TRUE),
      preferred_retention = sample(seq(60, 90, by = 5), 30, replace = TRUE),
      training_retention = sample(seq(55, 85, by = 5), 30, replace = TRUE),
      manager_retention = sample(seq(50, 80, by = 5), 30, replace = TRUE),
      interesting = sample(3:5, 30, prob = c(0.2, 0.4, 0.4), replace = TRUE),
      useful = sample(3:5, 30, prob = c(0.1, 0.3, 0.6), replace = TRUE),
      share_employer = sample(3:5, 30, prob = c(0.05, 0.25, 0.7), replace = TRUE)
    )
    
    showNotification("Sample data loaded successfully!", type = "success")
  })
  
  # Data summary
  output$data_summary <- renderText({
    if (class_data$loaded) {
      paste0(
        "Students: ", class_data$students, "\n",
        "Avg Baseline Retention: ", round(mean(class_data$retention_data$baseline_retention), 1), "%\n",
        "Avg Preferred Retention: ", round(mean(class_data$retention_data$preferred_retention), 1), "%\n",
        "Avg Training Retention: ", round(mean(class_data$retention_data$training_retention), 1), "%\n",
        "Avg Manager Retention: ", round(mean(class_data$retention_data$manager_retention), 1), "%"
      )
    } else {
      "Click 'Load Sample Data' to begin"
    }
  })
  
  # Status displays
  output$student_count <- renderText({
    if (class_data$loaded) {
      paste(class_data$students, "students")
    } else {
      "No data loaded"
    }
  })
  
  output$status <- renderText({
    if (class_data$loaded) {
      "Data loaded - Ready for analysis"
    } else {
      "Waiting for data"
    }
  })
  
  # Preview plot
  output$preview_plot <- renderPlotly({
    if (class_data$loaded) {
      avg_retention <- class_data$retention_data %>%
        summarise(
          Baseline = mean(baseline_retention),
          Preferred = mean(preferred_retention),
          Training = mean(training_retention),
          Manager = mean(manager_retention)
        ) %>%
        pivot_longer(everything(), names_to = "Package", values_to = "Retention")
      
      p <- ggplot(avg_retention, aes(x = reorder(Package, Retention), y = Retention)) +
        geom_col(fill = "#3B82F6") +
        coord_flip() +
        labs(x = "Package Type", y = "Average Retention Probability (%)",
             title = "Retention Probability by Package Type") +
        theme_minimal()
      
      ggplotly(p)
    } else {
      p <- ggplot() + 
        labs(title = "Load data to see results") +
        theme_minimal()
      ggplotly(p)
    }
  })
  
  # Cost analysis table
  output$cost_table <- DT::renderDataTable({
    if (class_data$loaded) {
      # Calculate turnover reduction and savings
      avg_baseline <- mean(class_data$retention_data$baseline_retention)
      avg_preferred <- mean(class_data$retention_data$preferred_retention)
      avg_training <- mean(class_data$retention_data$training_retention)
      avg_manager <- mean(class_data$retention_data$manager_retention)
      
      cost_data <- tibble(
        Profile = c("Baseline (Current)", "Preferred Package", "Training-Focused", "Manager-Focused"),
        `Avg Retention %` = c(avg_baseline, avg_preferred, avg_training, avg_manager),
        `Turnover Reduction` = c("0%", 
                                paste0(round(avg_preferred - avg_baseline, 1), "%"),
                                paste0(round(avg_training - avg_baseline, 1), "%"),
                                paste0(round(avg_manager - avg_baseline, 1), "%")),
        `Annual Cost Savings` = c("$0M",
                                 paste0("$", round((avg_preferred - avg_baseline) * 2, 1), "M"),
                                 paste0("$", round((avg_training - avg_baseline) * 2, 1), "M"),
                                 paste0("$", round((avg_manager - avg_baseline) * 2, 1), "M")),
        `Investment Required` = c("$0M", "$3M", "$2.5M", "$2M"),
        `Net Benefit` = c("$0M",
                         paste0("$", round((avg_preferred - avg_baseline) * 2 - 3, 1), "M"),
                         paste0("$", round((avg_training - avg_baseline) * 2 - 2.5, 1), "M"),
                         paste0("$", round((avg_manager - avg_baseline) * 2 - 2, 1), "M"))
      )
      
      cost_data
    } else {
      tibble(Message = "Load data to see cost analysis")
    }
  }, options = list(pageLength = 10))
  
  # Feedback plot
  output$feedback_plot <- renderPlotly({
    if (class_data$loaded) {
      feedback_data <- class_data$retention_data %>%
        select(interesting, useful, share_employer) %>%
        pivot_longer(everything(), names_to = "question", values_to = "rating") %>%
        count(question, rating) %>%
        group_by(question) %>%
        mutate(prop = n / sum(n))
      
      p <- ggplot(feedback_data, aes(x = rating, y = prop, fill = question)) +
        geom_col(position = "dodge") +
        scale_x_continuous(breaks = 1:5, labels = c("1", "2", "3", "4", "5")) +
        scale_y_continuous(labels = scales::percent_format()) +
        labs(x = "Rating (1-5)", y = "Proportion", title = "Student Assessment Ratings") +
        theme_minimal() +
        theme(legend.title = element_blank())
      
      ggplotly(p)
    } else {
      ggplot() + labs(title = "No data available") + theme_minimal()
    }
  })
  
  # Sample comments
  output$sample_comments <- renderText({
    if (class_data$loaded) {
      comments <- c(
        "This was really eye-opening about how preferences affect business outcomes",
        "I didn't realize how expensive turnover really is",
        "Great way to connect HR decisions to financial impact",
        "Would definitely recommend this to my employer",
        "Very interesting exercise - shows the value of people analytics"
      )
      paste(comments, collapse = "\n\n")
    } else {
      "Load data to see sample comments"
    }
  })
  
  # Show results action
  observeEvent(input$show_results, {
    if (class_data$loaded) {
      showModal(modalDialog(
        title = "Top 3 Employee Preference Profiles",
        size = "l",
        tags$div(
          h4("Profile 1: Preferred Package (Based on Individual Choices)"),
          p("• Built from each student's conjoint preferences"),
          p("• Expected retention improvement: ", round(mean(class_data$retention_data$preferred_retention) - mean(class_data$retention_data$baseline_retention), 1), "%"),
          p("• Annual savings: $", round((mean(class_data$retention_data$preferred_retention) - mean(class_data$retention_data$baseline_retention)) * 2, 1), "M"),
          br(),
          h4("Profile 2: Training-Focused Package"),
          p("• High investment in professional development"),
          p("• Expected retention improvement: ", round(mean(class_data$retention_data$training_retention) - mean(class_data$retention_data$baseline_retention), 1), "%"),
          p("• Annual savings: $", round((mean(class_data$retention_data$training_retention) - mean(class_data$retention_data$baseline_retention)) * 2, 1), "M"),
          br(),
          h4("Profile 3: Manager-Focused Package"),
          p("• Investment in leadership development"),
          p("• Expected retention improvement: ", round(mean(class_data$retention_data$manager_retention) - mean(class_data$retention_data$baseline_retention), 1), "%"),
          p("• Annual savings: $", round((mean(class_data$retention_data$manager_retention) - mean(class_data$retention_data$baseline_retention)) * 2, 1), "M")
        ),
        easyClose = TRUE
      ))
    } else {
      showNotification("Please load data first!", type = "warning")
    }
  })
}

shinyApp(ui = ui, server = server)
