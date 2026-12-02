install.packages("remotes")
install.packages("dplyr")
install.packages("haven")
install.packages("readr")
remotes::install_github("jamesjiadazhan/dietaryindex")
library(dplyr)
library(haven)
library(readr)
library(dietaryindex)
# Load built-in NHANES 2017-2018 file paths
data("NHANES_20172018")
# Verify what's included
print(NHANES_20172018)
# Run HEI-2020 scoring on NHANES 2017-2018
HEI2020_result <- HEI2020_NHANES_FPED(
     FPED_PATH = NHANES_20172018$FPED,
     NUTRIENT_PATH = NHANES_20172018$NUTRIENT,
     DEMO_PATH = NHANES_20172018$DEMO
)
 
 # Check the output
 cat("Rows:", nrow(HEI2020_result), "\n")
 cat("Columns:", ncol(HEI2020_result), "\n")
 head(HEI2020_result)
 write_csv(HEI2020_result, "C:/Users/Public/Documents/dietaryindex_HEI2020_1718.csv")
sessionInfo()
