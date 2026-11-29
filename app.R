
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
          
          h3("Exploratory Data Analysis"),
          
          h4("Rt Transmission Trends Over Time"),
          
          p("Explore how respiratory disease transmission
             changes across selected states and time periods."),
          
          plotOutput("trend_plot", height = "500px"),
          
          helpText("The shaded areas represent 95% uncertainty
                    intervals. The dashed line represents Rt = 1."),
          
          tags$hr(),
          
          h4("Mean Rt by Disease and State"),
          
          p("Compare average estimated Rt values across
             selected diseases and states."),
          
          plotOutput("mean_rt_plot", height = "450px"),
          
          helpText("Missing Rt estimates are excluded.
                    Sample sizes are displayed below the mean values.
                    Diseases may have different data availability,
                    so comparisons should be interpreted cautiously."),
          
          tags$hr(),
          
          h4("Distribution of Rt Estimates"),
          
          p("Compare the median, variability, and distribution
             of estimated Rt values across diseases and states."),
          
          plotOutput("boxplot_rt", height = "450px"),
          
          helpText("Each box represents the middle 50% of
                    available daily Rt estimates. The horizontal
                    line inside each box represents the median.
                    Points beyond the whiskers indicate potential
                    outliers. Missing estimates are excluded."),
          
          tags$hr(),
          
          h4("Transmission Category Distribution"),
          
          p("Compare the proportions of transmission categories
             across selected diseases, states, and time periods."),
          
          plotOutput("category_plot", height = "450px"),
          
          helpText("Each bar represents 100% of the selected
                    daily records for a disease and state.
                    Not Estimated indicates that an estimate
                    was not available and does not imply
                    an absence of disease transmission."),
          
          tags$hr(),
          
          # Descriptive statistics
          h4("Descriptive Statistics"),
          
          p("Summary statistics for the selected states,
             diseases, and date range."),
          
          div(
            style = "overflow-x: auto;",
            tableOutput("summary_table")
          ),
          
          helpText("Numerical statistics are calculated using
                    available Rt estimates only. Missing percentages
                    are calculated using all selected records.
                    NA indicates insufficient or unavailable data.")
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
  
  # Rt transmission trends over time
  output$trend_plot <- renderPlot({
    
    plot_data <- filtered_data() %>%
      arrange(state_name, disease, target_date) %>%
      group_by(state_name, disease) %>%
      mutate(
        segment = cumsum(
          is.na(median) |
            coalesce(
              as.numeric(target_date - lag(target_date)) > 1,
              FALSE
            )
        )
      ) %>%
      ungroup()
    
    validate(
      need(
        any(!is.na(plot_data$median)),
        "No valid Rt estimates for the selected filters."
      )
    )
    
    ggplot(
      plot_data,
      aes(
        x = target_date,
        y = median,
        color = disease,
        fill = disease,
        group = interaction(disease, segment)
      )
    ) +
      geom_ribbon(
        aes(ymin = lower_95, ymax = upper_95),
        alpha = 0.15,
        color = NA,
        na.rm = TRUE
      ) +
      geom_line(
        linewidth = 0.9,
        na.rm = TRUE
      ) +
      geom_point(
        size = 0.8,
        na.rm = TRUE
      ) +
      geom_hline(
        yintercept = 1,
        linetype = "dashed",
        color = "gray40"
      ) +
      facet_wrap(~ state_name) +
      scale_color_manual(
        values = c(
          "COVID-19" = "#D55E00",
          "Influenza" = "#0072B2",
          "RSV" = "#009E73"
        )
      ) +
      scale_fill_manual(
        values = c(
          "COVID-19" = "#D55E00",
          "Influenza" = "#0072B2",
          "RSV" = "#009E73"
        )
      ) +
      labs(
        title = "Respiratory Disease Transmission Trends",
        x = "Date",
        y = "Estimated Rt",
        color = "Disease",
        fill = "Disease",
        caption = "Source: CDC Epidemic Trends and Rt"
      ) +
      theme_minimal(base_size = 13) +
      theme(
        legend.position = "bottom",
        plot.title = element_text(face = "bold")
      )
    
  })
  
  # Mean Rt comparison by disease and state
  output$mean_rt_plot <- renderPlot({
    
    mean_data <- filtered_data() %>%
      filter(!is.na(median)) %>%
      group_by(state_name, disease) %>%
      summarise(
        mean_rt = mean(median),
        n = n(),
        .groups = "drop"
      )
    
    validate(
      need(
        nrow(mean_data) > 0,
        "No valid Rt estimates for the selected filters."
      )
    )
    
    ggplot(
      mean_data,
      aes(
        x = disease,
        y = mean_rt,
        fill = disease
      )
    ) +
      geom_col(
        width = 0.65,
        alpha = 0.85
      ) +
      geom_hline(
        yintercept = 1,
        linetype = "dashed",
        color = "gray40"
      ) +
      geom_text(
        aes(
          label = paste0(
            sprintf("%.3f", mean_rt),
            "\n(n = ", n, ")"
          )
        ),
        vjust = -0.3,
        size = 3.5
      ) +
      facet_wrap(~ state_name) +
      scale_fill_manual(
        values = c(
          "COVID-19" = "#D55E00",
          "Influenza" = "#0072B2",
          "RSV" = "#009E73"
        )
      ) +
      scale_y_continuous(
        expand = expansion(mult = c(0, 0.18))
      ) +
      labs(
        title = "Mean Rt by Disease and State",
        x = "Disease",
        y = "Mean Estimated Rt",
        fill = "Disease",
        caption = "Source: CDC Epidemic Trends and Rt"
      ) +
      theme_minimal(base_size = 13) +
      theme(
        legend.position = "none",
        plot.title = element_text(face = "bold")
      )
    
  })
  
  # Distribution of Rt estimates
  output$boxplot_rt <- renderPlot({
    
    box_data <- filtered_data() %>%
      filter(!is.na(median))
    
    validate(
      need(
        nrow(box_data) > 0,
        "No valid Rt estimates for the selected filters."
      )
    )
    
    ggplot(
      box_data,
      aes(
        x = disease,
        y = median,
        fill = disease
      )
    ) +
      geom_boxplot(
        width = 0.6,
        alpha = 0.75,
        outlier.shape = 16,
        outlier.size = 2,
        outlier.alpha = 0.6
      ) +
      geom_hline(
        yintercept = 1,
        linetype = "dashed",
        color = "gray40"
      ) +
      facet_wrap(~ state_name) +
      scale_fill_manual(
        values = c(
          "COVID-19" = "#D55E00",
          "Influenza" = "#0072B2",
          "RSV" = "#009E73"
        )
      ) +
      labs(
        title = "Distribution of Rt Estimates by Disease",
        x = "Disease",
        y = "Estimated Rt",
        fill = "Disease",
        caption = "Source: CDC Epidemic Trends and Rt"
      ) +
      theme_minimal(base_size = 13) +
      theme(
        legend.position = "none",
        plot.title = element_text(face = "bold")
      )
    
  })
  
  # Transmission category distribution
  output$category_plot <- renderPlot({
    
    category_data <- filtered_data() %>%
      mutate(
        category = coalesce(category, "Not Estimated"),
        category = factor(
          category,
          levels = c(
            "Growing",
            "Likely Growing",
            "Not Changing",
            "Likely Declining",
            "Declining",
            "Not Estimated"
          )
        )
      ) %>%
      count(state_name, disease, category, name = "n") %>%
      group_by(state_name, disease) %>%
      mutate(
        proportion = n / sum(n),
        label = if_else(
          proportion >= 0.05,
          scales::percent(proportion, accuracy = 1),
          ""
        )
      ) %>%
      ungroup()
    
    validate(
      need(
        nrow(category_data) > 0,
        "No records available for the selected filters."
      )
    )
    
    ggplot(
      category_data,
      aes(
        x = disease,
        y = proportion,
        fill = category
      )
    ) +
      geom_col(
        width = 0.65,
        color = "white",
        linewidth = 0.3
      ) +
      geom_text(
        aes(label = label),
        position = position_stack(vjust = 0.5),
        size = 3.5,
        color = "black"
      ) +
      facet_wrap(~ state_name) +
      scale_fill_manual(
        values = c(
          "Growing" = "#D73027",
          "Likely Growing" = "#FC8D59",
          "Not Changing" = "#E9C46A",
          "Likely Declining" = "#91CF60",
          "Declining" = "#1A9850",
          "Not Estimated" = "#BDBDBD"
        ),
        drop = FALSE
      ) +
      scale_y_continuous(
        labels = scales::label_percent(),
        breaks = seq(0, 1, 0.25),
        expand = expansion(mult = c(0, 0.02))
      ) +
      labs(
        title = "Transmission Category Distribution",
        x = "Disease",
        y = "Percentage of Daily Records",
        fill = "Transmission Category",
        caption = "Source: CDC Epidemic Trends and Rt"
      ) +
      theme_minimal(base_size = 13) +
      theme(
        legend.position = "bottom",
        plot.title = element_text(face = "bold")
      ) +
      guides(
        fill = guide_legend(nrow = 2, byrow = TRUE)
      )
    
  })
  
  # Descriptive statistics table
  output$summary_table <- renderTable({
    
    data <- filtered_data()
    
    validate(
      need(
        nrow(data) > 0,
        "No records available for the selected filters."
      )
    )
    
    data %>%
      group_by(state_name, disease) %>%
      summarise(
        Total = n(),
        Valid = sum(!is.na(median)),
        Missing = sum(is.na(median)),
        Missing_Pct = 100 * Missing / Total,
        
        Mean = if (Valid > 0)
          mean(median, na.rm = TRUE) else NA_real_,
        
        Median = if (Valid > 0)
          median(median, na.rm = TRUE) else NA_real_,
        
        SD = if (Valid > 1)
          sd(median, na.rm = TRUE) else NA_real_,
        
        Min = if (Valid > 0)
          min(median, na.rm = TRUE) else NA_real_,
        
        Max = if (Valid > 0)
          max(median, na.rm = TRUE) else NA_real_,
        
        IQR = if (Valid > 0)
          IQR(median, na.rm = TRUE) else NA_real_,
        
        .groups = "drop"
      ) %>%
      mutate(
        Missing_Pct = paste0(
          sprintf("%.1f", Missing_Pct), "%"
        )
      ) %>%
      rename(
        State = state_name,
        Disease = disease,
        `Missing %` = Missing_Pct,
        `Mean Rt` = Mean,
        `Median Rt` = Median
      ) %>%
      arrange(State, Disease)
    
  },
  striped = TRUE,
  bordered = TRUE,
  hover = TRUE,
  spacing = "s",
  digits = 3,
  na = "NA",
  width = "100%"
  )
  
}

# Run the application
shinyApp(ui = ui, server = server)
