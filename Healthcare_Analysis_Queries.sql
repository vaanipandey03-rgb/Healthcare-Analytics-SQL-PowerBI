CREATE DATABASE healthcare_analysis;

USE healthcare_analysis;

CREATE TABLE healthcare_data(
    Name VARCHAR(100),
    Age INT,
    Gender VARCHAR(20),
    Blood_Type VARCHAR(10),
    Medical_Condition VARCHAR(50),
	Date_of_Admission DATE,
    Doctor VARCHAR(100),
    Hospital VARCHAR(150),
    Insurance_Provider VARCHAR(50),
    Billing_Amount DECIMAL(12,2),
    Room_Number INT,
    Admission_Type VARCHAR(20),
    Discharge_Date DATE,
    Medication VARCHAR(50),
    Test_Results VARCHAR(30)
);

DESCRIBE healthcare_data;

SELECT count(*) FROM healthcare_data;

-- ANALYSIS 1 – Missing Values Analysis
-- Objective: Identify missing or NULL values across all 15 columns.

SELECT
    COUNT(*) AS total_records,
    SUM(Name IS NULL) AS missing_name,
    SUM(Age IS NULL) AS missing_age,
    SUM(Gender IS NULL) AS missing_gender,
    SUM(Blood_Type IS NULL) AS missing_blood_type,
    SUM(Medical_Condition IS NULL) AS missing_condition,
    SUM(Date_of_Admission IS NULL) AS missing_admission_date,
    SUM(Doctor IS NULL) AS missing_doctor,
    SUM(Hospital IS NULL) AS missing_hospital,
    SUM(Insurance_Provider IS NULL) AS missing_insurance,
    SUM(Billing_Amount IS NULL) AS missing_billing,
    SUM(Room_Number IS NULL) AS missing_room,
    SUM(Admission_Type IS NULL) AS missing_admission_type,
    SUM(Discharge_Date IS NULL) AS missing_discharge_date,
    SUM(Medication IS NULL) AS missing_medication,
    SUM(Test_Results IS NULL) AS missing_test_results
FROM healthcare_data;
 
SELECT *
FROM healthcare_data
LIMIT 10;

SELECT COUNT(*) AS Total_Records
FROM healthcare_data;

-- Check blank values in text columns

SELECT
    COUNT(*) AS total_records,
    SUM(TRIM(Name) = '') AS blank_name,
    SUM(TRIM(Gender) = '') AS blank_gender,
    SUM(TRIM(Blood_Type) = '') AS blank_blood_type,
    SUM(TRIM(Medical_Condition) = '') AS blank_condition,
    SUM(TRIM(Doctor) = '') AS blank_doctor,
    SUM(TRIM(Hospital) = '') AS blank_hospital,
    SUM(TRIM(Insurance_Provider) = '') AS blank_insurance,
    SUM(TRIM(Admission_Type) = '') AS blank_admission_type,
    SUM(TRIM(Medication) = '') AS blank_medication,
    SUM(TRIM(Test_Results) = '') AS blank_test_results
FROM healthcare_data;

# Finding: No NULL or blank values were found across the 15 columns in the dataset. All records contain values in the checked fields.

# Business Insight: The absence of missing values improves data completeness and reduces the need for additional missing-value treatment before performing further analysis.

-- ANALYSIS 2 – Duplicate Records Analysis

-- Objective: Identify and remove exact duplicate records.

SELECT
    Name,
    Age,
    Gender,
    Blood_Type,
    Medical_Condition,
    Date_of_Admission,
    Doctor,
    Hospital,
    Insurance_Provider,
    Billing_Amount,
    Room_Number,
    Admission_Type,
    Discharge_Date,
    Medication,
    Test_Results,
    COUNT(*) AS Duplicate_Count
FROM healthcare_data
GROUP BY
    Name,
    Age,
    Gender,
    Blood_Type,
    Medical_Condition,
    Date_of_Admission,
    Doctor,
    Hospital,
    Insurance_Provider,
    Billing_Amount,
    Room_Number,
    Admission_Type,
    Discharge_Date,
    Medication,
    Test_Results
HAVING COUNT(*) > 1;

SELECT SUM(Duplicate_Count - 1) AS Extra_Duplicate_Rows
FROM (
    SELECT COUNT(*) AS Duplicate_Count
    FROM healthcare_data
    GROUP BY
        Name, Age, Gender, Blood_Type,
        Medical_Condition, Date_of_Admission,
        Doctor, Hospital, Insurance_Provider,
        Billing_Amount, Room_Number,
        Admission_Type, Discharge_Date,
        Medication, Test_Results
    HAVING COUNT(*) > 1
) AS Duplicates;

-- Step2: Check how many duplicate groups have 2, 3, 4 or more records

SELECT
    Duplicate_Count,
    COUNT(*) AS Total_Groups
FROM
(
    SELECT COUNT(*) AS Duplicate_Count
    FROM healthcare_data
    GROUP BY
        Name, Age, Gender, Blood_Type,
        Medical_Condition, Date_of_Admission,
        Doctor, Hospital, Insurance_Provider,
        Billing_Amount, Room_Number,
        Admission_Type, Discharge_Date,
        Medication, Test_Results
    HAVING COUNT(*) > 1
) AS Duplicates
GROUP BY Duplicate_Count
ORDER BY Duplicate_Count;

-- STEP3: CREATE BACKUP OF ORIGINAL DATA

-- Purpose:
-- Create a separate copy of the original dataset.
-- This protects original data before performing cleaning operations.

