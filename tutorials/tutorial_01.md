# Tutorial 01: Building Your First Research Database

CS301 Fall 2025: Activity 05

Welcome to the world of database-powered research! In this tutorial, you'll transform from a CSV-dependent analyst into a database architect, building professional SQLite databases for statistical analysis.

## ⏱️ Time Estimate: 25 minutes

**Strategy**: Copy and paste the provided code blocks to build your research database quickly and efficiently!

## Objective

**File to Edit** : `penguin_database_builder.R`

In this tutorial, you will:

- Install and configure SQLite database packages for R
- Create SQLite databases from CSV files and R dataframes
- Design relational database schemas with multiple tables
- Write SQL queries directly in R for data extraction
- Understand database advantages over flat CSV files
- Build a foundation for advanced statistical analysis

## What Makes Databases Better Than CSV Files?

Databases provide researchers with:

1. **🔗 Relational Structure**: Link related data across multiple tables
2. **⚡ Lightning Speed**: Query massive datasets instantly
3. **🛡️ Data Integrity**: Enforce rules and prevent data corruption
4. **💾 Efficient Storage**: Eliminate redundancy and optimize space
5. **🔍 Powerful Querying**: Filter and aggregate with SQL precision
6. **📈 Scalability**: Handle datasets too large for memory

## Step 1: Install Required Database Packages

These packages unlock SQLite database power in R. Install them once in your RStudio console.

**⚡ COPY & PASTE this code block into your R console:**

``` r
# Install required packages for SQLite database work
install.packages(c(
  "RSQLite",         # SQLite database interface for R
  "DBI",             # Database interface for R
  "palmerpenguins",  # Our research dataset
  "tidyverse",       # Data manipulation (you know this!)
  "dbplyr",          # Database backend for dplyr
  "glue"             # String interpolation for SQL queries
))
```

## Step 2: Understanding Our Research Dataset

The Palmer Penguins dataset contains real biological research data with:

**Main Measurements:** - `species` - Penguin species (Adelie, Chinstrap, Gentoo) - `island` - Study location (Biscoe, Dream, Torgersen) - `bill_length_mm` - Bill length measurement - `bill_depth_mm` - Bill depth measurement\
- `flipper_length_mm` - Flipper length measurement - `body_mass_g` - Body mass in grams - `sex` - Penguin sex (male, female) - `year` - Study year (2007-2009)

**Research Context:** This data comes from Dr. Kristen Gorman's ecological research at Palmer Station, Antarctica. It's perfect for demonstrating database techniques because it has natural relationships and groupings that benefit from relational database structure!

## Step 3: Create Your First Research Database

**⚡ COPY & PASTE:** Create a new file called `penguin_database_builder.R` in your `src/` folder:

``` r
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
```

## Step 4: Build Your SQLite Database

**⚡ COPY & PASTE:** Add this code to create your database:

``` r
# ============================================================================
# Create SQLite Database Connection
# ============================================================================

# Create database connection (this creates the file if it doesn't exist)

# dp_path <- dirname(file.choose()) # Uncomment this line to use file chooser for Path selection
# dp_path <- file.choose() # Uncomment this line to use file chooser for File selection, if you are providing a filename to the path.

# hard coded path to an existing data folder and file.
# db_path <- "/../data/penguins_research.db"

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
```

## Step 5: Your First Database Queries

**⚡ COPY & PASTE:** Now let's query our database like real data scientists:

``` r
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
```

## Step 6: Database-Powered tidyverse Magic

**⚡ COPY & PASTE:** Use familiar tidyverse syntax with database backend:

``` r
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
```

## Step 7: Database Performance Comparison

**⚡ COPY & PASTE:** See why databases outperform CSV files:

``` r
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
```

## Step 8: Export and Validate Your Database

**⚡ COPY & PASTE:** Finalize and validate your research database:

``` r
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
```

## Step 9: ⚡ Test Your Database

**⏱️ Final 5 minutes:**

1.  Run your complete database builder script
2.  Check that `penguins_research.db` appears in your `data/` folder
3.  Verify the output shows successful table creation
4.  Note the performance comparisons between database and in-memory operations

## 🎯 Database Advantages You've Discovered

**Your database provides:**

::: callout-tip
## ✅ Research Database Benefits

1.  **🔗 Relational Structure**: Species and island information linked properly
2.  **⚡ Lightning Queries**: Instant filtering and aggregation on large datasets
3.  **💾 Memory Efficiency**: Analyze datasets larger than your computer's RAM
4.  **🛡️ Data Integrity**: Consistent data types and relationships
5.  **📊 Complex Analysis**: Multi-table joins and sophisticated queries
6.  **🔄 Reproducibility**: Consistent data access across research sessions
:::

## 🚀 Optional Extensions (If Time Permits)

### Quick Database Enhancements:

**Add Research Metadata Table:**

``` r
research_metadata <- data.frame(
  study_id = 1:3,
  year = 2007:2009,
  principal_investigator = c("Dr. Pen", "Dr. Guin", "Dr. Tux"),
  funding_source = c("NSF Grant", "University Fund", "NSF Grant", "Private Donors"),
)
dbWriteTable(con, "research_metadata", research_metadata)
```

**Create Database Views for Common Queries:**

``` r
# Create view for complete penguin data with species info
dbExecute(con, "
  CREATE VIEW penguin_complete AS
  SELECT p.*, s.scientific_name, s.conservation_status, i.coordinates
  FROM penguins_main p
  LEFT JOIN species_info s ON p.species = s.species_name
  LEFT JOIN island_info i ON p.island = i.island_name
")
```

## 🔧 Quick Troubleshooting

If you had trouble with something in your code, maybe one of these common issues can help:

**Problem**: Database file not created\
**Solution**: Check that `data/` folder exists and you have write permissions

**Problem**: SQL query errors\
**Solution**: Verify table names with `dbListTables(con)` and column names with `dbListFields(con, "table_name")`

**Problem**: Package installation fails\
**Solution**: Try installing packages individually: `install.packages("RSQLite")`

------------------------------------------------------------------------

## 🎯 Tutorial 1 Complete!

**✅ You've successfully built:** \* A multi-table SQLite research database \* Relational data structure with proper foreign keys \* Complex SQL queries for data extraction and analysis \* Database-powered tidyverse workflows \* Performance-optimized data analysis pipeline

**⏭️ Next Step**: Complete Tutorial 02 to unleash advanced statistical analysis on your database!

## 💭 Quick Reflection

**Think about:** \* How do databases change your approach to data analysis? \* What advantages did you notice compared to CSV files? \* How might this apply to your future research projects?

*Excellent work! Your research database is ready for advanced statistical analysis! 🐧📊*