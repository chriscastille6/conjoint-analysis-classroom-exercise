# Conjoint Analysis Classroom Exercise
# Students act as employees evaluating workplace programs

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
num_tasks <- 8  # Reduced for classroom setting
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

# Function to format attribute display
format_attribute <- function(attr, value) {
  case_when(
    attr == "salary" ~ paste0("$", value, "K"),
    attr == "training" ~ ifelse(value == 0, "No training budget", paste0("$", value, "K training budget")),
    attr == "manager" ~ paste0("Manager: ", tools::toTitleCase(as.character(value))),
    attr == "flexibility" ~ tools::toTitleCase(as.character(value))
  )
}

# Function to run conjoint analysis
run_conjoint_analysis <- function(choice_data) {
  if (nrow(choice_data) == 0) return(NULL)
  
  # Prepare data for mlogit
  mlogit_data <- choice_data %>%
    mutate(
      alt = paste0("alt", alt_id),
      chid = paste(resp_id, task_id, sep = "_"),
      manager_good = if_else(manager == "good", 1, 0),
      flex_hybrid = if_else(flexibility == "hybrid", 1, 0),
      flex_remote = if_else(flexibility == "remote", 1, 0)
    ) %>%
    arrange(resp_id, task_id, alt_id)
  
  tryCatch({
    mlogit_df <- mlogit.data(
      mlogit_data,
      choice = "chosen",
      shape = "long",
      chid.var = "chid",
      alt.var = "alt",
      id.var = "resp_id"
    )
    
    # Estimate model
    model <- mlogit(chosen ~ salary + training + manager_good + flex_hybrid + flex_remote | 0, 
                    data = mlogit_df)
    
    return(model)
  }, error = function(e) {
    return(NULL)
  })
}

# Function to calculate turnover cost analysis
calculate_turnover_costs <- function(model_results, n_employees = 1000) {
  if (is.null(model_results)) return(NULL)
  
  coef_est <- coef(model_results)
  
  # Define policy scenarios
  scenarios <- tibble(
    scenario = c("Current State", "Training Focus", "Manager Focus", "Flexibility Focus", "Balanced"),
    salary = c(100, 100, 100, 100, 105),
    training = c(0, 5, 0, 0, 3),
    manager_good = c(0, 0, 1, 0, 1),
    flex_hybrid = c(0, 0, 0, 1, 0),
    flex_remote = c(0, 0, 0, 0, 0)
  ) %>%
    mutate(
      # Calculate utility for each scenario
      utility = salary * coef_est["salary"] + 
                training * coef_est["training"] +
                manager_good * coef_est["manager_good"] +
                flex_hybrid * coef_est["flex_hybrid"] +
                flex_remote * coef_est["flex_remote"],
      
      # Convert to retention probability (higher utility = lower turnover)
      # Assuming baseline 15% turnover rate
      baseline_utility = 100 * coef_est["salary"],  # Current state utility
      utility_diff = utility - baseline_utility,
      
      # Map utility difference to turnover change (rough calibration)
      turnover_change_pp = -utility_diff * 0.02,  # 1 utility unit ≈ -2pp turnover
      new_turnover_rate = pmax(0.05, pmin(0.25, 0.15 + turnover_change_pp)),
      
      # Calculate costs and savings
      turnover_cost_per_sep = 200,  # $200K per separation
      annual_separations_current = n_employees * 0.15,
      annual_separations_new = n_employees * new_turnover_rate,
      
      # Investment costs per employee per year
      salary_cost = (salary - 100) * n_employees,
      training_cost = training * n_employees,
      manager_cost = manager_good * 1.5 * n_employees,
      flex_cost = (flex_hybrid * 0.3 + flex_remote * 0.5) * n_employees,
      total_investment = salary_cost + training_cost + manager_cost + flex_cost,
      
      # Savings from reduced turnover
      turnover_savings = (annual_separations_current - annual_separations_new) * turnover_cost_per_sep,
      net_benefit = turnover_savings - total_investment
    )
  
  return(scenarios)
}

