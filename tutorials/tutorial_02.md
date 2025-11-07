# Tutorial 02: Statistical Analysis & Advanced Database Queries

CS301 Fall 2025: Activity 05

Ready to unleash the full power of database-driven statistical analysis? In this tutorial, you'll perform advanced statistical tests and create publication-quality visualizations using your penguin research database!

## ⏱️ Time Estimate: 15 minutes

**Strategy**: Copy and paste statistical analysis code blocks to demonstrate the power of database-driven research!

## Objective

**File to Edit** : `penguin_statistical_analysis.R`

In this tutorial, you will:

- Perform ANOVA, MANOVA, and t-tests on database-extracted data
- Create linear models and regression analyses using database queries
- Generate publication-quality plots from database results
- Build advanced multi-table analytical workflows
- Demonstrate reproducible research pipelines with databases

## Statistical Analysis with Database Power

Database-driven analysis provides:

1. **🎯 Targeted Data Extraction**: Get exactly the data you need with SQL
2. **⚡ Memory Efficiency**: Analyze massive datasets without loading everything
3. **🔄 Reproducible Workflows**: Consistent data access across analysis sessions
4. **📊 Complex Relationships**: Multi-table joins for sophisticated analyses
5. **🚀 Scalable Research**: Handle datasets that grow over time

## Step 1: Connect to Your Research Database

**⚡ COPY & PASTE:** Create a new file called `penguin_statistical_analysis.R`:

``` r
# ============================================================================
# Palmer Penguins Advanced Statistical Analysis
# CS301 Fall 2025 - Activity 05, Tutorial 02
# ============================================================================

# Load required libraries
library(RSQLite)
library(DBI)
library(tidyverse)
library(dbplyr)
library(ggplot2)
library(plotly)
library(car)        # For MANOVA and advanced ANOVA
library(broom)      # For tidy statistical output

print("🐧 Palmer Penguins Statistical Analysis Engine Starting...")
print("🔗 Connecting to research database...")

# Connect to your database (that you created in Tutorial 01)

db_path <- file.choose()
#db_path <- "../data/penguins_research.db"

con <- dbConnect(RSQLite::SQLite(), db_path)

# Verify connection
print(paste("✅ Connected to database:", db_path))
print("📋 Available tables:")
dbListTables(con)
```

## Step 2: Extract Research Data with Advanced Queries

**⚡ COPY & PASTE:** Sophisticated data extraction for statistical analysis:

``` r
# ============================================================================
# Advanced Data Extraction for Statistical Analysis
# ============================================================================

print("\n📊 Extracting research datasets...")

# Complete dataset with all measurements
complete_data_query <- "
  SELECT 
    p.*,
    s.scientific_name,
    s.conservation_status,
    i.habitat_type,
    i.research_station
  FROM penguins_main p
  LEFT JOIN species_info s ON p.species = s.species_name  
  LEFT JOIN island_info i ON p.island = i.island_name
  WHERE p.bill_length_mm IS NOT NULL 
    AND p.bill_depth_mm IS NOT NULL
    AND p.flipper_length_mm IS NOT NULL
    AND p.body_mass_g IS NOT NULL
    AND p.sex IS NOT NULL
"

research_data <- dbGetQuery(con, complete_data_query)
print(paste("📏 Complete research dataset:", nrow(research_data), "penguins"))

# Create morphometric measurements dataset
morph_data_query <- "
  SELECT 
    species,
    sex,
    island,
    bill_length_mm,
    bill_depth_mm, 
    flipper_length_mm,
    body_mass_g,
    (bill_length_mm / bill_depth_mm) as bill_ratio,
    (body_mass_g / flipper_length_mm) as mass_flipper_ratio
  FROM penguins_main
  WHERE bill_length_mm IS NOT NULL 
    AND bill_depth_mm IS NOT NULL
    AND flipper_length_mm IS NOT NULL
    AND body_mass_g IS NOT NULL
    AND sex IS NOT NULL
"

morphometric_data <- dbGetQuery(con, morph_data_query)
print(paste("🔬 Morphometric analysis dataset:", nrow(morphometric_data), "specimens"))

# Species comparison dataset
species_comparison_query <- "
  SELECT 
    species,
    COUNT(*) as sample_size,
    AVG(bill_length_mm) as mean_bill_length,
    STDEV(bill_length_mm) as sd_bill_length,
    AVG(body_mass_g) as mean_body_mass,
    STDEV(body_mass_g) as sd_body_mass,
    MIN(body_mass_g) as min_mass,
    MAX(body_mass_g) as max_mass
  FROM penguins_main
  WHERE body_mass_g IS NOT NULL AND bill_length_mm IS NOT NULL
  GROUP BY species
"

species_summary <- dbGetQuery(con, species_comparison_query)
print("\n📈 Species Summary Statistics:")
print(species_summary)
```

