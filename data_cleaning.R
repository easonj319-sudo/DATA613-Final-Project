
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