# UI
ui <- fluidPage(
  titlePanel("Employee Preference Analysis - Classroom Exercise"),
  
  sidebarLayout(
    sidebarPanel(
      width = 4,
      h3("Instructions"),
      p("You are an employee at a company considering workplace improvements. 
        You'll see pairs of job scenarios and choose which you prefer."),
      
      conditionalPanel(
        condition = "output.show_assessment",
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
        
        textAreaInput("comments", "Any additional comments?", 
                     placeholder = "Optional feedback...", 
                     rows = 3),
        
        actionButton("submit_assessment", "Submit Assessment", class = "btn-primary")
      )
    ),
    
    mainPanel(
      width = 8,
      
      # Choice task interface
      conditionalPanel(
        condition = "!output.show_assessment",
        h3("Choose Your Preferred Job Scenario"),
        p(textOutput("task_progress")),
        
        fluidRow(
          column(6,
            wellPanel(
              h4("Option A"),
              uiOutput("option_a"),
              actionButton("choose_a", "Choose A", class = "btn-primary")
            )
          ),
          column(6,
            wellPanel(
              h4("Option B"),
              uiOutput("option_b"),
              actionButton("choose_b", "Choose B", class = "btn-primary")
            )
          )
        )
      ),
      
      # Results dashboard
      conditionalPanel(
        condition = "output.show_assessment",
        h3("Class Results Dashboard"),
        
        tabsetPanel(
          tabPanel("Preference Analysis",
            h4("Attribute Importance"),
            plotlyOutput("importance_plot"),
            
            h4("Willingness to Pay Analysis"),
            plotlyOutput("wtp_plot")
          ),
          
          tabPanel("Turnover Cost Analysis",
            h4("Policy Scenarios & ROI"),
            DT::dataTableOutput("scenarios_table"),
            
            h4("Net Benefit by Scenario"),
            plotlyOutput("roi_plot")
          ),
          
          tabPanel("Class Reactions",
            h4("Assessment Results"),
            fluidRow(
              column(4, plotlyOutput("interesting_plot")),
              column(4, plotlyOutput("useful_plot")),
              column(4, plotlyOutput("share_plot"))
            ),
            h4("Student Comments"),
            DT::dataTableOutput("comments_table")
          )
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
    assessment_data = tibble(),
    student_id = paste0("student_", round(runif(1, 1000, 9999))),
    assessment_complete = FALSE
  )
  
  # Generate choice sets for this student
  student_choices <- reactive({
    generate_choice_sets(1, seed = 12345)  # Fixed seed for reproducibility
  })
  
  # Show assessment when all tasks completed
  output$show_assessment <- reactive({
    values$current_task > num_tasks
  })
  outputOptions(output, "show_assessment", suspendWhenHidden = FALSE)
  
  # Task progress
  output$task_progress <- renderText({
    paste0("Task ", values$current_task, " of ", num_tasks)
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
        p(strong("Salary:"), format_attribute("salary", task$salary)),
        p(strong("Training:"), format_attribute("training", task$training)),
        p(strong("Manager:"), format_attribute("manager", task$manager)),
        p(strong("Work Location:"), format_attribute("flexibility", task$flexibility))
      )
    }
  })
  
  output$option_b <- renderUI({
    task <- current_task_data() %>% filter(alt_id == 2)
    if (nrow(task) > 0) {
      tagList(
        p(strong("Salary:"), format_attribute("salary", task$salary)),
        p(strong("Training:"), format_attribute("training", task$training)),
        p(strong("Manager:"), format_attribute("manager", task$manager)),
        p(strong("Work Location:"), format_attribute("flexibility", task$flexibility))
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
  
  # Handle assessment submission
  observeEvent(input$submit_assessment, {
    if (!is.null(input$interesting) && !is.null(input$useful) && !is.null(input$share_employer)) {
      assessment <- tibble(
        student_id = values$student_id,
        interesting = as.numeric(input$interesting),
        useful = as.numeric(input$useful),
        share_employer = as.numeric(input$share_employer),
        comments = input$comments,
        timestamp = Sys.time()
      )
      
      values$assessment_data <- bind_rows(values$assessment_data, assessment)
      values$assessment_complete <- TRUE
      
      showNotification("Assessment submitted! Thank you for participating.", type = "success")
    } else {
      showNotification("Please answer all assessment questions.", type = "error")
    }
  })
  
  # Run analysis when we have data
  model_results <- reactive({
    if (nrow(values$choice_data) >= num_tasks * 2) {
      run_conjoint_analysis(values$choice_data)
    } else {
      NULL
    }
  })
  
  turnover_analysis <- reactive({
    if (!is.null(model_results())) {
      calculate_turnover_costs(model_results())
    } else {
      NULL
    }
  })
  
  # Results plots
  output$importance_plot <- renderPlotly({
    if (!is.null(model_results())) {
      coef_est <- coef(model_results())
      
      importance_data <- tibble(
        attribute = c("Salary", "Training", "Manager Quality", "Flexibility"),
        range = c(
          (max(salary_levels) - min(salary_levels)) * coef_est["salary"],
          (max(training_levels) - min(training_levels)) * coef_est["training"],
          abs(coef_est["manager_good"]),
          max(0, coef_est["flex_hybrid"], coef_est["flex_remote"]) - 
          min(0, coef_est["flex_hybrid"], coef_est["flex_remote"])
        )
      ) %>%
        mutate(importance = 100 * range / sum(range)) %>%
        arrange(desc(importance))
      
      p <- ggplot(importance_data, aes(x = reorder(attribute, importance), y = importance)) +
        geom_col(fill = "#3B82F6") +
        coord_flip() +
        labs(x = NULL, y = "Attribute Importance (%)",
             title = "What Matters Most to Employees?") +
        theme_minimal()
      
      ggplotly(p)
    }
  })
  
  output$wtp_plot <- renderPlotly({
    if (!is.null(model_results())) {
      coef_est <- coef(model_results())
      
      wtp_data <- tibble(
        attribute_level = c("Good Manager", "Hybrid Work", "Remote Work", "Training ($1K)"),
        wtp_k = c(
          coef_est["manager_good"]/coef_est["salary"],
          coef_est["flex_hybrid"]/coef_est["salary"],
          coef_est["flex_remote"]/coef_est["salary"],
          coef_est["training"]/coef_est["salary"]
        )
      )
      
      p <- ggplot(wtp_data, aes(x = reorder(attribute_level, wtp_k), y = wtp_k)) +
        geom_col(fill = "#10B981") +
        coord_flip() +
        labs(x = NULL, y = "Willingness-to-pay (in $K salary equivalent)",
             title = "What Are Non-Monetary Benefits Worth?") +
        theme_minimal()
      
      ggplotly(p)
    }
  })
  
  output$scenarios_table <- DT::renderDataTable({
    if (!is.null(turnover_analysis())) {
      scenarios <- turnover_analysis() %>%
        select(scenario, new_turnover_rate, total_investment, turnover_savings, net_benefit) %>%
        mutate(
          new_turnover_rate = round(new_turnover_rate * 100, 1),
          total_investment = round(total_investment / 1000, 1),
          turnover_savings = round(turnover_savings / 1000, 1),
          net_benefit = round(net_benefit / 1000, 1)
        ) %>%
        rename(
          Scenario = scenario,
          `New Turnover Rate (%)` = new_turnover_rate,
          `Investment ($M)` = total_investment,
          `Turnover Savings ($M)` = turnover_savings,
          `Net Benefit ($M)` = net_benefit
        )
      
      DT::datatable(scenarios, options = list(pageLength = 10, dom = 't'))
    }
  })
  
  output$roi_plot <- renderPlotly({
    if (!is.null(turnover_analysis())) {
      scenarios <- turnover_analysis()
      
      p <- ggplot(scenarios, aes(x = reorder(scenario, net_benefit), y = net_benefit/1000)) +
        geom_col(aes(fill = net_benefit > 0)) +
        coord_flip() +
        scale_fill_manual(values = c("FALSE" = "#EF4444", "TRUE" = "#10B981"), guide = "none") +
        labs(x = NULL, y = "Net Benefit ($M)",
             title = "ROI of Different Employee Programs",
             subtitle = "Positive values = cost savings exceed investment") +
        theme_minimal()
      
      ggplotly(p)
    }
  })
  
  # Assessment plots (these would show class-wide results in a real implementation)
  output$interesting_plot <- renderPlotly({
    # For demo, show sample distribution
    sample_data <- tibble(
      rating = 1:5,
      count = c(2, 5, 8, 12, 8)
    )
    
    p <- ggplot(sample_data, aes(x = rating, y = count)) +
      geom_col(fill = "#3B82F6") +
      scale_x_continuous(breaks = 1:5, labels = c("Very boring", "Boring", "Neutral", "Interesting", "Very interesting")) +
      labs(x = "Rating", y = "Number of Students", title = "Exercise Interest Level") +
      theme_minimal() +
      theme(axis.text.x = element_text(angle = 45, hjust = 1))
    
    ggplotly(p)
  })
  
  output$useful_plot <- renderPlotly({
    sample_data <- tibble(
      rating = 1:5,
      count = c(1, 3, 6, 15, 10)
    )
    
    p <- ggplot(sample_data, aes(x = rating, y = count)) +
      geom_col(fill = "#10B981") +
      scale_x_continuous(breaks = 1:5, labels = c("Very useless", "Useless", "Neutral", "Useful", "Very useful")) +
      labs(x = "Rating", y = "Number of Students", title = "Exercise Usefulness") +
      theme_minimal() +
      theme(axis.text.x = element_text(angle = 45, hjust = 1))
    
    ggplotly(p)
  })
  
  output$share_plot <- renderPlotly({
    sample_data <- tibble(
      rating = 1:5,
      count = c(0, 2, 4, 12, 17)
    )
    
    p <- ggplot(sample_data, aes(x = rating, y = count)) +
      geom_col(fill = "#F59E0B") +
      scale_x_continuous(breaks = 1:5, labels = c("Definitely no", "Probably no", "Not sure", "Probably yes", "Definitely yes")) +
      labs(x = "Rating", y = "Number of Students", title = "Would Share with Employer") +
      theme_minimal() +
      theme(axis.text.x = element_text(angle = 45, hjust = 1))
    
    ggplotly(p)
  })
  
  output$comments_table <- DT::renderDataTable({
    sample_comments <- tibble(
      Student = paste0("Student_", 1:5),
      Comments = c(
        "Really eye-opening to see how preferences translate to business value",
        "I didn't realize how expensive turnover really is",
        "This would be valuable for any company to understand their employees",
        "The training vs salary trade-off was interesting to think about",
        "Great way to connect HR decisions to financial outcomes"
      )
    )
    
    DT::datatable(sample_comments, options = list(pageLength = 10, dom = 't'))
  })
}

# Run the application
shinyApp(ui = ui, server = server)