## Step 3: ANOVA Analysis - Species Differences

**⚡ COPY & PASTE:** Comprehensive ANOVA testing:

``` r
# ============================================================================
# ANOVA Analysis: Testing Species Differences
# ============================================================================

print("\n🧪 Performing ANOVA Analysis...")

# One-way ANOVA: Body mass differences between species
print("📊 One-way ANOVA: Body mass by species")

mass_anova <- aov(body_mass_g ~ species, data = research_data)
mass_anova_summary <- summary(mass_anova)
print(mass_anova_summary)

# Check ANOVA assumptions
print("\n🔍 ANOVA Assumptions Check:")

# Normality test (Shapiro-Wilk on residuals)
shapiro_test <- shapiro.test(residuals(mass_anova))
print(paste("Normality test p-value:", round(shapiro_test$p.value, 4)))

# Homogeneity of variance (Levene's test)
levene_test <- car::leveneTest(body_mass_g ~ species, data = research_data)
print("Levene's test for equal variances:")
print(levene_test)

# Post-hoc analysis (Tukey HSD)
tukey_results <- TukeyHSD(mass_anova)
print("\n📋 Tukey Post-hoc Comparisons:")
print(tukey_results)

# Two-way ANOVA: Body mass by species and sex
print("\n👥 Two-way ANOVA: Body mass by species and sex")

mass_anova_2way <- aov(body_mass_g ~ species * sex, data = research_data)
mass_anova_2way_summary <- summary(mass_anova_2way)
print(mass_anova_2way_summary)

# Effect size (eta-squared)
mass_anova_eta <- car::Anova(mass_anova_2way, type = "III")
print("\n📏 Effect sizes (Type III ANOVA):")
print(mass_anova_eta)
```

## Step 4: MANOVA - Multiple Dependent Variables

**⚡ COPY & PASTE:** Multivariate analysis of variance:

``` r
# ============================================================================
# MANOVA Analysis: Multiple Morphometric Variables
# ============================================================================

print("\n🎯 Performing MANOVA Analysis...")

# Create matrix of dependent variables
morphometric_matrix <- research_data %>%
  select(bill_length_mm, bill_depth_mm, flipper_length_mm, body_mass_g) %>%
  as.matrix()

# MANOVA: All morphometric variables by species
print("📊 MANOVA: All morphometric measurements by species")

manova_species <- manova(morphometric_matrix ~ species, data = research_data)
manova_summary <- summary(manova_species)
print(manova_summary)

# MANOVA with multiple factors
print("\n👫 MANOVA: Morphometrics by species and sex")

manova_full <- manova(morphometric_matrix ~ species * sex, data = research_data)
manova_full_summary <- summary(manova_full)
print(manova_full_summary)

# Univariate ANOVA follow-ups
print("\n🔍 Univariate Follow-up ANOVAs:")

univariate_results <- summary.aov(manova_full)
for(i in 1:length(univariate_results)) {
  var_name <- names(univariate_results)[i]
  print(paste("\n", var_name, ":"))
  print(univariate_results[[i]])
}
```

## Step 5: T-Tests - Pairwise Comparisons

**⚡ COPY & PASTE:** Targeted t-test analyses:

