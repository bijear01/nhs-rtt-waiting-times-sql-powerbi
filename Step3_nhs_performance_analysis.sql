USE [NHS Performance_db];

--1. Let's Check total rows  and exact date range in the main time_series table 
SELECT COUNT (*) AS total_rows,
  MIN(Date) AS earliest_month,
  MAX(Date) AS latest_month,
  COUNT (DISTINCT Provider_code) AS unique_hospitals
From dbo.raw_rtt_timeseries;


--2. Let's check DTA categories so we dont double count Total vs Admitted/Non_admitted)
SELECT 
  DTA,
  COUNT(*) AS row_count,
  SUM(CAST(Total_waiting AS BIGINT)) AS sum_waiting
FROM dbo.raw_rtt_timeseries
GROUP BY DTA;

--3. Let's check Treatment code '999' (Total row) vs individual clinical specialties
SELECT TOP 10
  Treatment_code,
  COUNT(*) AS row_count
FROM dbo.raw_rtt_timeseries
GROUP BY Treatment_Code
ORDER BY row_count DESC;

--4. Let's preview the lookup table to verify column names and 'C_' prefix
SELECT TOP 10 *
FROM dbo.raw_rtt_lookup;