CREATE TABLE healthcare_data_backup AS
SELECT *
FROM healthcare_data;

-- Step4: Check total records in original table

SELECT
    COUNT(*) AS Original_Records
FROM healthcare_data;

-- Step5: Check total records in backup table

SELECT
    COUNT(*) AS Backup_Records
FROM healthcare_data_backup;

-- STEP6 : REMOVE EXACT DUPLICATE RECORDS

-- Purpose:
-- Create a new cleaned table by removing exact duplicate records.
-- Original table will remain unchanged.

CREATE TABLE healthcare_data_clean AS

SELECT
    Name,
    Age,
    Gender,
    Blood_Type,
    Medical_Condition,
    Date_of_Admission,
    Doctor,
    Hospital,
    Insurance_Provider,
    Billing_Amount,
    Room_Number,
    Admission_Type,
    Discharge_Date,
    Medication,
    Test_Results

FROM
(
    SELECT*,
    -- Assign a unique row number to identical records
        ROW_NUMBER() OVER (
            PARTITION BY
                Name,
                Age,
                Gender,
                Blood_Type,
                Medical_Condition,
                Date_of_Admission,
                Doctor,
                Hospital,
                Insurance_Provider,
                Billing_Amount,
                Room_Number,
                Admission_Type,
                Discharge_Date,
                Medication,
                Test_Results

            ORDER BY Name
        ) AS Row_Num

    FROM healthcare_data

) AS Duplicate_Check
WHERE Row_Num = 1;

-- Step7: Check total records after duplicate removal

SELECT
    COUNT(*) AS Cleaned_Records
FROM healthcare_data_clean;

-- STEP 8: Compare record counts across all tables

SELECT
    'Original Table' AS Table_Name,
    COUNT(*) AS Total_Records
FROM healthcare_data

UNION ALL

SELECT
    'Backup Table',
    COUNT(*)
FROM healthcare_data_backup

UNION ALL

SELECT
    'Cleaned Table',
    COUNT(*)
FROM healthcare_data_clean;

-- STEP9 : Verify duplicate removal
-- Purpose: Check whether exact duplicate records
-- are still present in the cleaned table.

SELECT
    COUNT(*) AS Remaining_Duplicate_Groups
FROM
(
    SELECT
        Name,
        Age,
        Gender,
        Blood_Type,
        Medical_Condition,
        Date_of_Admission,
        Doctor,
        Hospital,
        Insurance_Provider,
        Billing_Amount,
        Room_Number,
        Admission_Type,
        Discharge_Date,
        Medication,
        Test_Results
    FROM healthcare_data_clean

    GROUP BY
        Name,
        Age,
        Gender,
        Blood_Type,
        Medical_Condition,
        Date_of_Admission,
        Doctor,
        Hospital,
        Insurance_Provider,
        Billing_Amount,
        Room_Number,
        Admission_Type,
        Discharge_Date,
        Medication,
        Test_Results

    HAVING COUNT(*) > 1
) AS Remaining_Duplicates;

# Finding: Identified and removed 534 exact duplicate records from the original dataset of 55,500 records. 
-- The cleaned dataset contains 54,966 records, with no remaining exact duplicate groups.

# Business Insight: Removing duplicate records helps maintain accurate patient counts and prevents repeated records from affecting analytical results and business reporting.

-- ANALYSIS 3 – Patient Age Validation

-- Objective: Identify invalid or suspicious patient age values.

SELECT
    MIN(Age) AS Minimum_Age,
    MAX(Age) AS Maximum_Age,
    COUNT(CASE WHEN Age < 0 THEN 1 END) AS Negative_Age_Count,
    COUNT(CASE WHEN Age > 120 THEN 1 END) AS Suspicious_Age_Count
FROM healthcare_data_clean;

# Finding: Patient ages range from 13 to 89 years. No negative or unusually high age values (above 120) were found.
# Business Insight: Validating patient ages helps ensure reliable age-based analysis and reduces the risk of incorrect conclusions caused by unrealistic age values.

-- ANALYSIS 4 – Billing Amount Analysis

-- Objective: To identify unusual or potentially incorrect billing amounts, investigate negative billing records,and understand their financial impact across different healthcare categories.

-- Step1: Checked minimum, maximum, negative, zero and missing billing values.
SELECT
    MIN(Billing_Amount) AS Minimum_Billing,
    MAX(Billing_Amount) AS Maximum_Billing,

    SUM(Billing_Amount < 0) AS Negative_Billing_Count,

    SUM(Billing_Amount = 0) AS Zero_Billing_Count,

    SUM(Billing_Amount IS NULL) AS Missing_Billing_Count

FROM healthcare_data_clean;

-- STEP2: Inspect negative billing records
-- Purpose: Understand negative billing entries before deciding whether correction is required.

SELECT
    Name,
    Age,
    Hospital,
    Insurance_Provider,
    Medical_Condition,
    Billing_Amount,
    Admission_Type
FROM healthcare_data_clean
WHERE Billing_Amount < 0
ORDER BY Billing_Amount ASC;

-- STEP3 : Hospital-wise negative billing analysis
-- Purpose: Identify hospitals having negative billing entries.

SELECT
    Hospital,
    COUNT(*) AS Negative_Billing_Records,
    MIN(Billing_Amount) AS Minimum_Billing,
    MAX(Billing_Amount) AS Maximum_Billing
FROM healthcare_data_clean
WHERE Billing_Amount < 0
GROUP BY Hospital
ORDER BY Negative_Billing_Records DESC;

-- STEP4 : Calculate total and negative billing record
-- Purpose: Understand the total financial impact of negative billing entries.