``` r
# ============================================================================
# T-Test Analysis: Focused Comparisons
# ============================================================================

print("\n⚖️ Performing T-Test Analyses...")

# Independent samples t-test: Male vs Female body mass
print("👫 Independent t-test: Male vs Female body mass")

male_mass <- research_data$body_mass_g[research_data$sex == "male"]
female_mass <- research_data$body_mass_g[research_data$sex == "female"]

sex_ttest <- t.test(male_mass, female_mass)
print(sex_ttest)

# Welch's t-test with effect size
sex_ttest_welch <- t.test(body_mass_g ~ sex, data = research_data)
print("\n📊 Welch's t-test (unequal variances):")
print(sex_ttest_welch)

# Effect size (Cohen's d)
pooled_sd <- sqrt(((length(male_mass)-1)*var(male_mass) + 
                   (length(female_mass)-1)*var(female_mass)) / 
                  (length(male_mass) + length(female_mass) - 2))
cohens_d <- (mean(male_mass) - mean(female_mass)) / pooled_sd
print(paste("Cohen's d effect size:", round(cohens_d, 3)))

# Species-specific comparisons
print("\n🐧 Species-specific t-tests:")

species_list <- unique(research_data$species)
for(i in 1:(length(species_list)-1)) {
  for(j in (i+1):length(species_list)) {
    sp1 <- species_list[i]
    sp2 <- species_list[j]
    
    data1 <- research_data$body_mass_g[research_data$species == sp1]
    data2 <- research_data$body_mass_g[research_data$species == sp2]
    
    test_result <- t.test(data1, data2)
    
    print(paste("\n", sp1, "vs", sp2, "body mass:"))
    print(paste("  p-value:", round(test_result$p.value, 4)))
    print(paste("  Mean difference:", round(test_result$estimate[1] - test_result$estimate[2], 2), "g"))
  }
}
```

## Step 6: Linear Modeling and Regression

**⚡ COPY & PASTE:** Advanced regression analysis:

``` r
# ============================================================================
# Linear Modeling: Regression Analysis
# ============================================================================

print("\n📈 Linear Modeling Analysis...")

# Simple linear regression: Bill length vs Body mass
print("📏 Simple regression: Bill length predicting body mass")

simple_model <- lm(body_mass_g ~ bill_length_mm, data = research_data)
simple_summary <- summary(simple_model)
print(simple_summary)

# Multiple regression: Multiple predictors of body mass
print("\n🎯 Multiple regression: Predicting body mass")

multiple_model <- lm(body_mass_g ~ bill_length_mm + bill_depth_mm + flipper_length_mm + 
                     species + sex + island, data = research_data)
multiple_summary <- summary(multiple_model)
print(multiple_summary)

# Model comparison
print("\n⚖️ Model comparison:")
anova_comparison <- anova(simple_model, multiple_model)
print(anova_comparison)

# Regression diagnostics
print("\n🔍 Regression diagnostics:")
par(mfrow = c(2, 2))
plot(multiple_model)
par(mfrow = c(1, 1))

# Tidy model results
tidy_results <- broom::tidy(multiple_model)
print("\n📊 Tidy regression results:")
print(tidy_results)

# Model fit statistics
glance_results <- broom::glance(multiple_model)
print("\n📈 Model fit statistics:")
print(glance_results)
```

## Step 7: Advanced Database Visualizations

**⚡ COPY & PASTE:** Publication-quality plots from database queries:

