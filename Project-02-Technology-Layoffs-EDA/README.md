# Project 02: Technology Layoffs – Exploratory Data Analysis Using SQL

## Project Overview

This project explores a cleaned technology layoffs dataset using MySQL to identify trends and patterns across companies, industries, countries, funding stages, and time periods. It builds on the data cleaning process completed in Project 01.

## Dataset

- **Source:** [Kaggle – Technology Layoffs Dataset](https://www.kaggle.com/datasets/swaptr/layoffs-2022)
- **Database:** `sql_portfolio`
- **Table:** `layoffs_staging` (cleaned dataset)
- **Records:** 3,973
- **Period:** 2020–December 2026

## Analysis Performed

| Area | Analysis |
|---|---|
| Overview | Total layoffs, date range, and missing values |
| Companies | Highest layoffs, repeated layoffs, and multiple-year layoffs |
| Industry and Stage | Total layoffs, percentage share, and average percentage laid off |
| Geography | Country-wise and city-wise layoffs |
| Time Trends | Yearly, quarterly, monthly, and rolling totals |
| Rankings | Top 5 companies and industries by year |
| Shutdowns | Companies that laid off 100% of their workforce |
| Severity and Funding | Layoff severity categories and funding levels |

## SQL Skills Used

- Aggregate functions (`SUM`, `AVG`, `COUNT`, `MIN`, `MAX`)
- Data grouping and filtering (`GROUP BY`, `HAVING`)
- Conditional logic (`CASE` expressions)
- Common Table Expressions (CTEs)
- Window functions (`DENSE_RANK`, `LAG`, running totals)
- Date and time functions
- Percentage calculations and year-over-year analysis

## Key Findings

- **969,896** employees were recorded as laid off.
- **2023** recorded the highest annual layoffs, with 265,660 employees.
- **Amazon** recorded the highest company-level layoffs (59,810), followed by Intel, Meta, Microsoft, and Dell.
- The **United States** accounted for approximately 70% of recorded layoffs.
- **387 records** reported companies laying off 100% of their workforce.

## Limitations

- `total_laid_off` is missing in 880 records; therefore, the calculated layoff totals may underestimate the actual figures.
- Records missing both layoff figures were removed during the data cleaning process.
- The analysis reflects only the layoffs captured in the available dataset and may not represent all layoffs worldwide.