SELECT
    COUNT(*) AS Negative_Records,

    ROUND(SUM(Billing_Amount), 2) AS Total_Negative_Billing,

    ROUND(AVG(Billing_Amount), 2) AS Average_Negative_Billing,

    ROUND(MIN(Billing_Amount), 2) AS Lowest_Billing,

    ROUND(MAX(Billing_Amount), 2) AS Highest_Negative_Billing

FROM healthcare_data_clean
WHERE Billing_Amount < 0;

-- STEP 5: Investigate negative billing records by admission type.

SELECT
    Admission_Type,
    COUNT(*) AS Negative_Billing_Records,
    ROUND(SUM(Billing_Amount), 2) AS Total_Negative_Billing,
    ROUND(AVG(Billing_Amount), 2) AS Average_Negative_Billing
FROM healthcare_data_clean
WHERE Billing_Amount < 0
GROUP BY Admission_Type
ORDER BY Negative_Billing_Records DESC;

-- STEP 6: Analyze negative billing records by insurance provider.

SELECT
    Insurance_Provider,
    COUNT(*) AS Negative_Billing_Records,
    ROUND(SUM(Billing_Amount), 2) AS Total_Negative_Billing,
    ROUND(AVG(Billing_Amount), 2) AS Average_Negative_Billing
FROM healthcare_data_clean
WHERE Billing_Amount < 0
GROUP BY Insurance_Provider
ORDER BY Negative_Billing_Records DESC;

-- STEP 7: Analyze negative billing records by medical condition.

SELECT
    Medical_Condition,
    COUNT(*) AS Negative_Billing_Records,
    ROUND(SUM(Billing_Amount), 2) AS Total_Negative_Billing,
    ROUND(AVG(Billing_Amount), 2) AS Average_Negative_Billing
FROM healthcare_data_clean
WHERE Billing_Amount < 0
GROUP BY Medical_Condition
ORDER BY Negative_Billing_Records DESC;

# Finding: A total of 106 records contain negative billing amounts, with a combined value of -53,262.08 and an average of -502.47.
-- These negative entries were found across different hospitals, admission types, insurance providers, and medical conditions. 
-- The exact reason for these negative amounts cannot be confirmed from the available dataset.

# Business Insights: Negative billing records should be reviewed to identify possible refunds, billing adjustments, or data-entry errors. 
-- Further verification with the billing department is recommended before making any corrections.

-- ANALYSIS 5 – Admission & Discharge Date Validation

-- Objective: Validate the sequence of patient admission and discharge dates.

DESCRIBE healthcare_data_clean;

SELECT
    Hospital,
    COUNT(*) AS Patient_Count
FROM healthcare_data_clean
GROUP BY Hospital
ORDER BY Patient_Count DESC
LIMIT 10;

SELECT
    COUNT(*) AS Total_Records,

    SUM(
        Discharge_Date < Date_of_Admission
    ) AS Invalid_Date_Records,

    SUM(
        Discharge_Date = Date_of_Admission
    ) AS Same_Day_Discharge_Records,

    SUM(
        Discharge_Date > Date_of_Admission
    ) AS Valid_Date_Records

FROM healthcare_data_clean;

-- STEP2 : Investigate Invalid Date Records
-- Purpose: Examine records where discharge date is earlier than admission date.

SELECT
    Name,
    Hospital,
    Date_of_Admission,
    Discharge_Date,
    DATEDIFF(
        Date_of_Admission,
        Discharge_Date
    ) AS Date_Difference
FROM healthcare_data_clean
WHERE Discharge_Date < Date_of_Admission
LIMIT 20;

-- STEP3 : Verify Date Values
-- Purpose: Display dates in standard YYYY-MM-DD format and check the actual date difference.

SELECT
    Name,

    DATE_FORMAT(
        Date_of_Admission, '%Y-%m-%d'
    ) AS Admission_Date,

    DATE_FORMAT(
        Discharge_Date, '%Y-%m-%d'
    ) AS Discharge_Date,

    DATEDIFF(
        Discharge_Date,
        Date_of_Admission
    ) AS Date_Difference,

    (Discharge_Date < Date_of_Admission) AS Invalid_Flag

FROM healthcare_data_clean

WHERE Discharge_Date < Date_of_Admission

LIMIT 20;

-- STEP 4: Verify Actual Stored Date Values
-- Purpose: Check the exact dates stored in the table.

SELECT
    Name,
    Date_of_Admission,
    Discharge_Date,

    DATE_FORMAT(Date_of_Admission, '%d-%m-%Y')
        AS Admission_Formatted,

    DATE_FORMAT(Discharge_Date, '%d-%m-%Y')
        AS Discharge_Formatted,

    DATEDIFF(Discharge_Date, Date_of_Admission)
        AS Date_Difference

FROM healthcare_data_clean

WHERE Name = 'aAROn aguIRRe';

-- STEP 5: Check Date Column Data Types
-- Purpose: Confirm how MySQL stores both date columns.

DESCRIBE healthcare_data_clean;

-- STEP 6: Check Date Format
-- Purpose: Confirm the format of date values before converting TEXT into DATE.

SELECT
    Date_of_Admission,
    Discharge_Date,

    STR_TO_DATE(
        Date_of_Admission, '%d-%m-%Y'
    ) AS Converted_Admission_Date,

    STR_TO_DATE(
        Discharge_Date, '%d-%m-%Y'
    ) AS Converted_Discharge_Date

FROM healthcare_data_clean
LIMIT 10;

