# Project 01: Technology Layoffs – Data Cleaning Using SQL

## 1. Project Overview

This project focuses on cleaning and preparing a real-world technology layoffs dataset using SQL (MySQL).

The dataset contains global technology-sector layoff records from the COVID-19 pandemic period (2020) onward. It captures workforce reductions across companies, industries, and geographical locations, providing insights into employment trends and the impact of economic conditions on the technology sector.

The primary objective is to improve data quality by identifying and handling duplicate records, missing values, inconsistent entries, and data formatting issues. The cleaned dataset will serve as a reliable foundation for further Exploratory Data Analysis (EDA).

## 2. Dataset Information

- **Dataset Name:** Technology Layoffs
- **Source:** Kaggle
- **Dataset Link:** [Technology Layoffs Dataset](https://www.kaggle.com/datasets/swaptr/layoffs-2022)
- **File Format:** CSV
- **Database:** MySQL

## 3. Data Cleaning Objectives

The following data cleaning operations were performed:

1. **Data Inspection:** Examine the dataset structure, columns, and data types.
2. **Duplicate Removal:** Identify and eliminate duplicate records.
3. **Missing Value Handling:** Identify and handle NULL and blank values.
4. **Data Standardization:** Correct inconsistent entries and formatting.
5. **Data Type Correction:** Convert columns into appropriate data types.
6. **Unnecessary Data Removal:** Remove irrelevant records or columns, where applicable.
7. **Data Validation:** Verify the cleaned dataset for accuracy and consistency.

## 4. Tools & Technologies

- MySQL
- MySQL Workbench
- SQL
- Visual Studio Code
- GitHub

## 5. Project Workflow

1. Import the raw CSV dataset.
2. Inspect the dataset.
3. Create staging tables to preserve the original data.
4. Identify and remove duplicate records.
5. Handle missing and NULL values.
6. Standardize inconsistent data.
7. Correct data types.
8. Validate the cleaned dataset.

**Workflow:**
Raw Dataset → Data Inspection → Staging Table Creation → Data Cleaning → Data Validation → Clean Dataset

## 6. Expected Outcome

A structured, cleaned, and validated dataset ready for Exploratory Data Analysis (EDA) to identify trends and patterns in global technology-sector layoffs.

## 7. Project Structure

```
Data cleaning/
│
├── Dataset/
│   └── layoffs.csv
│
├── SQL/
│   └── 01_data_cleaning.sql
│
└── README.md
```

## 8. Key Learning Outcomes

- Practical experience with SQL data cleaning techniques.
- Understanding duplicate identification and removal using ROW_NUMBER().
- Handling NULL and blank values.
- Applying string functions such as TRIM().
- Working with staging tables to preserve raw data.
- Improving data quality through validation queries.