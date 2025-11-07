# Tutorial_01: Building a Penguin Database
# Name: Add Your Name Here

rm(list = ls()) # clear out the variables from memory to make a clean execution of the code.

# If you want to remove all previous plots and clear the console, run the following two lines.
graphics.off() # clear out all plots from previous work.

cat("\014") # clear the console

###################################################
# Add your code: TODO



# One way to add a library to your code ...
# library(tidyverse)

# But a better way to add libraries is the following ...
# Start by finding out if the library has not already been installed.
# If not, then install the library and load it afterwards.
# This way you do not have to think about installing the library if you are running it on a new machine.

if(!require('tidyverse')) {
  install.packages('tidyverse')
  library('tidyverse')
}

#fname <-file.choose() # choose the file interactively, get a path to the file
#dat <- read.csv(fname, sep = ",", header = T) # read the data into a data frame
#View(dat) # view the data frame in a spreadsheet style window


# Install required packages for SQLite database work
#install.packages(c(
#  "RSQLite",         # SQLite database interface for R
#  "DBI",             # Database interface for R
#  "palmerpenguins",  # Our research dataset
#  "tidyverse",       # Data manipulation (you know this!)
#  "dbplyr",          # Database backend for dplyr
#  "glue"             # String interpolation for SQL queries
#))

# ============================================================================
# Palmer Penguins Research Database Builder
# CS301 Fall 2025 - Activity 05, Tutorial 01
# ============================================================================

# Load required libraries
library(RSQLite)
library(DBI)
library(palmerpenguins)
library(tidyverse)
library(dbplyr)
library(glue)

# Set up our workspace
print("🐧 Palmer Penguins Database Builder Starting...")
print("📊 Loading libraries and data...")

# Load the Palmer Penguins data
data(penguins)
data(penguins_raw)

# Preview our data
print("📋 Preview of penguins dataset:")
head(penguins)

print(paste("📏 Dataset dimensions:", nrow(penguins), "rows ×", ncol(penguins), "columns"))




# ============================================================================
# Create SQLite Database Connection
# ============================================================================

# Create database connection (this creates the file if it doesn't exist)
#db_path <- "./data/penguins_research.db"

# Note, use dirname(file.choose()) to specify the database' directory path. 
# To do this, select a file (anyfile) in the data/ subdirectory with the
# file selector, then edit the filename out in the code to have
# only the directory. This makes working with the path much more convenient.
dp_path <- file.choose()

#db_path <- "/Users/obonhamcarter/Dropbox/2_teaching/0_fall2025/cs301F2025_ds/3_activities/05_working/data/penguins_research.db"
db_path <- "/Users/obonhamcarter/Dropbox/2_teaching/0_fall2025/cs301F2025_ds/3_activities/05/act05-obonhamcarter/data/penguins_research.db"
con <- dbConnect(RSQLite::SQLite(), db_path)

print(paste("🗄️ Database created at:", db_path))

# ============================================================================
# Create Main Penguins Table
# ============================================================================

# Clean the data for database storage
penguins_clean <- penguins %>%
  filter(!is.na(species)) %>%  # Remove rows with missing species
  mutate(
    penguin_id = row_number(),  # Add unique identifier
    species = as.character(species),
    island = as.character(island),
    sex = as.character(sex)
  ) %>%
  select(penguin_id, everything())  # Put ID first

# Write main table to database
dbWriteTable(con, "penguins_main", penguins_clean, overwrite = TRUE)

print("✅ Main penguins table created successfully!")
print(paste("📊 Records inserted:", nrow(penguins_clean)))

# ============================================================================
# Create Species Information Table (Relational Design!)
# ============================================================================

