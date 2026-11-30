# DATA 613/413 Final Project
# U.S. Respiratory Disease Transmission Explorer

library(shiny)
library(tidyverse)
library(bslib)
library(lubridate)
library(mgcv)
library(DT)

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

tags$head(tags$style(HTML("
  body { background: #f2f6f8; color: #233747; }
  .app-header { background: #203b52; color: white; padding: 24px 28px;
    margin: 16px 0 22px; border-radius: 12px; }
  .app-header h1 { font-size: clamp(24px, 3vw, 34px); margin: 0 0 8px; font-weight: 600; }
  .app-header p { margin: 0; color: #d7e7ef; }
  .well { background: white; border: 1px solid #dbe5eb; border-radius: 12px;
    padding: 20px; box-shadow: 0 2px 8px rgba(32,59,82,.05); }
  .app-main { background: white; border: 1px solid #dbe5eb; border-radius: 12px;
    padding: 20px; min-width: 0; box-shadow: 0 2px 8px rgba(32,59,82,.05); }
  .nav-tabs { gap: 4px; margin-bottom: 20px; }
  .nav-tabs .nav-link { color: #24556b; font-weight: 600; border-radius: 7px 7px 0 0; }
  .nav-tabs .nav-link.active { color: #fff; background: #24556b; border-color: #24556b; }
  .tab-content h3 { color: #203b52; font-weight: 600; margin: 10px 0 18px; }
  .tab-content h4 { color: #24556b; font-weight: 600; margin-top: 18px; }
  .tab-content p { line-height: 1.6; }
  .tab-content hr { border-color: #c9d9e2; margin: 24px 0; }
  .tab-content pre { background: #f4f7fa; border: 1px solid #dbe5eb; padding: 12px; }
  #record_count, #valid_count { font-weight: 600; padding: 3px 0; }
  .shiny-plot-output { margin: 10px 0; }
  .btn-primary { background: #24556b; border-color: #24556b; }
  @media (max-width: 767px) { .app-header { padding: 18px; } .app-main { padding: 12px; } }
"))),

div(class = "app-header",
    h1("U.S. Respiratory Disease Transmission Explorer"),
    p("DATA 613 Final Project | Fall 2026")),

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
    
    div(class = "app-main", tabsetPanel(
      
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
        h3("Statistical Analysis"),
        p(
          "These summaries and analyses dynamically respond to your sidebar filters ",
          "(states, diseases, and date range). Rt measures relative transmission ",
          "growth over time rather than total case counts or severity."
        ),
        tags$hr(),
        
        # Q1 & Q2: Diseases comparison
        h4("Q1 & Q2: Differences Across Diseases & Highest Estimated Rt"),
        p(
          "Summarizes mean, SD, median, IQR, peak Rt, and mean p_growing by disease, ",
          "and compares diseases on matching state-date records. Comparisons are descriptive, not significance tests."
        ),
        tableOutput("stat_disease_summary"),
        verbatimTextOutput("stat_disease_kw"),
        div(style = "overflow-x: auto;", tableOutput("stat_disease_pairwise")),
        tags$hr(),
        
        # Q3: transmission trends
        h4("Q3: Transmission Trends Over Time"),
        p(
          "Fits a separate descriptive GAM to log Rt for each state and disease. ",
          "Curves are restricted to observed dates; the available data cannot establish annual seasonality."
        ),
        plotOutput("stat_time_plot", height = "420px"),
        verbatimTextOutput("stat_time_model"),
        
        tags$hr(),
        # Q4: Difference across states
        h4("Q4: Differences Across States"),
        p(
          "Compares median Rt, IQR, and peak Rt across states and calculates ",
          "pairwise differences on matching disease-date records."
        ),
        verbatimTextOutput("stat_state_kw"),
        tableOutput("stat_state_summary"),
        
        tags$hr(),
        
        # Q5: Frequency of transmission category changes
        h4("Q5: Frequency of Transmission Category Changes"),
        p(
          "Counts consecutive changes in transmission category within each state and ",
          "disease, using only adjacent calendar days with valid categories. Rates are per 100 eligible day pairs."
        ),
        tableOutput("stat_transition_table"),
        plotOutput("stat_transition_plot", height = "400px")
      ),
      
      # Interactive data explorer tab
      tabPanel(
        "Data Explorer",
        h3("Interactive Data Explorer"),
        p("Explore cleaned daily CDC records using the sidebar filters. Search, sort, and browse the table below."),
        helpText("Blank numerical cells indicate unavailable estimates, not zero values."),
        downloadButton("download_csv", "Download CSV", class = "btn-primary"),
        helpText("Downloads all records matching the sidebar filters, including records on other pages. Table search and sorting do not affect the CSV."),
        DT::DTOutput("explorer_table")
      ),

      # Data and Ethics tab
      tabPanel(
        "Data and Ethics",
        h3("Data Source and Ethical Considerations"),
        tags$hr(),
        
        h4("1. Data Source"),
        p("This application uses publicly available, aggregated respiratory disease
           transmission estimates from the Centers for Disease Control and Prevention
           (CDC) Epidemic Trends and Rt dataset. The dataset covers COVID-19,
           Influenza, and Respiratory Syncytial Virus (RSV) across all 50 U.S. states
           and Washington, D.C., with target dates spanning August 5 to November 17,
           2026."),
        p(
          "Original dataset portal: ",
          tags$a(
            "CDC Epidemic Trends and Rt Dataset",
            href = "https://data.cdc.gov/d/ahfs-x44r",
            target = "_blank"
          )
        ),
        
        tags$hr(),
        
        h4("2. Data Collection"),
        p("The full CDC dataset contains approximately 4.3 million records across
           national, state, and local geographic levels. To focus on state-level
           transmission comparisons and keep the application responsive, we used the
           CDC API to extract state-level records only, resulting in 68,697 raw
           records across 16 variables stored in respiratory_raw.csv."),
        
        tags$hr(),
        
        h4("3. Data Cleaning and Preparation"),
        p("Data cleaning and preparation were performed reproducibly in R using
           tidyverse packages, as documented in data_cleaning.R. We standardized
           origin_date and target_date formats, zero-padded two-digit state FIPS
           codes, and removed records missing essential identifiers. Because the CDC
           publishes multiple model runs across different origin dates for the same
           target date, we grouped observations by state, disease, and target date
           and retained only the most recent estimate based on origin_date to avoid
           counting duplicate estimates for the same observation."),
        p("The final cleaned dataset retains 11 relevant variables while preserving
           missing Rt estimates, transmission categories, and 95% uncertainty
           intervals. This process reduced the dataset from 68,697 raw records to
           16,065 unique state-disease-date records, which are stored in
           respiratory_clean.csv and verified to contain no duplicate records."),
        
        tags$hr(),
        
        h4("4. Missing Data"),
        p("Of the 16,065 total records in the cleaned dataset, 9,316 (58.0%) have
           valid numerical Rt estimates and 6,749 (42.0%) are missing numerical Rt
           values. Missing estimates are excluded from numerical calculations, trend
           lines, and smoothed curves, but are retained for transmission category
           distributions and data availability summaries."),
        p("Records labeled as Not Estimated indicate that a numerical estimate
           was unavailable, not zero
           transmission or the absence of disease. Because data availability varies
           across diseases, states, and time periods, cross-group comparisons should
           be interpreted with caution."),
        
        tags$hr(),
        
        h4("5. Data and Statistical Limitations"),
        p("Estimated Rt values describe the direction and pace of transmission
           dynamics rather than actual infection counts, hospitalization rates, or
           disease severity. Because Rt values are model-based estimates, they carry
           statistical uncertainty and may be affected by reporting lags and changes
           in healthcare-seeking behavior."),
        p("Consecutive daily Rt observations within a state and disease are
           temporally dependent, so disease and state comparisons use matched
           records and are descriptive rather than inferential. Generalized Additive
           Model (GAM) curves are restricted strictly to observed dates to avoid
           unsupported extrapolation, and the available observation window is
           insufficient to establish annual seasonality. In addition, transmission
           category changes are calculated only between consecutive calendar days
           that both have valid categories."),
        
        tags$hr(),
        
        h4("6. Ethical Considerations"),
        p("The dataset is publicly released by the CDC in aggregated state-level
           form and contains no personally identifiable information or individual
           patient records. Missing values, sample sizes, and 95% uncertainty
           intervals are presented transparently so users can evaluate data
           reliability alongside point estimates."),
        p("Users should acknowledge data limitations and potential reporting biases
           while avoiding misleading interpretations, unsupported causal claims, or
           exaggerated conclusions. This application is intended strictly for
           educational and research exploration and should not be used as medical
           advice or clinical guidance."),
        
        tags$hr(),
        
        h4("7. References"),
        p(
          "Centers for Disease Control and Prevention (2026). ",
          tags$a(
            "CDC Epidemic Trends and Rt Dataset",
            href = "https://data.cdc.gov/d/ahfs-x44r",
            target = "_blank"
          ),
          " | ",
          tags$a(
            "CDC Current Epidemic Trends",
            href = "https://www.cdc.gov/cfa-modeling-and-forecasting/rt-estimates/index.html",
            target = "_blank"
          ),
          " | ",
          tags$a(
            "CDC Behind the Model",
            href = "https://www.cdc.gov/cfa-behind-the-model/php/data-research/rt-estimates/index.html",
            target = "_blank"
          )
        )
      )
      
    )),
    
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

# Interactive data table
output$explorer_table <- DT::renderDT({
  data <- filtered_data() %>%
    arrange(state_name, disease, target_date) %>%
    select(state_name, disease, target_date, median, lower_95,
           upper_95, category, p_growing, origin_date, horizon, state_code) %>%
    rename(State = state_name, Disease = disease, Date = target_date,
           Rt = median, `Lower 95%` = lower_95, `Upper 95%` = upper_95,
           Category = category, `Probability Growing` = p_growing,
           `Origin Date` = origin_date, Horizon = horizon, `State Code` = state_code)
  DT::datatable(data, rownames = FALSE, selection = "none",
                options = list(pageLength = 10, lengthMenu = c(10, 25, 50, 100),
                               scrollX = TRUE, language = list(emptyTable = "No records match the selected filters."))) %>%
    DT::formatRound(c("Rt", "Lower 95%", "Upper 95%", "Probability Growing"), 4)
})

# Download all records matching the sidebar filters
output$download_csv <- downloadHandler(
  filename = function() {
    paste0("respiratory_data_", Sys.Date(), ".csv")
  },
  content = function(file) {
    filtered_data() %>%
      arrange(state_name, disease, target_date) %>%
      readr::write_csv(file, na = "NA")
  },
  contentType = "text/csv"
)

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
        
        Mean = if (Valid > 0) {
          mean(median, na.rm = TRUE)
        } else {
          NA_real_
        },
        
        Median = if (Valid > 0) {
          median(median, na.rm = TRUE)
        } else {
          NA_real_
        },
        
        SD = if (Valid > 1) {
          sd(median, na.rm = TRUE)
        } else {
          NA_real_
        },
        
        Min = if (Valid > 0) {
          min(median, na.rm = TRUE)
        } else {
          NA_real_
        },
        
        Max = if (Valid > 0) {
          max(median, na.rm = TRUE)
        } else {
          NA_real_
        },
        
        IQR = if (Valid > 0) {
          IQR(median, na.rm = TRUE)
        } else {
          NA_real_
        },
        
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
        if (any(!is.na(p_growing))) mean(p_growing, na.rm = TRUE) else NA_real_
      } else {
        NA_real_
      },
      .groups = "drop"
    ) %>%
    arrange(desc(peak_rt))
}, digits = 3)

# Matched descriptive comparisons (no independence assumption for p-values)
matched_comparison <- function(df, group_var, match_vars) {
  groups <- sort(unique(df[[group_var]]))
  if (length(groups) < 2) return(tibble())
  pairs <- combn(groups, 2, simplify = FALSE)
  map_dfr(pairs, function(pair) {
    a <- df[df[[group_var]] == pair[1], ] %>%
      select(all_of(match_vars), rt_a = median)
    b <- df[df[[group_var]] == pair[2], ] %>%
      select(all_of(match_vars), rt_b = median)
    matched <- inner_join(a, b, by = match_vars)
    tibble(
      Group_1 = pair[1], Group_2 = pair[2],
      Matched_records = nrow(matched),
      Mean_difference = if (nrow(matched) > 0) mean(matched$rt_a - matched$rt_b) else NA_real_,
      Median_difference = if (nrow(matched) > 0) median(matched$rt_a - matched$rt_b) else NA_real_
    )
  })
}

output$stat_disease_kw <- renderPrint({
  cat("Matched descriptive comparisons: Group 1 minus Group 2.\n",
      "Only shared state-date records are used.\n",
      "Daily Rt estimates are serially dependent; no independent-sample p-values are reported.", sep = "")
})
output$stat_disease_pairwise <- renderTable({
  df <- stat_valid_data()
  validate(need(n_distinct(df$disease) >= 2, "Select at least two diseases with valid estimates."))
  matched_comparison(df, "disease", c("state_name", "target_date"))
}, digits = 3, na = "NA")

# Q3: fit descriptive non-cyclic GAMs separately by state and disease
stat_smooth_data <- reactive({
  df <- stat_valid_data() %>% filter(is.finite(median), median > 0)
  validate(need(nrow(df) > 0, "No positive Rt estimates available."))
  df %>% group_by(state_name, disease) %>% group_modify(~ {
    d <- arrange(.x, target_date)
    nd <- n_distinct(d$target_date)
    if (nd < 6) return(tibble(target_date = as.Date(character()), fit = numeric()))
    d$day <- as.numeric(d$target_date - min(d$target_date))
    k_val <- min(8L, nd - 1L)
    fit <- tryCatch(mgcv::gam(log(median) ~ s(day, k = k_val),
                              data = d, method = "REML"), error = function(e) NULL)
    if (is.null(fit)) return(tibble(target_date = as.Date(character()), fit = numeric()))
    tibble(target_date = d$target_date,
           fit = exp(as.numeric(predict(fit, newdata = d))))
  }) %>% ungroup() %>% arrange(state_name, disease, target_date) %>%
    group_by(state_name, disease) %>%
    mutate(segment = cumsum(coalesce(as.numeric(target_date - lag(target_date)) > 1, FALSE))) %>%
    ungroup()
})

output$stat_time_plot <- renderPlot({
  plot_df <- stat_smooth_data()
  validate(need(nrow(plot_df) > 0, "At least six valid dates per state and disease are needed for a smooth."))
  ggplot(plot_df, aes(target_date, fit, color = disease,
                      group = interaction(disease, segment))) +
    geom_hline(yintercept = 1, linetype = "dashed", color = "gray40") +
    geom_point(data = stat_valid_data(), aes(x = target_date, y = median, color = disease),
               inherit.aes = FALSE, alpha = 0.25, size = 0.8) +
    geom_line(linewidth = 1) + facet_wrap(~ state_name) +
    scale_color_manual(values = c("COVID-19" = "#D55E00", "Influenza" = "#0072B2", "RSV" = "#009E73")) +
    labs(title = "Smoothed Transmission Trends", x = "Date", y = "Estimated Rt",
         color = "Disease", caption = "Descriptive GAM on log Rt; no extrapolation or inferential intervals") +
    theme_minimal(base_size = 13) +
    theme(legend.position = "bottom", plot.title = element_text(face = "bold"))
})
output$stat_time_model <- renderPrint({
  d <- stat_smooth_data()
  cat("Separate non-cyclic GAMs on log Rt (REML).\n",
      "Curves are evaluated only on observed dates.\n",
      "Temporal dependence is not modeled; no inferential p-values or confidence intervals are reported.\n",
      "The available window cannot establish annual seasonality.\n\n", sep = "")
  print(d %>% count(state_name, disease, name = "Fitted_dates"))
})

output$stat_state_kw <- renderPrint({
  df <- stat_valid_data()
  if (n_distinct(df$state_name) < 2) {
    cat("Select at least two states with valid estimates to compare states.")
  } else {
    cat("Matched descriptive differences: Group 1 minus Group 2, within shared disease-date records.\n")
    print(as.data.frame(matched_comparison(df, "state_name", c("disease", "target_date"))), row.names = FALSE)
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
    arrange(state_name, disease, target_date) %>%
    group_by(state_name, disease) %>%
    mutate(
      valid = !is.na(category) & category != "Not Estimated",
      eligible = coalesce(valid & lag(valid) &
        as.numeric(target_date - lag(target_date)) == 1, FALSE),
      changed = coalesce(eligible & category != lag(category), FALSE)
    ) %>%
    summarise(
      valid_days = sum(valid),
      eligible_pairs = sum(eligible),
      category_switches = sum(changed),
      switches_per_100_pairs = if (eligible_pairs > 0)
        100 * category_switches / eligible_pairs else NA_real_,
      .groups = "drop"
    )
})

output$stat_transition_table <- renderTable({
  tdf <- stat_transitions()
  validate(need(nrow(tdf) > 0, "No valid category records for the selected filters."))
  tdf %>% arrange(state_name, disease)
}, digits = 2)

output$stat_transition_plot <- renderPlot({
  tdf <- stat_transitions() %>% filter(!is.na(switches_per_100_pairs))
  validate(need(nrow(tdf) > 0, "Not enough category observations to plot switch rates."))
  
  ggplot(tdf, aes(x = disease, y = switches_per_100_pairs, fill = disease)) +
    geom_col(width = 0.6, alpha = 0.85) +
    facet_wrap(~ state_name) +
    scale_fill_manual(
      values = c("COVID-19" = "#D55E00", "Influenza" = "#0072B2", "RSV" = "#009E73")
    ) +
    labs(
      title = "Transmission Category Switches per 100 Eligible Day Pairs",
      x = "Disease",
      y = "Switches per 100 Eligible Day Pairs",
      caption = "Only consecutive calendar days with valid categories"
    ) +
    theme_minimal(base_size = 13) +
    theme(legend.position = "none", plot.title = element_text(face = "bold"))
})
}

# Run the application
shinyApp(ui = ui, server = server)
