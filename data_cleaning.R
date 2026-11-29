
# DATA 613 Final Project
# U.S. Respiratory Disease Transmission Explorer
# Data Cleaning and Preparation

library(tidyverse)

# Import raw CDC data
raw_data <- read_csv("respiratory_raw.csv")

# Inspect the dataset
glimpse(raw_data)

# Check dataset dimensions
dim(raw_data)

# Check variable names
names(raw_data)

# Check geographic levels
raw_data %>% count(estimate_level)

# Check disease types
raw_data %>% count(disease)

# Check date ranges
range(raw_data$target_date, na.rm = TRUE)

# Check transmission categories
raw_data %>% count(category)


# Clean and prepare state-level data
clean_data <- raw_data %>%
  filter(estimate_level == "state") %>%
  mutate(
    origin_date = as.Date(origin_date),
    target_date = as.Date(target_date),
    state_code = str_pad(state_code, 2, pad = "0")
  ) %>%
  filter(
    !is.na(state_name),
    !is.na(disease),
    !is.na(target_date),
    !is.na(origin_date)
  ) %>%
  group_by(state_name, disease, target_date) %>%
  slice_max(
    order_by = origin_date,
    n = 1,
    with_ties = FALSE
  ) %>%
  ungroup() %>%
  select(
    origin_date,
    target_date,
    horizon,
    state_name,
    state_code,
    disease,
    category,
    p_growing,
    median,
    lower_95,
    upper_95
  ) %>%
  arrange(state_name, disease, target_date)

# Inspect cleaned data
glimpse(clean_data)

dim(clean_data)

clean_data %>% count(disease)

clean_data %>% count(category)

# Check missing Rt estimates
sum(is.na(clean_data$median))

# Check remaining duplicate records
clean_data %>%
  count(state_name, disease, target_date) %>%
  filter(n > 1)

# Export cleaned dataset
write_csv(clean_data, "respiratory_clean.csv")