# Create species reference table
species_info <- data.frame(
  species_code = c("ADEL", "CHIN", "GENT"),
  species_name = c("Adelie", "Chinstrap", "Gentoo"),
  scientific_name = c("Pygoscelis adeliae", "Pygoscelis antarcticus", "Pygoscelis papua"),
  description = c(
    "Most widespread penguin species in Antarctica",
    "Distinguished by thin black line under chin", 
    "Largest penguin species in study"
  ),
  conservation_status = c("Near Threatened", "Least Concern", "Near Threatened"),
  stringsAsFactors = FALSE
)

# Write species table to database
dbWriteTable(con, "species_info", species_info, overwrite = TRUE)

print("✅ Species information table created!")

# ============================================================================
# Create Island Research Stations Table
# ============================================================================

# Create island reference table
island_info <- data.frame(
  island_name = c("Biscoe", "Dream", "Torgersen"),
  coordinates = c("65.433°S, 65.500°W", "64.730°S, 64.233°W", "64.766°S, 64.083°W"),
  habitat_type = c("Rocky coastline", "Sheltered bay", "Exposed peninsula"),
  research_station = c("Biscoe Point", "Dream Island Station", "Torgersen Island Base"),
  primary_species = c("Gentoo, Adelie", "Chinstrap, Adelie", "Adelie"),
  stringsAsFactors = FALSE
)

# Write island table to database  
dbWriteTable(con, "island_info", island_info, overwrite = TRUE)

print("✅ Island research stations table created!")

# ============================================================================
# Verify Database Structure
# ============================================================================

# List all tables in database
print("🗂️ Database tables created:")
tables <- dbListTables(con)
for(table in tables) {
  print(paste("   📋", table))
}

# Show table structures
print("\n📊 Table Structures:")
for(table in tables) {
  print(paste("\n🔍 Structure of", table, "table:"))
  fields <- dbListFields(con, table)
  print(paste("   Columns:", paste(fields, collapse = ", ")))
}




# ============================================================================
# Basic Database Queries - Your First SQL in R!
# ============================================================================

print("\n🔍 Running Database Queries...")

# Query 1: Basic SELECT - Get all Adelie penguins
adelie_query <- "SELECT * FROM penguins_main WHERE species = 'Adelie' LIMIT 5"
adelie_result <- dbGetQuery(con, adelie_query)

print("🐧 First 5 Adelie penguins:")
print(adelie_result)

# Query 2: Aggregation - Count penguins by species
species_count_query <- "
  SELECT 
    species, 
    COUNT(*) as count,
    ROUND(AVG(body_mass_g), 2) as avg_body_mass,
    ROUND(AVG(bill_length_mm), 2) as avg_bill_length
  FROM penguins_main 
  WHERE body_mass_g IS NOT NULL 
  GROUP BY species
  ORDER BY count DESC
"

species_summary <- dbGetQuery(con, species_count_query)
print("\n📊 Species Summary Statistics:")
print(species_summary)

# Query 3: JOIN - Combine penguin data with species information
join_query <- "
  SELECT 
    p.species,
    s.scientific_name,
    s.conservation_status,
    p.body_mass_g,
    p.island
  FROM penguins_main p
  LEFT JOIN species_info s ON p.species = s.species_name
  WHERE p.body_mass_g > 4000
  LIMIT 10
"

large_penguins <- dbGetQuery(con, join_query)
print("\n🦣 Large Penguins with Species Details:")
print(large_penguins)

# ============================================================================
# Advanced Filtering and Analysis
# ============================================================================

# Query 4: Complex filtering - Find male Gentoo penguins from Biscoe Island
complex_query <- "
  SELECT 
    penguin_id,
    species, 
    island,
    sex,
    body_mass_g,
    flipper_length_mm,
    (body_mass_g / flipper_length_mm) as mass_to_flipper_ratio
  FROM penguins_main 
  WHERE species = 'Gentoo' 
    AND island = 'Biscoe' 
    AND sex = 'male'
    AND body_mass_g IS NOT NULL
  ORDER BY body_mass_g DESC
"

gentoo_males <- dbGetQuery(con, complex_query)
print("\n💪 Male Gentoo Penguins from Biscoe (Heaviest First):")
print(head(gentoo_males))

