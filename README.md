# U.S. Respiratory Disease Transmission Explorer

Shiny app for exploring state-level COVID-19, Influenza, and RSV transmission estimates from the CDC Epidemic Trends and Rt dataset.

## What's in the App

Filter by state, disease, and target date range across four tabs:

- **EDA:** Time-series plots of estimated Rt (with 95% uncertainty intervals and an Rt = 1 line), summary tables, mean Rt bar charts, boxplots, and transmission category breakdowns.
- **Statistical Analysis:** Filter-aware summaries and matched comparisons across diseases and states, non-cyclic GAM curves fit to log(Rt) over observed dates, and category switch rates per 100 eligible consecutive day pairs.
- **Data Table:** Searchable, sortable `DT` table and a CSV download button (`downloadHandler`) for the active filter selection.
- **Data and Ethics:** Data source details, collection and cleaning steps, missingness notes, model limitations, and ethical context.

## Files

- `app.R` — Shiny UI and server code.
- `data_cleaning.R` — `tidyverse` script pulling state-level CDC records (`68,697` rows, `16` columns in `respiratory_raw.csv`), standardizing dates and 2-digit FIPS codes, keeping the latest `origin_date` per state, disease, and target date, and saving `16,065` unique records (`11` columns) to `respiratory_clean.csv`.
- `respiratory_clean.csv` — Cleaned dataset used by the app (`9,316` valid Rt values [58.0%] and `6,749` missing [42.0%]).
- `respiratory_raw.csv` — Raw state-level CDC extract.

## Setup & Run

Install packages if needed:

```r
install.packages(c("shiny", "tidyverse", "bslib", "lubridate", "mgcv", "DT", "scales"))
```

With `app.R` and `respiratory_clean.csv` in the same folder, run:

```r
shiny::runApp()
```

## Caveats

- Rt tracks relative transmission growth, not raw case counts, hospitalizations, or severity, and carries model uncertainty and reporting lags.
- Missing values and `Not Estimated` categories reflect low surveillance volume, not zero transmission.
- State and disease comparisons are descriptive (matched records, no independent-sample p-values), GAM curves aren't extrapolated beyond observed dates, and the app is for coursework/research rather than clinical or medical decisions.

## Sources

- [CDC Epidemic Trends and Rt Dataset](https://data.cdc.gov/d/ahfs-x44r)
- [CDC Current Epidemic Trends](https://www.cdc.gov/cfa-modeling-and-forecasting/rt-estimates/index.html)
- [CDC Behind the Model](https://www.cdc.gov/cfa-behind-the-model/php/data-research/rt-estimates/index.html)