-- STEP 7: Correct Date Validation
-- Purpose: Validate admission and discharge dates after converting TEXT values into DATE format.

SELECT
    COUNT(*) AS Total_Records,

    SUM(
        STR_TO_DATE(Discharge_Date, '%d-%m-%Y')
        <
        STR_TO_DATE(Date_of_Admission, '%d-%m-%Y')
    ) AS Invalid_Date_Records,

    SUM(
        STR_TO_DATE(Discharge_Date, '%d-%m-%Y')
        =
        STR_TO_DATE(Date_of_Admission, '%d-%m-%Y')
    ) AS Same_Day_Discharge_Records,

    SUM(
        STR_TO_DATE(Discharge_Date, '%d-%m-%Y')
        >
        STR_TO_DATE(Date_of_Admission, '%d-%m-%Y')
    ) AS Valid_Date_Records

FROM healthcare_data_clean;

-- Finding: Initially, 26,835 records were incorrectly flagged as invalid because the date columns were stored as TEXT. 
-- After converting the date strings using STR_TO_DATE(), all 54,966 records passed date validation.

-- ANALYSIS 6 – Admission Type Analysis

-- STEP 1: Admission Type Distribution
-- Objective: Count patient records in each admission category.

SELECT
    Admission_Type,
    COUNT(*) AS Total_Patients
FROM healthcare_data_clean
GROUP BY Admission_Type
ORDER BY Total_Patients DESC;

-- STEP 2: Admission Type Percentage Distribution

SELECT
    Admission_Type,
    COUNT(*) AS Total_Patients,
    ROUND(
        COUNT(*) * 100.0 / (SELECT COUNT(*) FROM healthcare_data_clean),
        2
    ) AS Percentage
FROM healthcare_data_clean
GROUP BY Admission_Type
ORDER BY Percentage DESC;

-- STEP 3: Average Billing by Admission Type

SELECT
    Admission_Type,
    COUNT(*) AS Total_Patients,
    ROUND(AVG(Billing_Amount), 2) AS Average_Billing
FROM healthcare_data_clean
GROUP BY Admission_Type
ORDER BY Average_Billing DESC;

# Finding : The cleaned dataset contains 54,966 patient records across three admission types: Elective (18,473), Urgent (18,391), and Emergency (18,102). 
-- Elective admissions represent the highest share at 33.61%, followed by Urgent at 33.46% and Emergency at 32.93%. 

-- The average billing amount was:
--    - Elective: 25,612.14
--    - Urgent: 25,514.53
--    - Emergency: 25,505.33

-- Overall, patient admissions and average billing amounts are relatively balanced across all three categories.

# Business Insight: Healthcare management can use admission type distribution to support resource allocation and operational planning. 
-- Since patient volumes and average billing amounts are similar across all three categories, no single admission type dominates the dataset.

-- ANALYSIS 7 – Patient Age Group Analysis

-- Objective: Analyze patient distribution across age groups.

-- Step 1: Business Question: What percentage of total patients belongs to each age group?

SELECT
    CASE
        WHEN Age < 18 THEN 'Below 18'
        WHEN Age BETWEEN 18 AND 30 THEN '18-30'
        WHEN Age BETWEEN 31 AND 45 THEN '31-45'
        WHEN Age BETWEEN 46 AND 60 THEN '46-60'
        ELSE 'Above 60'
    END AS Age_Group,

    COUNT(*) AS Total_Patients,

    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM healthcare_data_clean),
        2
    ) AS Percentage

FROM healthcare_data_clean
GROUP BY Age_Group
ORDER BY Total_Patients DESC;

# Finding: The analysis of 54,966 patient records shows that patients above 60 years represent the largest age group, with 20,172 patients (36.70%). 
-- This is followed by the 46–60 age group with 22.33%, the 31–45 age group with 22.04%, and the 18–30 age group with 18.72%. 
-- Patients below 18 years account for the smallest share at 0.21%. Overall, the dataset indicates that older patients form the largest segment of the hospital population.

# Business Insight: Hospital management can use this age distribution to support healthcare resource planning. 
-- Since patients above 60 years form the largest age group, hospitals may need to consider appropriate staffing, facilities, and healthcare services for older patients. 
-- The very low proportion of patients below 18 years also indicates a comparatively small pediatric patient segment in this dataset.

-- ANALYSIS 8 – Medical Condition Analysis
-- Objective: Identify the most common medical conditions among patients.

-- Step 1 – Percentage Distribution
-- Business Question: What percentage of total patients belongs to each medical condition?

SELECT
    Medical_Condition,
    COUNT(*) AS Total_Patients,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM healthcare_data_clean),
        2
    ) AS Percentage
FROM healthcare_data_clean
GROUP BY Medical_Condition
ORDER BY Total_Patients DESC;

# Finding:  The analysis of 54,966 patient records identified six medical conditions: Arthritis, Diabetes, Hypertension, Obesity, Cancer, and Asthma. 
-- Arthritis recorded the highest number of patients at 9,218 (16.77%), closely followed by Diabetes with 9,216 (16.77%). Asthma had the lowest count at 9,095 (16.55%). 
-- Overall, the distribution of patients across all six medical conditions is relatively balanced, with no single condition dominating the dataset.

#  Busiess Insight: Hospital management can use this distribution to support balanced resource allocation across different medical departments. 
-- Since patient volumes are nearly equal across all six conditions, healthcare facilities may need to maintain adequate staffing, medical supplies, 
-- and treatment resources for each department rather than focusing heavily on one condition.

-- ANALYSIS 9 – Gender-wise Patient Analysis

