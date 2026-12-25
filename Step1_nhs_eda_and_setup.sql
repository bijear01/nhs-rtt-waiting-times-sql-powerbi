USE [NHS Performance_db];

-- 1. Check total rows and exact date range in your main time-series table
SELECT 
    COUNT(*) AS total_rows,
    MIN(Date) AS earliest_month,
    MAX(Date) AS latest_month,
    COUNT(DISTINCT Provider_Code) AS unique_hospitals
FROM dbo.raw_rtt_timeseries;

-- 2. Check DTA categories (crucial so we don't double-count Total vs Admitted/Non-Admitted)
SELECT 
    DTA, 
    COUNT(*) AS row_count,
    SUM(CAST(Total_waiting AS BIGINT)) AS sum_waiting
FROM dbo.raw_rtt_timeseries
GROUP BY DTA;

-- 3. Check Treatment Code '999' (Total row) vs individual clinical specialties
SELECT TOP 10
    Treatment_Code,
    COUNT(*) AS row_count
FROM dbo.raw_rtt_timeseries
GROUP BY Treatment_Code
ORDER BY row_count DESC;

-- 4. Preview your lookup table to verify column names and 'C_' prefix
SELECT TOP 10 *
FROM dbo.raw_rtt_lookup;
