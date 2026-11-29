# DATA 613/413 Final Project
# U.S. Respiratory Disease Transmission Explorer

library(shiny)
library(tidyverse)
library(bslib)
library(lubridate)
library(mgcv)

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
                  an absence of disease transmission.")
      ),
      
      # Statistical Analysis tab
      tabPanel(
        "Statistical Analysis",
        h3("Statistical Analysis"),
        p(
          "These summaries and tests dynamically respond to your sidebar filters ",
          "(states, diseases, and date range). Rt measures relative transmission ",
          "growth over time rather than total case counts or severity."
        ),
        tags$hr(),
        
        # Q1 & Q2: Diseases comparison
        h4("Q1 & Q2: Differences Across Diseases & Highest Estimated Rt"),
        p(
          "Summarizes mean, SD, median, IQR, peak Rt, and mean p_growing by disease, ",
          "and tests whether daily median Rt differs significantly across selected diseases."
        ),
        tableOutput("stat_disease_summary"),
        verbatimTextOutput("stat_disease_kw"),
        tableOutput("stat_disease_pairwise"),
        tags$hr(),
        
        # Q3: transmission trends
        h4("Q3: Transmission Trends Over Time"),
        p(
          "Fits a generalized additive model (GAM) with a cyclic day-of-year spline ",
          "to evaluate seasonal variation in median Rt across the selected window."
        ),
        plotOutput("stat_time_plot", height = "420px"),
        verbatimTextOutput("stat_time_model"),
        
        tags$hr(),
        # Q4: Difference across states
        h4("Q4: Differences Across States"),
        p(
          "Compares median Rt, IQR, and peak Rt across states and runs a ",
          "Kruskal-Wallis test when two or more states are selected."
        ),
        verbatimTextOutput("stat_state_kw"),
        tableOutput("stat_state_summary"),
        
        tags$hr(),
        
        # Q5: Frequency of transmission category changes
        h4("Q5: Frequency of Transmission Category Changes"),
        p(
          "Counts consecutive changes in transmission category within each state and ",
          "disease (excluding NA and 'Not Estimated') and reports switches per 100 valid days."
        ),
        tableOutput("stat_transition_table"),
        plotOutput("stat_transition_plot", height = "400px")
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

stat_valid_data <- reactive({
  req(filtered_data())
  filtered_data() %>%
    filter(!is.na(median))
})

# Q1 and Q2: disease summary
output$stat_disease_summary <- renderTable({
  df <- stat_valid_data()
  validate(need(nrow(df) > 0, "No valid Rt estimates for the selected filters."))
  
  df %>%
    group_by(disease) %>%
    summarise(
      n_valid = n(),
      mean_rt = mean(median),
      sd_rt = sd(median),
      median_rt = median(median),
      iqr_rt = IQR(median),
      peak_rt = max(median),
      peak_date = as.character(target_date[which.max(median)][1]),
      mean_p_growing = if ("p_growing" %in% names(df)) {
        mean(p_growing, na.rm = TRUE)
      } else {
        NA_real_
      },
      .groups = "drop"
    ) %>%
    arrange(desc(peak_rt))
}, digits = 3)

# Q1: Kruskal-Wallis test across diseases
output$stat_disease_kw <- renderPrint({
  df <- stat_valid_data()
  validate(need(nrow(df) > 0, "No valid Rt estimates available."))
  if (n_distinct(df$disease) < 2) {
    cat("Select at least 2 diseases to run a Kruskal-Wallis test across diseases.\n")
  } else {
    print(kruskal.test(median ~ disease, data = df))
  }
})

# Q1: Pairwise Wilcoxon post-hoc comparisons
output$stat_disease_pairwise <- renderTable({
  df <- stat_valid_data()
  validate(need(n_distinct(df$disease) >= 2, NULL))
  pw <- pairwise.wilcox.test(
    x = df$median,
    g = df$disease,
    p.adjust.method = "BH"
  )
  
  as.data.frame(as.table(pw$p.value), stringsAsFactors = FALSE) %>%
    filter(!is.na(Freq)) %>%
    rename(
      disease_1 = Var1,
      disease_2 = Var2,
      adj_p_value = Freq
    )
}, digits = 4)

# Helper: fit cyclic seasonal GAM for Q3
stat_seasonal_gam <- reactive({
  df <- stat_valid_data() %>%
    mutate(
      disease = factor(disease),
      doy = lubridate::yday(target_date)
    )
  
  validate(
    need(
      nrow(df) >= 15 && n_distinct(df$doy) >= 6,
      "Not enough observations across distinct calendar days to fit seasonal curve."
    )
  )
  
  k_val <- min(12, max(4, n_distinct(df$doy) - 1))
  
  if (n_distinct(df$disease) >= 2) {
    mgcv::gam(
      median ~ disease + s(doy, by = disease, bs = "cc", k = k_val),
      data = df,
      knots = list(doy = c(0.5, 366.5)),
      method = "REML"
    )
  } else {
    mgcv::gam(
      median ~ s(doy, bs = "cc", k = k_val),
      data = df,
      knots = list(doy = c(0.5, 366.5)),
      method = "REML"
    )
  }
})

# Q3: Seasonal curve plot
output$stat_time_plot <- renderPlot({
  gam_fit <- stat_seasonal_gam()
  df <- stat_valid_data()
  
  grid_df <- expand_grid(
    disease = factor(unique(df$disease), levels = levels(factor(df$disease))),
    doy = seq(1, 365, by = 1)
  )
  
  preds <- predict(gam_fit, newdata = grid_df, se.fit = TRUE)
  
  plot_df <- grid_df %>%
    mutate(
      disease = as.character(disease),
      fit = as.numeric(preds$fit),
      se = as.numeric(preds$se.fit),
      lower = fit - 1.96 * se,
      upper = fit + 1.96 * se,
      approx_date = as.Date(doy - 1, origin = "2024-01-01")
    )
  
  ggplot(plot_df, aes(x = approx_date, y = fit, color = disease, fill = disease)) +
    geom_hline(yintercept = 1, linetype = "dashed", color = "gray40") +
    geom_ribbon(aes(ymin = lower, ymax = upper), alpha = 0.15, color = NA) +
    geom_line(linewidth = 1) +
    scale_x_date(date_labels = "%b", date_breaks = "1 month") +
    scale_color_manual(
      values = c("COVID-19" = "#D55E00", "Influenza" = "#0072B2", "RSV" = "#009E73")
    ) +
    scale_fill_manual(
      values = c("COVID-19" = "#D55E00", "Influenza" = "#0072B2", "RSV" = "#009E73")
    ) +
    labs(
      title = "Seasonal Pattern in Median Rt Across Calendar Year",
      x = "Month of Year",
      y = "Predicted Median Rt",
      color = "Disease",
      fill = "Disease",
      caption = "GAM cyclic day-of-year smooth (approximate 95% CI)"
    ) +
    theme_minimal(base_size = 13) +
    theme(legend.position = "bottom", plot.title = element_text(face = "bold"))
})
# Q3: GAM model output
output$stat_time_model <- renderPrint({
  print(summary(stat_seasonal_gam()))
})

# Q4: Kruskal-Wallis test across states
output$stat_state_kw <- renderPrint({
  df <- stat_valid_data()
  validate(need(nrow(df) > 0, "No valid Rt estimates available."))
  
  if (n_distinct(df$state_name) < 2) {
    cat("Select at least 2 states in the sidebar to test differences across states.\n")
  } else {
    print(kruskal.test(median ~ state_name, data = df))
  }
})

# Q4: Summary table by state and disease
output$stat_state_summary <- renderTable({
  df <- stat_valid_data()
  validate(need(nrow(df) > 0, "No valid Rt estimates available."))
  
  df %>%
    group_by(state_name, disease) %>%
    summarise(
      n_valid = n(),
      median_rt = median(median),
      iqr_rt = IQR(median),
      peak_rt = max(median),
      .groups = "drop"
    ) %>%
    arrange(state_name, disease)
}, digits = 3)

# Q5: Transmission category transition frequency
stat_transitions <- reactive({
  req(filtered_data())
  filtered_data() %>%
    filter(!is.na(category), category != "Not Estimated") %>%
    arrange(state_name, disease, target_date) %>%
    group_by(state_name, disease) %>%
    summarise(
      valid_days = n(),
      category_switches = sum(as.character(category) != lag(as.character(category)), na.rm = TRUE),
      switches_per_100_days = if_else(
        valid_days > 1,
        (category_switches / (valid_days - 1)) * 100,
        NA_real_
      ),
      .groups = "drop"
    )
})

output$stat_transition_table <- renderTable({
  tdf <- stat_transitions()
  validate(need(nrow(tdf) > 0, "No valid category records for the selected filters."))
  tdf %>% arrange(state_name, disease)
}, digits = 2)

output$stat_transition_plot <- renderPlot({
  tdf <- stat_transitions() %>% filter(!is.na(switches_per_100_days))
  validate(need(nrow(tdf) > 0, "Not enough category observations to plot switch rates."))
  
  ggplot(tdf, aes(x = disease, y = switches_per_100_days, fill = disease)) +
    geom_col(width = 0.6, alpha = 0.85) +
    facet_wrap(~ state_name) +
    scale_fill_manual(
      values = c("COVID-19" = "#D55E00", "Influenza" = "#0072B2", "RSV" = "#009E73")
    ) +
    labs(
      title = "Transmission Category Switches per 100 Valid Days",
      x = "Disease",
      y = "Switches per 100 Valid Days",
      caption = "Excludes NA and 'Not Estimated' categories"
    ) +
    theme_minimal(base_size = 13) +
    theme(legend.position = "none", plot.title = element_text(face = "bold"))
})
}

# Run the application
shinyApp(ui = ui, server = server)