# Query 5: Temporal analysis - Penguin measurements by year
yearly_query <- "
  SELECT 
    year,
    species,
    COUNT(*) as sample_size,
    ROUND(AVG(body_mass_g), 1) as avg_mass,
    ROUND(AVG(bill_length_mm), 1) as avg_bill_length,
    ROUND(MIN(body_mass_g), 1) as min_mass,
    ROUND(MAX(body_mass_g), 1) as max_mass
  FROM penguins_main 
  WHERE body_mass_g IS NOT NULL
  GROUP BY year, species
  ORDER BY year, species
"

yearly_trends <- dbGetQuery(con, yearly_query)
print("\n📅 Yearly Penguin Measurements:")
print(yearly_trends)




# ============================================================================
# Tidyverse + Database = Research Superpowers! 
# ============================================================================

print("\n🚀 Using tidyverse with database backend...")

# Connect tables to dplyr for familiar syntax
penguins_tbl <- tbl(con, "penguins_main")
species_tbl <- tbl(con, "species_info")

# Example 1: Filter and summarize using familiar dplyr syntax
big_penguins <- penguins_tbl %>%
  filter(body_mass_g > 5000) %>%
  group_by(species, island) %>%
  summarize(
    count = n(),
    avg_mass = mean(body_mass_g, na.rm = TRUE),
    avg_flipper = mean(flipper_length_mm, na.rm = TRUE),
    .groups = 'drop'
  ) %>%
  arrange(desc(avg_mass))

# Collect results from database
big_penguins_data <- big_penguins %>% collect()

print("🦣 Heavy Penguins Analysis (>5000g):")
print(big_penguins_data)

# Example 2: Join tables using dplyr syntax
penguin_species_join <- penguins_tbl %>%
  left_join(species_tbl, by = c("species" = "species_name")) %>%
  select(species, scientific_name, conservation_status, body_mass_g, island) %>%
  filter(!is.na(body_mass_g)) %>%
  collect()

print("\n🔬 Penguin Data with Scientific Names:")
print(head(penguin_species_join))

# Example 3: Complex data pipeline
research_summary <- penguins_tbl %>%
  filter(!is.na(sex), !is.na(body_mass_g)) %>%
  group_by(species, sex) %>%
  summarize(
    sample_size = n(),
    mean_mass = mean(body_mass_g),
    sd_mass = sd(body_mass_g),
    mean_bill_length = mean(bill_length_mm, na.rm = TRUE),
    mean_flipper_length = mean(flipper_length_mm, na.rm = TRUE),
    .groups = 'drop'
  ) %>%
  arrange(species, sex) %>%
  collect()

print("\n👫 Research Summary by Species and Sex:")
print(research_summary)

# Show the SQL that dplyr generated (amazing!)
print("\n🔍 The SQL query dplyr generated:")
penguins_tbl %>%
  filter(body_mass_g > 5000) %>%
  group_by(species, island) %>%
  summarize(count = n(), avg_mass = mean(body_mass_g, na.rm = TRUE), .groups = 'drop') %>%
  show_query()



# ============================================================================
# Database vs CSV Performance Test
# ============================================================================

print("\n⚡ Performance Comparison: Database vs CSV...")

# Create a larger synthetic dataset for testing
set.seed(42)
large_penguin_data <- penguins_clean %>%
  slice_sample(n = nrow(penguins_clean), replace = TRUE) %>%
  bind_rows(replicate(100, ., simplify = FALSE)) %>%
  mutate(penguin_id = row_number())

print(paste("📊 Test dataset size:", nrow(large_penguin_data), "records"))

# Write large dataset to database
dbWriteTable(con, "penguins_large", large_penguin_data, overwrite = TRUE)

# Performance Test 1: Filtering
print("\n🏃‍♂️ Speed Test: Filtering heavy penguins...")

