# Project 03: Sales Data Analytics Using SQL

## Project Overview

This project explores a retail sales dataset covering bikes, accessories, and clothing using MySQL. The analysis progresses from database exploration and data profiling to business insights, performance analysis, customer segmentation, and reusable analytical report views.

The dataset follows a **star schema** consisting of one fact table (`fact_sales`) and two dimension tables (`dim_customers` and `dim_products`).

## Analysis Performed

1. Database Exploration
2. Dimension Exploration
3. Date Exploration
4. Measures Exploration
5. Magnitude Analysis
6. Ranking Analysis
7. Change Over Time Analysis
8. Cumulative Analysis
9. Performance Analysis
10. Data Segmentation
11. Part-to-Whole Analysis
12. Customer Report View
13. Product Report View

## Key Business Findings

- Total revenue reached **29,356,250**, generated across **27,659 distinct orders** and **18,484 customers**.
- **Bikes** contributed approximately **96.46%** of total revenue.
- **2013** was the strongest sales year, generating approximately **16.3 million** in revenue.
- **Mountain-200** product variants occupied the top five product positions by sales.
- Approximately **80% of customers** were classified as New, based on a customer history of less than 12 months.

## Data Quality Notes and Limitations

- Order dates range from December 2010 to January 2014. Therefore, 2010 and 2014 represent partial years.
- **19 sales records** have missing order dates and are excluded from time-based analysis, customer segmentation, and report views where dates are required.
- The `country` field contains `n/a` for 337 customers, while `gender` is missing or marked `n/a` for 15 customers.
- Seven products have no category information.
- Customer age and recency calculations use the dataset's last order date as the reference date rather than the current date.

## Tools and Technologies

- MySQL 8.0+
- MySQL Workbench
- SQL
- Git and GitHub