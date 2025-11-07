# Activity 05 :: CS301 Fall 2025

## 🐧 SQLite Database Analytics for Research

**Assigned**: 7th Nov 2025

**Expiration Duedate**: 7th Nov 2025, End of class (Please commit your work by the end of class!!!)

![logo](graphics/db_logo.png)

Welcome to Activity 05! You'll learn to harness the power of SQLite databases for data science research using the famous Palmer Penguins datase using R! This activity transforms you from a CSV-dependent analyst into a database-powered researcher ready for real-world data science challenges.

## ⏱️ Time-Optimized Design: 40 Minutes Total

**Tutorial 1**: 25 minutes - Building Your First Research Database (copy-paste friendly!)  
**Tutorial 2**: 15 minutes - Advanced Statistical Analysis with Database Queries

## From Flat Files to Relational Power

Most data science courses stick with CSV files, but real research involves complex, multi-table datasets that are impossible to manage efficiently without databases. SQLite provides the perfect bridge - it's lightweight, requires no server setup, and integrates seamlessly with R for powerful statistical analysis!

## 🐧 Real Research Data: Palmer Penguins

You'll work with the beloved Palmer Penguins dataset containing:

* **Species information** (Adelie, Chinstrap, Gentoo penguins)
* **Morphometric measurements** (bill length/depth, flipper length, body mass)
* **Demographic data** (sex, island locations)
* **Temporal patterns** (study years and seasonal data)
* **Research metadata** (study protocols and measurement standards)

This dataset mirrors real biological research data with multiple related tables and complex relationships!

## Learning Objectives

In this activity, you will:

* Create SQLite databases from CSV data and R dataframes
* Write SQL queries directly in R for data extraction and filtering
* Design relational database schemas with multiple linked tables
* Perform advanced statistical analyses (ANOVA, MANOVA, t-tests, linear modeling) on database data
* Generate publication-quality visualizations from database queries
* Understand when databases outperform flat files for research
* Build reproducible research workflows using database-driven analysis

## Getting Started - Database-Powered Research

This activity emphasizes **hands-on database skills** with **extensive copy-paste code blocks** for maximum learning efficiency:

**Tutorials to complete:**

* [tutorial_01.md](./tutorials/tutorial_01.md): Building Research Databases (25 min)
* [tutorial_02.md](./tutorials/tutorial_02.md): Statistical Analysis & Advanced Queries (15 min)

**Dataset**: Palmer Penguins - Real biological research data perfect for demonstrating database advantages

* All SQL and R code provided in ready-to-use blocks
* Focus on understanding database concepts through practical implementation
* Complete both tutorials to master database-driven statistical analysis

## What You'll Build

By the end of this activity, you'll have:

1. **🗄️ Research Database**: Multi-table SQLite database with proper relationships
2. **📊 Statistical Analysis Pipeline**: Database-powered ANOVA, regression, and visualization workflows
3. **🔬 Reproducible Research Framework**: Template for future database-driven projects

## Why Databases Beat CSV Files

Just in case you are wondering, here is a quick comparison of the advantages of using SQLite databases over flat CSV files for research data management:

**CSV Files:**
❌ Single table limitations  
❌ Data redundancy and inconsistency  
❌ Memory constraints with large datasets  
❌ No data integrity constraints  
❌ Difficult multi-table relationships  

**SQLite Databases:**
✅ Multiple related tables with enforced relationships  
✅ Efficient storage and blazing-fast queries  
✅ Data integrity and validation rules  
✅ Handles massive datasets without memory issues  
✅ Professional-grade data management  
✅ Seamless integration with R and statistical analysis  

## Deliverables

* Your penguin research database (`penguins_research.db`)
* Statistical analysis scripts demonstrating database-powered research
* Publication-quality visualizations generated from database queries
* Reflections on database advantages for research in `writing/reflection.md`

---

## Project Assessment

This is a check mark graded assignment. You will receive full credit for completing the required components of the activity as outlined in the tutorials. Please ensure that you follow all instructions and complete both tutorials.

## GatorGrade

You can check the baseline writing and commit requirements for this lab assignment by running department's assignment checking `gatorgrade` tool. To use `gatorgrade`, you first need to make sure you have Python3 installed (type `python --version` to check). If you do not have Python installed, please see:

- [Setting Up Python on Windows](https://realpython.com/lessons/python-windows-setup/)
- [Python 3 Installation and Setup Guide](https://realpython.com/installing-python/)
- [How to Install Python 3 and Set Up a Local Programming Environment on Windows 10](https://www.digitalocean.com/community/tutorials/how-to-install-python-3-and-set-up-a-local-programming-environment-on-windows-10)

Then, if you have not done so already, you need to install `gatorgrade`:

- First, [install `pipx`](https://pypa.github.io/pipx/installation/)
- Then, install `gatorgrade` with `pipx install gatorgrade`

Finally, you can run `gatorgrade`:

`gatorgrade --config config/gatorgrade.yml`

## Submitting Your Work

Use GitHub to submit your work. The commands are the following.

```bash
git add -A
git commit -m "add meaningful commit message"
git push
```

## Seeking Assistance

* Extra resources for using markdown include;
  + [Markdown Tidbits](https://www.youtube.com/watch?v=cdJEUAy5IyA)
  + [Markdown Cheatsheet](https://github.com/adam-p/markdown-here/wiki/Markdown-Cheatsheet)
* Do not forget to use the above git commands to push your work to the cloud for the instructor to grade your assignment. You can go to your GitHub repository using your browser to verify that your files have been submitted. Please see the TL’s or the instructor if you have any questions about assignment submission.

Students who have questions about this project outside of the lab time are invited to ask them in the course's Discord channel or during instructor's or TL's office hours.

---
*Ready to revolutionize your data science workflow with database power? Let's dive into the world of SQLite research databases! 🐧📊*