# Database approach
db_start <- Sys.time()
heavy_db <- dbGetQuery(con, "SELECT * FROM penguins_large WHERE body_mass_g > 5000")
db_time <- Sys.time() - db_start

print(paste("   🗄️ Database time:", round(db_time, 4), "seconds"))
print(paste("   📊 Database found:", nrow(heavy_db), "heavy penguins"))

# CSV approach (simulate loading from file)
csv_start <- Sys.time()
heavy_csv <- large_penguin_data %>% filter(body_mass_g > 5000)
csv_time <- Sys.time() - csv_start

print(paste("   📄 In-memory time:", round(csv_time, 4), "seconds"))
print(paste("   📊 In-memory found:", nrow(heavy_csv), "heavy penguins"))

# Performance Test 2: Aggregation
print("\n📈 Speed Test: Group-by aggregation...")

# Database aggregation
agg_start <- Sys.time()
db_summary <- dbGetQuery(con, "
  SELECT species, AVG(body_mass_g) as avg_mass, COUNT(*) as count 
  FROM penguins_large 
  GROUP BY species
")
db_agg_time <- Sys.time() - agg_start

print(paste("   🗄️ Database aggregation time:", round(db_agg_time, 4), "seconds"))

# Memory aggregation  
mem_start <- Sys.time()
mem_summary <- large_penguin_data %>% 
  group_by(species) %>% 
  summarize(avg_mass = mean(body_mass_g, na.rm = TRUE), count = n())
mem_agg_time <- Sys.time() - mem_start

print(paste("   💾 Memory aggregation time:", round(mem_agg_time, 4), "seconds"))




# ============================================================================
# Database Validation and Export
# ============================================================================

print("\n✅ Final Database Validation...")

# Check database integrity
print("🔍 Database Health Check:")

# Count records in each table
for(table in dbListTables(con)) {
  count <- dbGetQuery(con, paste("SELECT COUNT(*) as count FROM", table))
  print(paste("   📊", table, "table:", count$count, "records"))
}

# Check for missing values in key columns
missing_check <- dbGetQuery(con, "
  SELECT 
    'body_mass_g' as column_name,
    COUNT(*) as total_records,
    SUM(CASE WHEN body_mass_g IS NULL THEN 1 ELSE 0 END) as missing_count
  FROM penguins_main
  UNION ALL
  SELECT 
    'bill_length_mm' as column_name,
    COUNT(*) as total_records, 
    SUM(CASE WHEN bill_length_mm IS NULL THEN 1 ELSE 0 END) as missing_count
  FROM penguins_main
")

print("\n🔍 Missing Data Check:")
print(missing_check)

# Create database summary for documentation
database_info <- list(
  creation_date = Sys.Date(),
  total_penguins = nrow(penguins_clean),
  species_count = length(unique(penguins_clean$species)),
  islands_count = length(unique(penguins_clean$island)),
  years_covered = paste(range(penguins_clean$year, na.rm = TRUE), collapse = "-"),
  tables = dbListTables(con)
)

print("\n📋 Database Summary:")
print(database_info)

# Close database connection properly
dbDisconnect(con)
print("\n🔒 Database connection closed successfully!")
print("✨ Your penguin research database is ready for statistical analysis!")



research_metadata <- data.frame(
  study_id = 1:3,
  year = 2007:2009,
  principal_investigator = c("Dr. Gorman", "Dr. Fraser", "Dr. Gorman"),
  funding_source = c("NSF Grant", "University Fund", "NSF Grant")
)
dbWriteTable(con, "research_metadata", research_metadata)


# Create view for complete penguin data with species info
dbExecute(con, "
  CREATE VIEW penguin_complete AS
  SELECT p.*, s.scientific_name, s.conservation_status, i.coordinates
  FROM penguins_main p
  LEFT JOIN species_info s ON p.species = s.species_name
  LEFT JOIN island_info i ON p.island = i.island_name
")







