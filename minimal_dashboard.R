# Minimal Instructor Dashboard - No Grey Screen Issues
library(shiny)

ui <- fluidPage(
  titlePanel("Conjoint Analysis - Instructor Dashboard"),
  
  sidebarLayout(
    sidebarPanel(
      h3("Controls"),
      actionButton("load_data", "Load Sample Data", class = "btn-primary"),
      br(), br(),
      actionButton("show_results", "Show Results", class = "btn-success"),
      br(), br(),
      h4("Status"),
      textOutput("status")
    ),
    
    mainPanel(
      h3("Results"),
      plotOutput("results_plot"),
      br(),
      h4("Cost Analysis"),
      tableOutput("cost_table")
    )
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
  
  # Results plot
  output$results_plot <- renderPlot({
    if (data_loaded()) {
      # Simple sample data
      results <- data.frame(
        Package = c("Baseline", "Preferred", "Training", "Manager"),
        Retention = c(65, 78, 72, 70)
      )
      
      barplot(results$Retention, 
              names.arg = results$Package,
              main = "Retention by Package Type",
              ylab = "Retention %",
              col = "steelblue")
    } else {
      plot(1, type="n", axes=FALSE, xlab="", ylab="", main="Load data to see results")
    }
  })
  
  # Cost table
  output$cost_table <- renderTable({
    if (data_loaded()) {
      data.frame(
        Profile = c("Baseline", "Preferred", "Training", "Manager"),
        `Retention %` = c("65%", "78%", "72%", "70%"),
        `Turnover Reduction` = c("0%", "13%", "7%", "5%"),
        `Cost Savings` = c("$0M", "$26M", "$14M", "$10M"),
        `Investment` = c("$0M", "$3M", "$2.5M", "$2M"),
        `Net Benefit` = c("$0M", "$23M", "$11.5M", "$8M")
      )
    } else {
      data.frame(Message = "Load data to see cost analysis")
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