-- Step 1 – Gender-wise Percentage Distribution
-- Business Question: What percentage of total patients belongs to each gender?

SELECT
    Gender,
    COUNT(*) AS Total_Patients,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM healthcare_data_clean),
        2
    ) AS Percentage
FROM healthcare_data_clean
GROUP BY Gender
ORDER BY Total_Patients DESC;

# Finding: The analysis of 54,966 patient records shows an almost equal distribution between male and female patients. 
-- Male patients account for 27,496 records (50.02%), while female patients account for 27,470 records (49.98%). 
-- The difference between the two groups is only 26 records, indicating a nearly balanced gender representation in the dataset.

# Business Insight: Hospital management can use gender distribution data to support inclusive healthcare planning and resource allocation. 
-- Since male and female patients are represented in nearly equal proportions, healthcare services should be planned to address the needs
--  of both groups without assuming a significant difference in patient volume.

-- ANALYSIS 10 – Blood Type Distribution

-- Step 1 – Blood Type Percentage Distribution
-- Business Question: What percentage of total patients belongs to each blood type?

SELECT
    Blood_Type,
    COUNT(*) AS Total_Patients,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM healthcare_data_clean),
        2
    ) AS Percentage
FROM healthcare_data_clean
GROUP BY Blood_Type
ORDER BY Total_Patients DESC;

# Finding : The analysis of 54,966 patient records shows that A- is the most common blood type, accounting for 6,898 patients (12.55%), while O- is the least common, with 6,804 patients (12.38%). 
-- The remaining blood types also have similar proportions, ranging from 12.47% to 12.55%. 
-- Overall, the dataset indicates a nearly uniform distribution across all eight blood types.

# Business Insight : Hospital management can use blood type distribution data to support blood inventory planning and transfusion preparedness. 
-- Since all eight blood types have similar representation in this dataset, maintaining appropriate availability across blood groups may help support patient care. 
-- However, actual blood inventory decisions should also consider transfusion demand and local supply patterns.

-- ANALYSIS 11 – Hospital Performance Analysis
-- Step 1: Compare patient volume across hospitals.

SELECT
    Hospital,
    COUNT(*) AS Total_Patients
FROM healthcare_data_clean
GROUP BY Hospital
ORDER BY Total_Patients DESC
LIMIT 10;

-- Compare average billing for hospitals with at least 20 patients.

SELECT
    Hospital,
    COUNT(*) AS Total_Patients,
    ROUND(AVG(Billing_Amount), 2) AS Average_Billing
FROM healthcare_data_clean
GROUP BY Hospital
HAVING COUNT(*) >= 20
ORDER BY Average_Billing DESC
LIMIT 10;

-- Finding: The hospital performance analysis identified LLC Smith as the hospital with the highest patient volume among the top 10 hospitals, with 44 patients. 
-- In the average billing comparison, considering hospitals with at least 20 patient records, Johnson Ltd recorded the highest average billing of 34,735.49 across 21 patients. 
-- Among the hospitals included in the filtered average billing comparison, Johnson PLC recorded the highest patient volume, with 37 patients.
-- The results indicate that hospitals with higher patient volumes do not necessarily have higher average billing amounts.

-- Business Insight: Hospital management can evaluate operational performance using both patient volume and average billing rather than relying on a single metric.
-- Hospitals with high patient volumes may require greater operational capacity, while differences in average billing can help identify variations in patient billing patterns. 
-- Further investigation into treatment types, patient conditions, and service costs may help explain these differences.

-- ANALYSIS 12 – Doctor-wise Performance Analysis

-- Step 1 – Patient volume and Average Billing by Doctor
SELECT
    Doctor,
    COUNT(*) AS Total_Patients,
    ROUND(AVG(Billing_Amount), 2) AS Average_Billing
FROM healthcare_data_clean
GROUP BY Doctor
ORDER BY Total_Patients DESC
LIMIT 10;

-- Finding: Michael Smith recorded the highest patient volume among the top 10 doctors, handling 27 patients with an average billing of 29,055.62.
-- Michael Williams recorded the lowest average billing of 17,171.73 among the listed doctors. 
-- The results show variations in average billing across doctors.

-- ANALYSIS 13 – Insurance Provider Analysis

-- Step 1 – Total Patients and Total Billing by Insurance Provider
SELECT
    Insurance_Provider,
    COUNT(*) AS Total_Patients,
    ROUND(SUM(Billing_Amount), 2) AS Total_Billing
FROM healthcare_data_clean
GROUP BY Insurance_Provider
ORDER BY Total_Billing DESC;

-- Step 2: Identify the medical condition with the highest total billing for each insurance provider.
WITH Condition_Billing AS (
    SELECT
        Insurance_Provider,
        Medical_Condition,
        COUNT(*) AS Total_Patients,
        ROUND(SUM(Billing_Amount), 2) AS Total_Billing,
        ROW_NUMBER() OVER (
            PARTITION BY Insurance_Provider
            ORDER BY SUM(Billing_Amount) DESC
        ) AS rn
    FROM healthcare_data_clean
    GROUP BY Insurance_Provider, Medical_Condition
)
SELECT
    Insurance_Provider,
    Medical_Condition,
    Total_Patients,
    Total_Billing
FROM Condition_Billing
WHERE rn = 1;

-- Important Findings
-- 1. Cigna recorded the highest total billing among all insurance providers.
-- 2. Blue Cross had the highest billing for Obesity.
-- 3. Asthma was the highest-billing condition for both Cigna and UnitedHealthcare.
-- 4. Hypertension was the highest-billing condition for Aetna.
-- 5. Diabetes was the highest-billing condition for Medicare.

