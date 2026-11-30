# U.S. Respiratory Disease Transmission Explorer

DATA 613 Final Project | Fall 2026 | American University

## Project Overview

This Shiny application explores state-level COVID-19, Influenza, and Respiratory Syncytial Virus (RSV) transmission estimates using the publicly available CDC Epidemic Trends and Rt dataset.

The application allows users to investigate respiratory disease transmission patterns across states, diseases, and time periods through interactive visualizations, statistical analysis, and data exploration tools.

## Live Shiny App

[Launch the Respiratory Disease Transmission Explorer](https://guanhaojing.shinyapps.io/Respiratory-Disease-Explorer/)

## Team Members

- Guanhao Jing
- Boubacar Bah
- Alexander DePamphilis

## Research Questions

1. How do transmission trends differ across diseases?
2. Which disease has the highest estimated Rt?
3. How do transmission trends change over time?
4. How do transmission trends differ across states?
5. How frequently do transmission categories change?

## What's in the App

The application contains five navigation tabs and interactive sidebar filters for state, disease, and target date range.

- **Overview:** Project introduction, research questions, explanation of Rt, team members, and data source information.
- **Exploratory Data Analysis (EDA):** Time-series plots of estimated Rt with 95% uncertainty intervals and an Rt = 1 reference line, mean Rt bar charts, boxplots, transmission category distributions, and descriptive statistics tables.
- **Statistical Analysis:** Filter-aware summaries, matched descriptive comparisons across diseases and states, non-cyclic GAM curves fitted to log(Rt) over observed dates, and transmission category switch rates per 100 eligible consecutive day pairs.
- **Data Explorer:** Searchable, sortable, and paginated interactive data table using the DT package, with a CSV download button for all records matching the current sidebar filters.
- **Data and Ethics:** Data source information, collection and cleaning procedures, missing data, statistical limitations, ethical considerations, and references.

## Dataset

The data were obtained from the CDC Epidemic Trends and Rt dataset.

- Geographic coverage: 50 U.S. states and Washington, D.C.
- Date range: August 5 to November 17, 2026.
- Diseases: COVID-19, Influenza, and RSV.
- Original state-level records: 68,697.
- Cleaned records: 16,065.
- Variables retained: 11.
- Valid Rt estimates: 9,316 (58.0%).
- Missing Rt estimates: 6,749 (42.0%).

The cleaning process retains the most recent estimate based on `origin_date` for each unique state, disease, and target date combination.

Missing estimates are preserved for transparency and data availability analysis.

## Files

- `app.R` — Complete Shiny application, including UI and server code.
- `data_cleaning.R` — Reproducible tidyverse data cleaning script that standardizes dates and two-digit state FIPS codes, removes records with missing essential identifiers, retains the latest estimates, and checks for duplicate observations.
- `respiratory_clean.csv` — Cleaned dataset used by the Shiny application, containing 16,065 records and 11 variables.
- `respiratory_raw.csv` — Original state-level CDC data extract containing 68,697 records and 16 variables.
- `DATA613-Final-Project.Rproj` — RStudio project configuration file.
- `README.md` — Project documentation and instructions.

## Setup & Run

Clone the repository:

```bash
git clone https://github.com/easonj319-sudo/DATA613-Final-Project.git
```

Open the RStudio project and install the required packages if needed:

```r
install.packages(c(
  "shiny",
  "tidyverse",
  "bslib",
  "lubridate",
  "mgcv",
  "DT",
  "scales"
))
```

With `app.R` and `respiratory_clean.csv` in the same folder, run:

```r
shiny::runApp()
```

Alternatively, open `app.R` in RStudio and click **Run App**.

## Statistical Methods

The application uses the following statistical methods:

- Descriptive statistics, including mean, median, standard deviation, interquartile range, and peak Rt.
- Matched descriptive comparisons across diseases using shared state-date records.
- Matched descriptive comparisons across states using shared disease-date records.
- Separate non-cyclic Generalized Additive Models (GAMs) fitted to log(Rt) for each state and disease using REML.
- Transmission category transition analysis based on consecutive calendar days with valid categories.

## Data Limitations and Ethical Considerations

- Rt measures relative transmission growth rather than actual infection counts, hospitalization rates, or disease severity.
- Rt values are model-based estimates and contain statistical uncertainty.
- Missing values and `Not Estimated` categories indicate unavailable estimates, not zero transmission or the absence of disease.
- Data availability varies across states, diseases, and time periods.
- Consecutive daily Rt estimates may be temporally dependent.
- Disease and state comparisons are descriptive rather than inferential, and independent-sample p-values are not reported.
- GAM curves are restricted to observed dates to avoid unsupported extrapolation.
- The available observation period is insufficient to establish annual seasonality.
- The dataset contains publicly available, aggregated information without personally identifiable information.
- The application is intended for educational and research purposes, not medical advice or clinical decision-making.

## Deployment

The application is deployed through shinyapps.io.

- Live application: https://guanhaojing.shinyapps.io/Respiratory-Disease-Explorer/
- GitHub repository: https://github.com/easonj319-sudo/DATA613-Final-Project

## Sources

- [CDC Epidemic Trends and Rt Dataset](https://data.cdc.gov/d/ahfs-x44r)
- [CDC Current Epidemic Trends](https://www.cdc.gov/cfa-modeling-and-forecasting/rt-estimates/index.html)
- [CDC Behind the Model](https://www.cdc.gov/cfa-behind-the-model/php/data-research/rt-estimates/index.html)
