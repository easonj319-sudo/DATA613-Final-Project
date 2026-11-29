
# DATA 613 Final Project
# U.S. Respiratory Disease Transmission Explorer

library(shiny)
library(tidyverse)
library(bslib)

# Load cleaned CDC data
respiratory_data <- read_csv(
  "respiratory_clean.csv",
  col_types = cols(state_code = col_character()),
  show_col_types = FALSE
)

# User interface
ui <- fluidPage(
  
  theme = bs_theme(
    version = 5,
    bootswatch = "flatly"
  ),
  
  titlePanel("U.S. Respiratory Disease Transmission Explorer"),
  
  p("DATA 613 Final Project | Fall 2026"),
  
  tags$hr(),
  
  sidebarLayout(
    
    # Sidebar filters
    sidebarPanel(
      
      h4("Data Filters"),
      
      selectInput(
        "states",
        "Select States:",
        choices = sort(unique(respiratory_data$state_name)),
        selected = "Maryland",
        multiple = TRUE
      ),
      
      checkboxGroupInput(
        "diseases",
        "Select Diseases:",
        choices = c("COVID-19", "Influenza", "RSV"),
        selected = c("COVID-19", "Influenza", "RSV")
      ),
      
      dateRangeInput(
        "dates",
        "Select Date Range:",
        start = min(respiratory_data$target_date),
        end = max(respiratory_data$target_date),
        min = min(respiratory_data$target_date),
        max = max(respiratory_data$target_date)
      ),
      
      tags$hr(),
      
      h4("Data Summary"),
      
      textOutput("record_count"),
      
      textOutput("valid_count"),
      
      tags$hr(),
      
      helpText("Data Source: CDC"),
      
      width = 3
    ),
    
    # Main content
    mainPanel(
      
      tabsetPanel(
        
        # Overview tab
        tabPanel(
          "Overview",
          
          h3("Project Overview"),
          
          p("This application explores respiratory disease
             transmission trends across the United States
             using publicly available CDC data."),
          
          p("The project focuses on COVID-19, Influenza,
             and Respiratory Syncytial Virus (RSV)."),
          
          tags$hr(),
          
          h4("Research Questions"),
          
          tags$ol(
            tags$li("How do transmission trends differ across diseases?"),
            tags$li("Which disease has the highest estimated Rt?"),
            tags$li("How do transmission trends change over time?"),
            tags$li("How do transmission trends differ across states?"),
            tags$li("How frequently do transmission categories change?")
          ),
          
          tags$hr(),
          
          h4("Understanding Rt"),
          
          p("Rt represents the time-varying reproduction number."),
          
          tags$ul(
            tags$li("Rt > 1: Transmission is increasing."),
            tags$li("Rt = 1: Transmission is stable."),
            tags$li("Rt < 1: Transmission is decreasing.")
          ),
          
          p("Rt estimates describe transmission trends,
             not actual infection counts or disease severity."),
          
          tags$hr(),
          
          h4("Project Team"),
          
          tags$ul(
            tags$li("Alexander DePamphilis"),
            tags$li("Boubacar Bah"),
            tags$li("Guanhao Jing")
          ),
          
          h4("Data Source"),
          
          tags$a(
            "CDC Epidemic Trends and Rt Dataset",
            href = "https://data.cdc.gov/d/ahfs-x44r",
            target = "_blank"
          )
        ),
        
        # Exploratory Data Analysis tab
        tabPanel(
          "Exploratory Data Analysis",
          h3("Exploratory Data Analysis")
        ),
        
        # Statistical Analysis tab
        tabPanel(
          "Statistical Analysis",
          h3("Statistical Analysis")
        ),
        
        # Data and Ethics tab
        tabPanel(
          "Data and Ethics",
          h3("Data Source and Ethical Considerations")
        )
        
      ),
      
      width = 9
    )
  )
)


# Server logic
server <- function(input, output, session) {
  
  # Reactive data filtering
  filtered_data <- reactive({
    
    respiratory_data %>%
      filter(
        state_name %in% input$states,
        disease %in% input$diseases,
        target_date >= input$dates[1],
        target_date <= input$dates[2]
      )
    
  })
  
  # Display the number of selected records
  output$record_count <- renderText({
    
    paste(
      "Selected records:",
      format(nrow(filtered_data()), big.mark = ",")
    )
    
  })
  
  # Display the number of valid Rt estimates
  output$valid_count <- renderText({
    
    paste(
      "Valid Rt estimates:",
      format(
        sum(!is.na(filtered_data()$median)),
        big.mark = ","
      )
    )
    
  })
  
}


# Run the application
shinyApp(ui = ui, server = server)