-- Business Insight:
-- Insurance-wise billing patterns can help hospital management
-- monitor billing trends and understand differences across providers.
-- The highest billing amount does not necessarily indicate
-- better service quality or higher claim approval.

-- ANALYSIS 14 – Medication Usage Pattern Analysis
-- Objective: To identify medication usage patterns across different medical conditions.

WITH Medication_Ranking AS (
    SELECT
        Medical_Condition,
        Medication,
        COUNT(*) AS Medication_Records,
        DENSE_RANK() OVER (
            PARTITION BY Medical_Condition
            ORDER BY COUNT(*) DESC
        ) AS Ranking
    FROM healthcare_data_clean
    GROUP BY Medical_Condition, Medication
)
SELECT
    Medical_Condition,
    Medication,
    Medication_Records
FROM Medication_Ranking
WHERE Ranking = 1
ORDER BY Medical_Condition;

-- Step 2 – Compare Medication Records Across Medical Conditions
-- Business Question: Are medication records evenly distributed across medical conditions, or is any medication more frequently recorded for a particular condition?
SELECT
    Medication,
    Medical_Condition,
    COUNT(*) AS Medication_Records
FROM healthcare_data_clean
GROUP BY Medication, Medical_Condition
ORDER BY Medication, Medication_Records DESC;

-- Important Insight
-- All five medications appear across all six medical conditions.
-- Their medication record counts are also relatively close.
-- This means the dataset does not show a strong concentration of any medication in just one medical condition.

-- Business Insight:
-- Hospitals can use medication record patterns to support medication inventory monitoring and planning.
-- However, the frequency of a medication in the dataset does not establish its clinical suitability or effectiveness.

-- ANALYSIS 15 – Test Results Analysis
-- Objective: Understand the pattern of test results and identify which medical conditions have a higher number of abnormal test records.

-- Step 1 – Overall Test Results Distribution
SELECT
    Test_Results,
    COUNT(*) AS Total_Records
FROM healthcare_data_clean
GROUP BY Test_Results
ORDER BY Total_Records DESC;

-- Step 2 – Which Medical Conditions Have the Most Abnormal Results?
SELECT
    Medical_Condition,
    COUNT(*) AS Abnormal_Records
FROM healthcare_data_clean
WHERE Test_Results = 'Abnormal'
GROUP BY Medical_Condition
ORDER BY Abnormal_Records DESC;

-- Step 3 – Abnormal Test Result Percentage by Medical Condition
SELECT
    Medical_Condition,
    COUNT(*) AS Total_Records,
    SUM(CASE
        WHEN Test_Results = 'Abnormal' THEN 1
        ELSE 0
    END) AS Abnormal_Records,
    ROUND(
        SUM(CASE
            WHEN Test_Results = 'Abnormal' THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*), 2
    ) AS Abnormal_Percentage
FROM healthcare_data_clean
GROUP BY Medical_Condition
ORDER BY Abnormal_Percentage DESC;

-- Important Findings:
-- 1. Abnormal test results were the highest category, with 18,437 records.
-- 2. Normal results accounted for 18,331 records, while Inconclusive results accounted for 18,198 records.
-- 3. Arthritis had the highest abnormal result percentage at 34.24%.
-- 4. Hypertension had the lowest abnormal result percentage at 32.53%.
-- 5. The difference between the highest and lowest percentages was only 1.71 percentage points.
-- 6. Overall, abnormal result percentages were relatively similar across all six medical conditions.

-- Business Insight:
-- Hospital management can monitor abnormal test result patterns
-- across different medical conditions to identify areas that may
-- require further clinical review. However, abnormal results alone
-- do not establish disease severity or treatment effectiveness.

-- ANALYSIS 16 – Hospital Stay Duration Analysis
-- Objective: Analyze how long patients stay in the hospital and identify unusually long hospital stays.

-- Step 1 – Calculate Patient Stay Duration
SELECT
    Name,
    Hospital,
    STR_TO_DATE(Date_of_Admission, '%d-%m-%Y') AS Admission_Date,
    STR_TO_DATE(Discharge_Date, '%d-%m-%Y') AS Discharge_Date,
    DATEDIFF(
        STR_TO_DATE(Discharge_Date, '%d-%m-%Y'),
        STR_TO_DATE(Date_of_Admission, '%d-%m-%Y')
    ) AS Stay_Days
FROM healthcare_data_clean
LIMIT 10;

-- Step 2 – Overall Hospital Stay Statistics
SELECT
    COUNT(*) AS Total_Records,
    ROUND(AVG(
        DATEDIFF(
            STR_TO_DATE(Discharge_Date, '%d-%m-%Y'),
            STR_TO_DATE(Date_of_Admission, '%d-%m-%Y')
        )
    ), 2) AS Average_Stay_Days,
    MIN(
        DATEDIFF(
            STR_TO_DATE(Discharge_Date, '%d-%m-%Y'),
            STR_TO_DATE(Date_of_Admission, '%d-%m-%Y')
        )
    ) AS Minimum_Stay_Days,
    MAX(
        DATEDIFF(
            STR_TO_DATE(Discharge_Date, '%d-%m-%Y'),
            STR_TO_DATE(Date_of_Admission, '%d-%m-%Y')
        )
    ) AS Maximum_Stay_Days
FROM healthcare_data_clean;

