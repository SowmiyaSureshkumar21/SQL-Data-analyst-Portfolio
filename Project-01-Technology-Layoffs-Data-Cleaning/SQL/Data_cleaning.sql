/*
============================================================================
Project:        Technology Layoffs - Data Cleaning
Database:       sql_portfolio
Tool:           MySQL
Dataset Source: Kaggle - Technology Layoffs Dataset
Description:    Data cleaning and preparation of technology layoffs data.
============================================================================

Data Cleaning Objectives:
    1. Identify and remove duplicate records.
    2. Handle missing and NULL values.
    3. Standardize inconsistent data.
    4. Correct data types.
    5. Validate the cleaned dataset.

============================================================================
*/


-- ==========================================================================
-- STEP 1: Create Database
-- ==========================================================================

CREATE DATABASE IF NOT EXISTS sql_portfolio;

USE sql_portfolio;


-- ==========================================================================
-- STEP 2: Import Raw Dataset into MySQL
-- ==========================================================================

/*
Import the CSV file using MySQL Workbench:

1. Open MySQL Workbench and connect to your MySQL server.
2. Select the sql_portfolio database.
3. Right-click the database and select Table Data Import Wizard.
4. Browse and select the downloaded layoffs.csv file.
5. Select "Create new table".
6. Enter the table name as layoffs.
7. Review the column names and data types.
8. Complete the import process.

Note:
The imported table will be treated as the raw table.
No cleaning or modification will be performed on this table.
*/


-- ==========================================================================
-- STEP 3: Inspect Raw Dataset
-- ==========================================================================

-- Retrieve all records from the raw table.

SELECT *
FROM layoffs;

-- Check the total number of records.

SELECT COUNT(*) AS total_records
FROM layoffs;

-- Inspect the table structure.

DESCRIBE layoffs;


-- ==========================================================================
-- STEP 4: Create Staging Table
-- ==========================================================================

/*
Create a staging table with the same structure as the raw table.
All data cleaning operations will be performed on this table.

The raw table will remain unchanged to preserve the original dataset.
*/

DROP TABLE IF EXISTS layoffs_staging;

CREATE TABLE layoffs_staging
LIKE layoffs;


-- ==========================================================================
-- STEP 5: Load Data into Staging Table
-- ==========================================================================

-- Copy all records from the raw table into the staging table.

INSERT INTO layoffs_staging
SELECT *
FROM layoffs;


-- ==========================================================================
-- STEP 6: Validate Staging Table
-- ==========================================================================

-- Retrieve records from the staging table.

SELECT *
FROM layoffs_staging;

-- Compare record counts between raw and staging tables.

SELECT
    (SELECT COUNT(*) FROM layoffs) AS raw_records,
    (SELECT COUNT(*) FROM layoffs_staging) AS staging_records;

-- Inspect the staging table structure.

DESCRIBE layoffs_staging;

/*
============================================================================
DATA CLEANING METHODOLOGY
============================================================================

The data cleaning process will follow these major steps:
1. IDENTIFY AND REMOVE DUPLICATES

2. STANDARDIZE DATA AND FIX ERRORS

3. HANDLE NULL AND MISSING VALUES

4. REMOVE UNNECESSARY ROWS AND COLUMNS

5. VALIDATE THE CLEANED DATA

============================================================================
*/

-- ==========================================================================
-- STEP 7: Identify Duplicate Records
-- ==========================================================================

-- Check for exact duplicate records across all columns.
-- ROW_NUMBER() assigns a sequential number to each record within a group.
-- Records with row_num > 1 are considered duplicates.

WITH duplicate_cte AS
(
    SELECT *,
        ROW_NUMBER() OVER (
            PARTITION BY company, location, total_laid_off, `date`,
                percentage_laid_off, industry, `source`, stage,
                funds_raised, country, date_added
        ) AS row_num
    FROM layoffs_staging
)
SELECT *
FROM duplicate_cte
WHERE row_num > 1;

-- Result: 0 rows returned.
-- No exact duplicate records were identified.

-- ==========================================================================
-- STEP 8: STANDARDIZE DATA AND FIX ERRORS
-- ==========================================================================

SET SQL_SAFE_UPDATES = 0;

-- 1. Extra spaces (16 company names, 3 sources)
UPDATE layoffs_staging
SET company = TRIM(company), `source` = TRIM(`source`);

-- 2. Same country, two spellings
UPDATE layoffs_staging
SET country = 'United Arab Emirates'
WHERE country = 'UAE';

-- 3. Remove the ", Non-U.S." tag from locations
UPDATE layoffs_staging
SET location = REPLACE(location, ', Non-U.S.', '');

-- 4. Same city, different spellings
UPDATE layoffs_staging SET location = 'Malmö' WHERE location LIKE 'Malm_';
UPDATE layoffs_staging SET location = 'Düsseldorf' WHERE location LIKE 'D_sseldorf';
UPDATE layoffs_staging SET location = 'Shenzhen' WHERE location = 'Shenzen';
UPDATE layoffs_staging SET location = 'Gdynia' WHERE location = 'Gydnia';
UPDATE layoffs_staging SET location = 'Fredericton' WHERE location = 'Ferdericton';

-- 5. Blanks to NULL
UPDATE layoffs_staging
SET total_laid_off = NULLIF(total_laid_off, ''),
    percentage_laid_off = NULLIF(percentage_laid_off, ''),
    funds_raised = NULLIF(funds_raised, ''),
    industry = NULLIF(industry, ''),
    stage = NULLIF(stage, ''),
    country = NULLIF(country, ''),
    location = NULLIF(location, '');

-- 6. Text to real dates (run once)
UPDATE layoffs_staging
SET `date` = STR_TO_DATE(NULLIF(`date`, ''), '%m/%d/%Y'),
    date_added = STR_TO_DATE(NULLIF(date_added, ''), '%m/%d/%Y');

-- 7. Correct data types
ALTER TABLE layoffs_staging
    MODIFY `date` DATE,
    MODIFY date_added DATE,
    MODIFY total_laid_off INT,
    MODIFY percentage_laid_off DECIMAL(5,2),
    MODIFY funds_raised DECIMAL(10,2);


-- ==========================================================================
-- STEP 9: REMOVE UNNECESSARY ROWS
-- ==========================================================================

-- Identify records where both total_laid_off and percentage_laid_off
-- are NULL.

SELECT *
FROM layoffs_staging
WHERE total_laid_off IS NULL
  AND percentage_laid_off IS NULL;


-- Delete records where both total_laid_off and percentage_laid_off
-- are NULL.

DELETE FROM layoffs_staging
WHERE total_laid_off IS NULL
  AND percentage_laid_off IS NULL;

-- ==========================================================================
-- STEP 10: REVIEW THE CLEANED DATASET
-- ==========================================================================

-- Review the records of the cleaned dataset.

SELECT *
FROM layoffs_staging;


-- ==========================================================================
-- DATA CLEANING COMPLETED
-- ==========================================================================

-- All major data-cleaning steps have been completed:
-- 1. Removed duplicate records.
-- 2. Standardized text fields and corrected inconsistencies.
-- 3. Handled NULL and blank values.
-- 4. Removed unnecessary rows with no layoff information.
-- 5. Reviewed the cleaned dataset.

-- The cleaned dataset is ready for Exploratory Data Analysis (EDA).