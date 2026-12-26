/*
Project: Technology Layoffs - Exploratory Data Analysis
Database: sql_portfolio | Table: layoffs_staging | MySQL 8+
Dataset: Kaggle - Technology Layoffs

Objective: Identify layoff trends across companies, industries,
locations, funding stages and time periods.

Notes:
- 3,973 rows; `date` is stored as DATE.
- total_laid_off has missing values, so totals are underestimates.
- Percentage averages exclude missing values.
*/

-- 1. DATASET OVERVIEW
-- 1.1 Overall summary
SELECT COUNT(*) AS layoff_events,
       COUNT(DISTINCT company) AS companies,
       COUNT(DISTINCT industry) AS industries,
       COUNT(DISTINCT country) AS countries,
       MIN(`date`) AS first_date,
       MAX(`date`) AS last_date,
       SUM(total_laid_off) AS total_laid_off
FROM layoffs_staging;

-- 1.2 Missing values
SELECT SUM(total_laid_off IS NULL) AS missing_total,
       SUM(percentage_laid_off IS NULL) AS missing_percentage,
       SUM(funds_raised IS NULL) AS missing_funds
FROM layoffs_staging;

-- 1.3 Size of a layoff
SELECT MIN(total_laid_off) AS smallest,
       ROUND(AVG(total_laid_off), 1) AS average,
       MAX(total_laid_off) AS largest,
       MAX(percentage_laid_off) AS max_percentage
FROM layoffs_staging;

-- 2. COMPANIES
-- 2.1 Top 10 by employees laid off
SELECT company, SUM(total_laid_off) AS total
FROM layoffs_staging
GROUP BY company
ORDER BY total DESC
LIMIT 10;

-- 2.2 Most layoff rounds
SELECT company, COUNT(*) AS layoff_rounds, SUM(total_laid_off) AS total
FROM layoffs_staging
GROUP BY company
HAVING COUNT(*) > 1
ORDER BY layoff_rounds DESC, total DESC
LIMIT 10;

-- 2.3 Largest single layoffs
SELECT company, `date`, total_laid_off, percentage_laid_off
FROM layoffs_staging
ORDER BY total_laid_off DESC
LIMIT 10;

-- 2.4 Companies with layoffs in multiple years
SELECT company, COUNT(*) AS layoff_events,
       COUNT(DISTINCT YEAR(`date`)) AS affected_years,
       SUM(total_laid_off) AS total
FROM layoffs_staging
GROUP BY company
HAVING COUNT(DISTINCT YEAR(`date`)) > 1
ORDER BY affected_years DESC, total DESC;

-- 3. INDUSTRY AND FUNDING STAGE
-- 3.1 By industry, with share of total
SELECT industry, COUNT(*) AS layoff_events, SUM(total_laid_off) AS total,
       ROUND(AVG(percentage_laid_off) * 100, 1) AS avg_percentage,
       ROUND(100 * SUM(total_laid_off) / SUM(SUM(total_laid_off)) OVER (), 2) AS share_pct
FROM layoffs_staging
GROUP BY industry
ORDER BY total DESC;

-- 3.2 By funding stage
SELECT stage, COUNT(*) AS layoff_events, SUM(total_laid_off) AS total,
       ROUND(AVG(percentage_laid_off) * 100, 1) AS avg_percentage
FROM layoffs_staging
GROUP BY stage
ORDER BY total DESC;

-- 4. GEOGRAPHY
-- 4.1 Countries with share of global total
SELECT country, SUM(total_laid_off) AS total,
       ROUND(100 * SUM(total_laid_off) / SUM(SUM(total_laid_off)) OVER (), 2) AS share_pct
FROM layoffs_staging
GROUP BY country
ORDER BY total DESC;

-- 4.2 Top 10 cities
SELECT location, country, SUM(total_laid_off) AS total
FROM layoffs_staging
GROUP BY location, country
ORDER BY total DESC
LIMIT 10;

-- 5. TIME TRENDS
-- 5.1 Yearly totals and year-over-year change
WITH yearly AS (
    SELECT YEAR(`date`) AS yr, SUM(total_laid_off) AS total
    FROM layoffs_staging
    GROUP BY yr
)
SELECT yr, total,
       ROUND(100 * (total - LAG(total) OVER (ORDER BY yr))
             / LAG(total) OVER (ORDER BY yr), 1) AS yoy_change_pct