-- Step 3 – Hospital Stay Duration Categories
SELECT
    CASE
        WHEN Stay_Days BETWEEN 1 AND 7 THEN 'Short Stay (1-7 Days)'
        WHEN Stay_Days BETWEEN 8 AND 15 THEN 'Medium Stay (8-15 Days)'
        WHEN Stay_Days BETWEEN 16 AND 22 THEN 'Long Stay (16-22 Days)'
        WHEN Stay_Days BETWEEN 23 AND 30 THEN 'Very Long Stay (23-30 Days)'
    END AS Stay_Category,
    COUNT(*) AS Patient_Records,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM healthcare_data_clean), 2) AS Percentage
FROM (
    SELECT
        DATEDIFF(
            STR_TO_DATE(Discharge_Date, '%d-%m-%Y'),
            STR_TO_DATE(Date_of_Admission, '%d-%m-%Y')
        ) AS Stay_Days
    FROM healthcare_data_clean
) AS stay_data
GROUP BY Stay_Category
ORDER BY MIN(Stay_Days);

-- Finding: The average hospital stay across 54,966 patient records was 15.50 days, with durations ranging from 1 to 30 days. 
-- Medium Stay (26.65%) and Very Long Stay (26.61%) accounted for the largest shares, while Long Stay had the smallest share (23.30%).

-- Business Insight: Hospital management can use stay-duration patterns to plan bed availability, staffing and other resources. 
-- Further investigation of longer stays may help identify opportunities to improve patient-flow management.

-- ANALYSIS 17 – Hospital Billing Analysis
-- Objective: Identify which hospitals have the highest total billing and understand how billing is distributed across hospitals.

-- Step 1 – Top 10 Billing_Contributing Hospitals
SELECT
    Hospital,
    ROUND(SUM(Billing_Amount), 2) AS Total_Billing
FROM healthcare_data_clean
GROUP BY Hospital
ORDER BY Total_Billing DESC
LIMIT 10;

-- Step 2 – Top 10 Hospitals' Contribution to Overall Billing
WITH HospitalBilling AS (
    SELECT
        Hospital,
        SUM(Billing_Amount) AS Total_Billing
    FROM healthcare_data_clean
    GROUP BY Hospital
),
RankedHospitals AS (
    SELECT
        Hospital,
        Total_Billing
    FROM HospitalBilling
    ORDER BY Total_Billing DESC
    LIMIT 10
),
Top10Summary AS (
    SELECT
        SUM(Total_Billing) AS Top_10_Billing
    FROM RankedHospitals
),
OverallSummary AS (
    SELECT
        SUM(Billing_Amount) AS Overall_Billing
    FROM healthcare_data_clean
)
SELECT
    ROUND(t.Top_10_Billing, 2) AS Top_10_Billing,
    ROUND(o.Overall_Billing, 2) AS Overall_Billing,
    ROUND(
        t.Top_10_Billing * 100.0 / o.Overall_Billing,
        2
    ) AS Billing_Contribution_Percentage
FROM Top10Summary t
CROSS JOIN OverallSummary o;

-- Important Findings:
-- 1. Johnson PLC recorded the highest total billing among the hospitals, with 1,081,477.31.
-- 2. The top 10 hospitals collectively accounted for 9,452,810.50 in billing.
-- 3. This represented only 0.67% of the overall billing amount of 1,404,068,339.23.
-- 4. Billing is distributed across a large number of hospitals rather than being concentrated among the top 10.

-- Business Insight:
-- Hospital management can use hospital-wise billing comparisons to monitor billing distribution and identify financial patterns.
-- Since the top 10 hospitals account for only a small share of total billing, financial monitoring should cover all hospitals rather than focusing only on the highest-billing hospitals.

-- ANALYSIS 18 – Monthly Admission Trend Analysis
-- Objective: Identify monthly patient admission patterns and determine which months have the highest and lowest patient admissions.

-- Step 1 – Monthly Patient Admissions
SELECT
    MONTH(STR_TO_DATE(Date_of_Admission, '%d-%m-%Y')) AS Month_Number,
    MONTHNAME(STR_TO_DATE(Date_of_Admission, '%d-%m-%Y')) AS Month_Name,
    COUNT(*) AS Total_Admissions
FROM healthcare_data_clean
GROUP BY
    MONTH(STR_TO_DATE(Date_of_Admission, '%d-%m-%Y')),
    MONTHNAME(STR_TO_DATE(Date_of_Admission, '%d-%m-%Y'))
ORDER BY Month_Number;

-- Step 2 – Compare Monthly Admissions Across Different Years
WITH MonthlyAdmissions AS (
    SELECT
        YEAR(STR_TO_DATE(Date_of_Admission, '%d-%m-%Y')) AS Admission_Year,
        MONTH(STR_TO_DATE(Date_of_Admission, '%d-%m-%Y')) AS Month_Number,
        MONTHNAME(STR_TO_DATE(Date_of_Admission, '%d-%m-%Y')) AS Month_Name,
        COUNT(*) AS Total_Admissions
    FROM healthcare_data_clean
    GROUP BY
        YEAR(STR_TO_DATE(Date_of_Admission, '%d-%m-%Y')),
        MONTH(STR_TO_DATE(Date_of_Admission, '%d-%m-%Y')),
        MONTHNAME(STR_TO_DATE(Date_of_Admission, '%d-%m-%Y'))
),
YearlyComparison AS (
    SELECT
        Admission_Year,
        Month_Number,
        Month_Name,
        Total_Admissions,
        LAG(Total_Admissions) OVER (
            PARTITION BY Month_Number
            ORDER BY Admission_Year
        ) AS Previous_Year_Admissions
    FROM MonthlyAdmissions
)
SELECT
    Admission_Year,
    Month_Name,
    Total_Admissions,
    Previous_Year_Admissions,
    Total_Admissions - Previous_Year_Admissions AS Admission_Difference