``` r
# ============================================================================
# Advanced Database-Driven Visualizations
# ============================================================================

print("\n🎨 Creating publication-quality visualizations...")

# Plot 1: Species differences with statistical annotations
p1 <- ggplot(research_data, aes(x = species, y = body_mass_g, fill = species)) +
  geom_boxplot(alpha = 0.7, outlier.shape = NA) +
  geom_jitter(alpha = 0.3, width = 0.2) +
  stat_summary(fun = mean, geom = "point", shape = 23, size = 3, fill = "white") +
  labs(
    title = "🐧 Penguin Body Mass by Species",
    subtitle = "Points show individual measurements, diamonds show means",
    x = "Species",
    y = "Body Mass (g)",
    caption = "Data: Palmer Penguins Research Database"
  ) +
  theme_minimal() +
  theme(legend.position = "none") +
  scale_fill_brewer(type = "qual", palette = "Set2")

print(p1)

# Plot 2: Correlation matrix heatmap
correlation_data <- research_data %>%
  select(bill_length_mm, bill_depth_mm, flipper_length_mm, body_mass_g) %>%
  cor(use = "complete.obs")

# Convert correlation matrix to long format
cor_long <- correlation_data %>%
  as.data.frame() %>%
  rownames_to_column("var1") %>%
  pivot_longer(-var1, names_to = "var2", values_to = "correlation")

p2 <- ggplot(cor_long, aes(x = var1, y = var2, fill = correlation)) +
  geom_tile() +
  geom_text(aes(label = round(correlation, 2)), color = "white", size = 3) +
  scale_fill_gradient2(low = "red", mid = "white", high = "blue", midpoint = 0) +
  labs(
    title = "🔗 Morphometric Correlation Matrix",
    x = "Variable", 
    y = "Variable",
    fill = "Correlation"
  ) +
  theme_minimal() +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))

print(p2)

# Plot 3: Interactive 3D scatter plot
p3 <- plot_ly(
  data = research_data,
  x = ~bill_length_mm,
  y = ~bill_depth_mm, 
  z = ~body_mass_g,
  color = ~species,
  colors = c("#E69F00", "#56B4E9", "#009E73"),
  text = ~paste("Species:", species, "<br>Sex:", sex, "<br>Island:", island),
  hovertemplate = "%{text}<extra></extra>"
) %>%
  add_markers(size = 3) %>%
  layout(
    title = "🌍 3D Morphometric Space",
    scene = list(
      xaxis = list(title = "Bill Length (mm)"),
      yaxis = list(title = "Bill Depth (mm)"), 
      zaxis = list(title = "Body Mass (g)")
    )
  )

print(p3)

# Plot 4: Regression visualization
p4 <- ggplot(research_data, aes(x = flipper_length_mm, y = body_mass_g)) +
  geom_point(aes(color = species), alpha = 0.6) +
  geom_smooth(method = "lm", se = TRUE, color = "black") +
  geom_smooth(aes(color = species), method = "lm", se = FALSE) +
  labs(
    title = "📏 Flipper Length vs Body Mass Relationship",
    subtitle = "Black line: overall trend, Colored lines: species-specific trends",
    x = "Flipper Length (mm)",
    y = "Body Mass (g)",
    color = "Species"
  ) +
  theme_minimal() +
  scale_color_brewer(type = "qual", palette = "Set2")

print(p4)
```

## Step 8: Comprehensive Research Report

**⚡ COPY & PASTE:** Generate a complete statistical summary:

``` r
# ============================================================================
# Comprehensive Research Summary Report
# ============================================================================

print("\n📋 Generating Comprehensive Research Report...")

# Create summary statistics table
summary_stats <- research_data %>%
  group_by(species, sex) %>%
  summarise(
    n = n(),
    mean_mass = round(mean(body_mass_g), 2),
    sd_mass = round(sd(body_mass_g), 2),
    mean_bill_length = round(mean(bill_length_mm), 2),
    sd_bill_length = round(sd(bill_length_mm), 2),
    mean_flipper = round(mean(flipper_length_mm), 2),
    sd_flipper = round(sd(flipper_length_mm), 2),
    .groups = "drop"
  )

print("📊 Comprehensive Summary Statistics:")
print(summary_stats)

# Statistical test summary
print("\n🧪 Statistical Analysis Summary:")
print("="*50)
print("ANOVA Results:")
print(paste("  Species effect on body mass: F =", 
            round(mass_anova_summary[[1]]$`F value`[1], 2),
            ", p =", format.pval(mass_anova_summary[[1]]$`Pr(>F)`[1])))

print("\nMANOVA Results:")  
print(paste("  Species effect on morphometrics: Pillai =", 
            round(manova_summary$stats[1,2], 3),
            ", p =", format.pval(manova_summary$stats[1,6])))

print("\nT-test Results:")
print(paste("  Sex difference in body mass: t =", 
            round(sex_ttest$statistic, 2),
            ", p =", format.pval(sex_ttest$p.value)))

print("\nRegression Results:")
print(paste("  Multiple R-squared =", round(multiple_summary$r.squared, 3)))
print(paste("  Model F-statistic =", round(multiple_summary$fstatistic[1], 2)))
print(paste("  Model p-value =", format.pval(pf(multiple_summary$fstatistic[1], 
            multiple_summary$fstatistic[2], multiple_summary$fstatistic[3], 
            lower.tail = FALSE))))

# Choose the README.md in the subdirectory to get the path.

resultsPath <- dirname(file.choose()) # Uncomment this line to use file chooser for path selection
# resultsPath <- "/../results"

# Export summary results for reporting
summaryResultsFile <- "penguin_summary_stats.csv" 
myFile1 <- paste(resultsPath,summaryResultsFile,sep = "/")
write.csv(summary_stats, myFile1, row.names = FALSE)

# Export regression results for reporting
regressionResultsFile <- "regression_results_stats.csv" 
myFile2 <- paste(resultsPath,regressionResultsFile,sep = "/")
write.csv(tidy_results, myFile2, row.names = FALSE)

print("\n💾 Results exported to CSV files for reporting")

# Close database connection
dbDisconnect(con)
print("\n🔒 Database connection closed")
print("✨ Statistical analysis complete!")
```

