USE [NHS Performance_db];

--1. Drop tables if re-running scripts
DROP TABLE IF EXISTS dbo.fact_rtt_waitlists;
DROP TABLE IF EXISTS dbo.dim_providers;
DROP TABLE IF EXISTS dbo.dim_treatments;

-- ==============================================================
--2. Let's build hospital lookup table (dim_providers)
-- ================================================================
CREATE TABLE dbo.dim_providers (
    provider_code        VARCHAR(20)    NOT NULL PRIMARY KEY,
    provider_name        NVARCHAR(200)  NULL,
    icb_parent_name      NVARCHAR(200)  NULL
    );
 
-- Let's insert hospitals from the montlhy lookup file 
INSERT INTO dbo.dim_providers (provider_code, provider_name, icb_parent_name)
SELECT 
   LTRIM(RTRIM(Provider_Org_Code)),
   MAX(LTRIM(RTRIM(Provider_Org_Name))),
   MAX(LTRIM(RTRIM(Provider_Parent_Name)))
FROM dbo.raw_rtt_lookup
WHERE Provider_Org_Code IS NOT NULL
GROUP BY LTRIM(RTRIM(Provider_Org_Code));

SELECT * FROM  dbo.dim_providers;

-- Let's Add any historical 2023/2024 provider codes not in the 2026 lookup file 
INSERT INTO dbo.dim_providers (provider_code, provider_name, icb_parent_name)
SELECT DISTINCT 
    LTRIM(RTRIM(t.Provider_Code)),
    'Historical / Merged NHS Provider (' +LTRIM(RTRIM(t.Provider_Code)) + ')',
    'Historical / Unassigned ICB'
FROM dbo.raw_rtt_timeseries t
WHERE T.Provider_Code IS NOT NULL
AND NOT EXISTS (
    SELECT 1 FROM dbo.dim_providers p
WHERE p.provider_code = LTRIM (RTRIM (t.Provider_Code))
);

SELECT * FROM dim_providers

-- =================================================================
--3. Let's build speciality lookup table (dim_treatments)
-- =================================================================
CREATE TABLE dbo.dim_treatments (
treatment_code       VARCHAR(20)     NOT NULL PRIMARY KEY ,
treatment_name       NVARCHAR(200)   NULL
);

SELECT * FROM dim_treatments;

-- Strip 'C' from Treatment_Function_Code  so 'C_130  matches '130
INSERT INTO dbo.dim_treatments (treatment_code, treatment_name)
SELECT
   REPLACE(LTRIM(RTRIM(Treatment_Function_Code)),'C_', ''),
   MAX(LTRIM(RTRIM(Treatment_Function_Name)))
FROM dbo.raw_rtt_lookup
WHERE Treatment_Function_Code IS NOT NULL 
GROUP BY REPLACE (LTRIM(RTRIM(Treatment_Function_Code)),'C_', '')
;

TRUNCATE TABLE dbo.dim_treatments;
INSERT INTO dbo.dim_treatments (treatment_code, treatment_name)
SELECT 
    REPLACE(LTRIM(RTRIM(Treatment_Function_Code)), 'C_', ''),
    MAX(LTRIM(RTRIM(Treatment_Function_Name)))
FROM dbo.raw_rtt_lookup
WHERE Treatment_Function_Code IS NOT NULL
GROUP BY REPLACE(LTRIM(RTRIM(Treatment_Function_Code)), 'C_', '');

SELECT * FROM dbo.dim_treatments

-- ================================================================
--4. Let's build a main waiting list fact table  (fact_rtt_wailists)
-- ===================================================================
CREATE TABLE dbo.fact_rtt_waitlists (
     report_date                  DATE              NOT NULL,
     provider_code                VARCHAR(20)       NOT NULL,
     treatment_code               VARCHAR(20)        NOT NULL,
     dta_status                   VARCHAR(30)       NOT NULL,
     total_waiting                INT               NULL,
     within_18_weeks              INT               NULL,
     over_52_weeks                INT               NULL,
     over_65_weeks                INT               NULL,
     over_78_weeks                INT               NULL,
     over_104_weeks               INT               NULL,
     FOREIGN KEY (provider_code) REFERENCES dbo.dim_providers(provider_code),
     FOREIGN KEY (treatment_code) REFERENCES dbo.dim_treatments(treatment_code)
     );
 SELECT * FROM dbo.fact_rtt_waitlists;

 INSERT INTO dbo.fact_rtt_waitlists
 SELECT 
    COALESCE(TRY_CONVERT(DATE, Date, 103), TRY_CAST(Date AS DATE)),
    LTRIM(RTRIM(Provider_Code)),
    REPLACE(LTRIM(RTRIM(Treatment_Code)), 'C_', ''),
    LTRIM(RTRIM(DTA)),
    TRY_CAST(Total_waiting AS INT),
    TRY_CAST(Total_within_18_weeks AS INT),
    TRY_CAST(Total_52_weeks_plus AS INT),
    TRY_CAST(Total_65_weeks_plus AS INT),
    TRY_CAST(Total_78_weeks_plus AS INT),
    TRY_CAST(Total_104_weeks_plus AS INT)
FROM dbo.raw_rtt_timeseries;

SELECT * FROM dbo.fact_rtt_waitlists;


--5.    Let's do a quick verification check
SELECT
   (SELECT COUNT(*) FROM dbo.dim_providers)      AS   total_providers,
   (SELECT COUNT(*) FROM dbo.dim_treatments)     AS   total_specialities,
   (SELECT COUNT(*) FROM dbo.fact_rtt_waitlists) AS   total_fact_rows;
