# nhs-rtt-waiting-times-sql-powerbi
End-to-end NHS England Referral to Treatment (RTT) waiting list and London hospital performance analysis using SQL Server (T-SQL) and Power BI.


NHS Elective Waiting Times (RTT) & Hospital Performance Analysis (SQL Server & Power BI)


📌 Project Overview

An end-to-end healthcare data engineering and business intelligence project analysing 317,654 monthly Referral to Treatment (RTT) records across 595 NHS healthcare providers in England (April 2023 – October 2026) using Microsoft SQL Server (T-SQL) and Power BI.
Designed to mirror real-world NHS Band 4 / Band 5 Information Analyst reporting workflows, this project tracks national elective waiting list recovery, clinical specialty bottlenecks, and London NHS Trust performance against the 92% NHS Constitutional Standard.

🗄️ Data Architecture & NHS Domain Rules

Official datasets from NHS England (raw_rtt_timeseries and raw_rtt_lookup) were audited in SQL Server and modelled into a clean 3NF Star Schema:
• dbo.dim_providers (595 rows): Official NHS Organisation Data Service (ODS) codes (provider_code PK), full Trust/Provider names (provider_name), and Integrated Care Board groupings (icb_parent_name).
• dbo.dim_treatments (24 rows): Standardised NHS Treatment Function codes (treatment_code PK) and clinical specialty names (treatment_name).
• dbo.fact_rtt_waitlists (317,654 rows): Monthly waiting list snapshots (report_date, dta_status, total_waiting, within_18_weeks, over_52_weeks, over_65_weeks, over_78_weeks, over_104_weeks).

Preventing Double-Counting (NHS Data Hygiene)

• DTA Filtering: Separated dta_status = 'Total' from 'With DTA' (inpatient surgical subset) in both T-SQL queries and Power BI CALCULATE DAX measures so surgical pathways are never counted twice.
• Summary Code Exclusion: Filtered treatment_code = '999' for Trust-wide totals and excluded '999' (<> '999') when ranking individual clinical specialties.

📊 Key Analytical Findings (October 2026 Snapshot)

• National Elective Backlog: 7.08 million active pathways across England, with 65.83% seen within 18 weeks (against the 92% constitutional target) and 114,000 patients waiting 52+ weeks.
• Multi-Year Trajectory (Apr 2023 – Oct 2026): Active waiting lists peaked at 7.77 million in September 2023 before declining steadily through 2025–2026 alongside sustained reductions in 52+ week backlogs.
• Top Clinical Specialty Bottlenecks: Trauma & Orthopaedics, Gynaecology, and Ear, Nose & Throat (ENT) hold the largest 52+ week backlogs requiring targeted surgical and outpatient capacity.
• London ICB Benchmarking: London providers hold 1,290,733 waiting pathways with an overall 18-week compliance of 68.83% (outperforming the 65.83% national average) and 14,017 patients waiting 52+ weeks—led by large acute trusts including King's College Hospital (1,996), Guy's and St Thomas' (1,298), and Barts Health (1,274).

📈 Power BI Dashboard Preview


### Page 1: National & Regional RTT Overview
![National RTT Overview](national%20and%20regional%20RTT%20Overview.png)

### Page 2: London NHS Trusts Benchmarking
![London NHS Trusts Benchmarking](London%20NHS%20Trust%20benchmarking.png)


📂 Repository Structure

1. 01_nhs_eda_and_setup.sql — Data audit, date boundary verification, DTA and 999 summary checks.
2. 02_nhs_star_schema.sql — Creation of dim_providers, dim_treatments, and fact_rtt_waitlists with Primary/Foreign Keys and ROW_NUMBER() deduplication.
3. 03_nhs_performance_analysis.sql — 5 operational SQL queries covering multi-year trends, Trust compliance rankings, specialty bottlenecks, London ICB comparisons, and DTA surgical pressure.
4. nhs_rtt_performance_dashboard.pbix — Interactive 2-page Power BI report with custom CALCULATE / DIVIDE DAX measures.