## Step 9: ⚡ Run Your Complete Analysis

**⏱️ Final 5 minutes:**

1.  Run your statistical analysis script
2.  Examine the comprehensive output covering:
    -   ANOVA results for species differences
    -   MANOVA for multivariate analysis
    -   T-tests for pairwise comparisons
    -   Linear regression models
    -   Publication-quality visualizations
3.  Note the exported CSV files with results
4.  Observe how database queries enabled efficient analysis

## 🎯 Statistical Insights You've Discovered

**Your analysis reveals:**

-   **Species Differences**: Significant morphometric differences between penguin species
-   **Sexual Dimorphism**: Clear body size differences between males and females
-   **Morphometric Relationships**: Strong correlations between body measurements
-   **Predictive Models**: Flipper length and bill measurements predict body mass
-   **Multivariate Patterns**: Species cluster distinctly in morphometric space

## 🏆 Advanced Techniques Mastered

**✅ You've successfully demonstrated:**

-   Database-driven ANOVA and MANOVA analyses
-   Comprehensive t-test comparisons with effect sizes
-   Multiple regression modeling with diagnostic checking
-   Interactive 3D visualizations from database queries
-   Reproducible research workflows with proper data management
-   Professional statistical reporting with exported results

## 🚀 Optional Extensions (If Time Permits)

### Advanced Analysis Add-ons:

**Discriminant Analysis:**

``` r
library(MASS)
lda_model <- lda(species ~ bill_length_mm + bill_depth_mm + flipper_length_mm + body_mass_g, 
                 data = research_data)
```

**Principal Component Analysis:**

``` r
pca_data <- research_data %>% select(bill_length_mm, bill_depth_mm, flipper_length_mm, body_mass_g)
pca_result <- prcomp(pca_data, scale = TRUE)
```

## 🔧 Quick Troubleshooting

**Problem**: Statistical tests fail\
**Solution**: Check for missing values with `complete.cases(research_data)`

**Problem**: Plots don't display\
**Solution**: Make sure `ggplot2` and `plotly` packages are loaded

**Problem**: Database connection issues\
**Solution**: Verify the database file exists with `file.exists("../data/penguins_research.db")`

------------------------------------------------------------------------

## 🎯 Tutorial 2 Complete

**🎉 Congratulations! You've mastered:**

-   Advanced statistical analysis with database-extracted data
-   Comprehensive ANOVA, MANOVA, and t-test workflows
-   Linear regression modeling with multiple predictors
-   Interactive and static visualization from database queries
-   Professional research reporting with exported results
-   Database-driven reproducible research methods

## 💭 Research Reflection

**Consider these insights:**

-   How do databases enhance statistical analysis workflows?
-   What biological insights did your penguin analysis reveal?
-   How could these methods apply to other research domains?
-   What advantages do you see for database-driven research?

**🌟 You've completed a comprehensive database-driven research project that demonstrates modern data science skills for biological research!**

Ready to add "SQLite Database Analysis" to your data science toolkit! 🐧📊🎯