FROM yearly
ORDER BY yr;

-- 5.2 Monthly totals with rolling total
WITH monthly AS (
    SELECT DATE_FORMAT(`date`, '%Y-%m') AS ym, SUM(total_laid_off) AS total
    FROM layoffs_staging
    GROUP BY ym
)
SELECT ym, total, SUM(total) OVER (ORDER BY ym) AS rolling_total
FROM monthly
ORDER BY ym;

-- 5.3 Seasonality: calendar months across all years
SELECT MONTH(`date`) AS month_no, COUNT(*) AS layoff_events,
       SUM(total_laid_off) AS total
FROM layoffs_staging
GROUP BY month_no
ORDER BY month_no;

-- 5.4 Quarterly trend
SELECT YEAR(`date`) AS yr, QUARTER(`date`) AS qtr,
       COUNT(*) AS layoff_events, SUM(total_laid_off) AS total
FROM layoffs_staging
GROUP BY yr, qtr
ORDER BY yr, qtr;

-- 6. TOP 5 PER YEAR
-- 6.1 Companies
WITH company_year AS (
    SELECT company, YEAR(`date`) AS yr, SUM(total_laid_off) AS total
    FROM layoffs_staging
    GROUP BY company, yr
), ranked AS (
    SELECT *, DENSE_RANK() OVER (PARTITION BY yr ORDER BY total DESC) AS rnk
    FROM company_year
    WHERE total IS NOT NULL
)
SELECT * FROM ranked WHERE rnk <= 5 ORDER BY yr, rnk;

-- 6.2 Industries
WITH industry_year AS (
    SELECT industry, YEAR(`date`) AS yr, SUM(total_laid_off) AS total
    FROM layoffs_staging
    GROUP BY industry, yr
), ranked AS (
    SELECT *, DENSE_RANK() OVER (PARTITION BY yr ORDER BY total DESC) AS rnk
    FROM industry_year
    WHERE total IS NOT NULL
)
SELECT * FROM ranked WHERE rnk <= 5 ORDER BY yr, rnk;

-- 7. SHUTDOWNS (100% LAID OFF)
-- 7.1 Companies that laid off 100%
SELECT company, industry, country, `date`, total_laid_off, funds_raised
FROM layoffs_staging
WHERE percentage_laid_off = 1
ORDER BY funds_raised DESC;

-- 7.2 Shutdowns by industry
SELECT industry, COUNT(*) AS shutdowns
FROM layoffs_staging
WHERE percentage_laid_off = 1
GROUP BY industry
ORDER BY shutdowns DESC;

-- 7.3 Shutdowns by year
SELECT YEAR(`date`) AS yr, COUNT(*) AS shutdowns
FROM layoffs_staging
WHERE percentage_laid_off = 1
GROUP BY yr
ORDER BY yr;

-- 8. SEVERITY AND FUNDING
-- 8.1 Layoff severity bands
SELECT CASE
         WHEN percentage_laid_off IS NULL THEN 'Unknown'
         WHEN percentage_laid_off = 1 THEN '100% (shutdown)'
         WHEN percentage_laid_off >= 0.5 THEN '50-99%'
         WHEN percentage_laid_off >= 0.2 THEN '20-49%'
         ELSE 'Below 20%'
       END AS severity,
       COUNT(*) AS layoff_events
FROM layoffs_staging
GROUP BY severity
ORDER BY layoff_events DESC;

-- 8.2 Funding level vs layoff severity (funds_raised in USD millions)
SELECT CASE
         WHEN funds_raised IS NULL THEN 'Unknown'
         WHEN funds_raised < 50 THEN 'Under 50M'
         WHEN funds_raised < 250 THEN '50M-249M'
         WHEN funds_raised < 1000 THEN '250M-999M'
         ELSE '1B and above'
       END AS funding_band,
       COUNT(*) AS layoff_events,
       ROUND(AVG(percentage_laid_off) * 100, 1) AS avg_percentage,
       SUM(percentage_laid_off = 1) AS shutdowns
FROM layoffs_staging
GROUP BY funding_band
ORDER BY avg_percentage DESC;