FROM YearlyComparison
ORDER BY Month_Number, Admission_Year;

-- Step 3 – Year-wise Admission Validation
SELECT
    YEAR(STR_TO_DATE(Date_of_Admission, '%d-%m-%Y')) AS Admission_Year,
    COUNT(*) AS Total_Admissions,
    MIN(STR_TO_DATE(Date_of_Admission, '%d-%m-%Y')) AS First_Admission_Date,
    MAX(STR_TO_DATE(Date_of_Admission, '%d-%m-%Y')) AS Last_Admission_Date
FROM healthcare_data_clean
GROUP BY YEAR(STR_TO_DATE(Date_of_Admission, '%d-%m-%Y'))
ORDER BY Admission_Year;

-- Important Findings:
-- 1. August recorded the highest monthly admissions (4,785), while February recorded the lowest (4,210).
-- 2. The dataset contains admission records from 2019 to 2024.
-- 3. The years 2020–2023 contain complete annual records, while 2019 and 2024 contain partial-year records.
-- 4. Therefore, yearly admission comparisons should focus on complete years to avoid misleading conclusions.

-- Business Insight:
-- Hospitals can use monthly admission trends to plan staffing, bed availability and medical resources.
-- Comparing complete years helps management identify more reliable changes in patient admission patterns and plan future capacity.

-- ANALYSIS 19 – Billing vs Hospital Stay Analysis	
-- Objective: Investigate whether patients with longer hospital stays tend to have higher billing amounts.

-- Step 1 – Compare Average Billing by Hospital Stay Duration
WITH PatientStay AS (
    SELECT
        Billing_Amount,
        DATEDIFF(
            STR_TO_DATE(Discharge_Date, '%d-%m-%Y'),
            STR_TO_DATE(Date_of_Admission, '%d-%m-%Y')
        ) AS Stay_Days
    FROM healthcare_data_clean
),
StayCategories AS (
    SELECT
        Billing_Amount,
        Stay_Days,
        CASE
            WHEN Stay_Days BETWEEN 1 AND 7
                THEN 'Short Stay'
            WHEN Stay_Days BETWEEN 8 AND 15
                THEN 'Medium Stay'
            WHEN Stay_Days BETWEEN 16 AND 22
                THEN 'Long Stay'
            WHEN Stay_Days BETWEEN 23 AND 30
                THEN 'Very Long Stay'
        END AS Stay_Category
    FROM PatientStay
)
SELECT
    Stay_Category,
    COUNT(*) AS Total_Patients,
    ROUND(AVG(Billing_Amount), 2) AS Average_Billing,
    ROUND(MIN(Billing_Amount), 2) AS Minimum_Billing,
    ROUND(MAX(Billing_Amount), 2) AS Maximum_Billing
FROM StayCategories
GROUP BY Stay_Category
ORDER BY
    CASE Stay_Category
        WHEN 'Short Stay' THEN 1
        WHEN 'Medium Stay' THEN 2
        WHEN 'Long Stay' THEN 3
        WHEN 'Very Long Stay' THEN 4
    END;

-- Important Findings:
-- 1. Patients with Short Stays recorded the highest average billing (25,673.07).
-- 2. Patients with Long Stays recorded the lowest average billing (25,401.52).
-- 3. Average billing remained relatively consistent across all four hospital stay categories.
-- 4. The results indicate no clear increasing relationship between hospital stay duration and billing amount.

-- Business Insight:
-- Hospital management should not assume that longer hospital stays automatically result in higher billing amounts.
-- Other factors, such as medical conditions, treatment requirements and admission types, may also influence billing patterns.
-- These factors can be examined further to understand differences in patient billing.

-- ANALYSIS 20 – Patient Age Group vs Billing Analysis
-- Objective: Compare billing amounts across different patient age groups.

-- Step 1 – Compare Average Billing Across Age Groups

SELECT
    CASE
        WHEN Age < 18 THEN 'Below 18'
        WHEN Age BETWEEN 18 AND 30 THEN '18-30'
        WHEN Age BETWEEN 31 AND 45 THEN '31-45'
        WHEN Age BETWEEN 46 AND 60 THEN '46-60'
        ELSE 'Above 60'
    END AS Age_Group,
    COUNT(*) AS Total_Patients,
    ROUND(AVG(Billing_Amount), 2) AS Average_Billing
FROM healthcare_data_clean
GROUP BY Age_Group
ORDER BY
    CASE Age_Group
        WHEN 'Below 18' THEN 1
        WHEN '18-30' THEN 2
        WHEN '31-45' THEN 3
        WHEN '46-60' THEN 4
        WHEN 'Above 60' THEN 5
    END;

-- Important Findings:

-- 1. Below 18 age group recorded the highest average billing (28,512.86),
--    with only 116 patients.

-- 2. Above 60 age group had the highest patient count (20,172)
--    and the lowest average billing (25,481.95).

-- 3. Average billing across the four adult age groups remained relatively similar.

-- 4. The higher average billing in the Below 18 group should be interpreted
--    carefully due to its small patient count.


-- Business Insight:

-- Hospital management can use age-wise billing patterns to understand
-- differences in billing across patient age groups.

-- The higher average billing in the Below 18 group may require further
-- investigation because this group has a relatively small number of patients.

-- Other factors, such as medical conditions, admission types and treatment
-- requirements, should also be considered when evaluating billing differences.