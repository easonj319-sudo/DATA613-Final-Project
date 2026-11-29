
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
  
  tabsetPanel(
    
    tabPanel(
      "Overview",
      h3("Project Overview")
    ),
    
    tabPanel(
      "Exploratory Data Analysis",
      h3("Exploratory Data Analysis")
    ),
    
    tabPanel(
      "Statistical Analysis",
      h3("Statistical Analysis")
    ),
    
    tabPanel(
      "Data and Ethics",
      h3("Data Source and Ethical Considerations")
    )
    
  )
)

# Server logic
server <- function(input, output, session) {
  
}

# Run the application
shinyApp(ui = ui, server = server)

