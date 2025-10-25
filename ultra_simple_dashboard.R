# Ultra Simple Dashboard - No Grey Screen
library(shiny)

ui <- fluidPage(
  titlePanel("Conjoint Analysis - Instructor Dashboard"),
  
  mainPanel(
    h3("Controls"),
    actionButton("load_data", "Load Sample Data", class = "btn-primary"),
    br(), br(),
    actionButton("show_results", "Show Results", class = "btn-success"),
    br(), br(),
    
    h3("Status"),
    textOutput("status"),
    br(),
    
    h3("Results"),
    textOutput("results_text"),
    br(),
    
    h3("Cost Analysis"),
    textOutput("cost_text")
  )
)

server <- function(input, output, session) {
  
  # Simple reactive value
  data_loaded <- reactiveVal(FALSE)
  
  # Load data action
  observeEvent(input$load_data, {
    data_loaded(TRUE)
    showNotification("Data loaded!", type = "success")
  })
  
  # Status
  output$status <- renderText({
    if (data_loaded()) {
      "Data loaded - 30 students"
    } else {
      "Click 'Load Sample Data' to begin"
    }
  })
  
  # Results text
  output$results_text <- renderText({
    if (data_loaded()) {
      "Retention by Package Type:\n• Baseline: 65%\n• Preferred: 78%\n• Training: 72%\n• Manager: 70%"
    } else {
      "Load data to see results"
    }
  })
  
  # Cost text
  output$cost_text <- renderText({
    if (data_loaded()) {
      "Cost Analysis:\n• Baseline: $0M investment, $0M savings\n• Preferred: $3M investment, $26M savings = $23M net benefit\n• Training: $2.5M investment, $14M savings = $11.5M net benefit\n• Manager: $2M investment, $10M savings = $8M net benefit"
    } else {
      "Load data to see cost analysis"
    }
  })
  
  # Show results action
  observeEvent(input$show_results, {
    if (data_loaded()) {
      showModal(modalDialog(
        title = "Analysis Complete!",
        "The analysis shows that the Preferred Package provides the best ROI with $23M net benefit.",
        easyClose = TRUE
      ))
    } else {
      showNotification("Please load data first!", type = "warning")
    }
  })
}

shinyApp(ui = ui, server = server)
