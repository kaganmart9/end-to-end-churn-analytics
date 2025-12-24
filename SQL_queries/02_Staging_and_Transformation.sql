USE TelcoChurn;

-- Drop staging table if it already exists for a clean run
IF OBJECT_ID('stg_telco_churn', 'U') IS NOT NULL 
    DROP TABLE stg_telco_churn;

-- Create staging table with data cleansing and feature engineering
SELECT 
    *,
    -- Segmenting tenure into meaningful groups for trend analysis
    CASE 
        WHEN tenure <= 6 THEN '0-6 Months'
        WHEN tenure <= 12 THEN '6-12 Months'
        WHEN tenure <= 24 THEN '1-2 Years'
        WHEN tenure <= 48 THEN '2-4 Years'
        ELSE 'Over 4 Years'
    END AS tenure_segment
INTO stg_telco_churn
FROM (
    SELECT 
        customerID, gender, SeniorCitizen, Partner, Dependents,
        CAST(tenure AS INT) AS tenure, -- Convert text to integer
        PhoneService, MultipleLines, InternetService, OnlineSecurity,
        OnlineBackup, DeviceProtection, TechSupport, StreamingTV,
        StreamingMovies, Contract, PaperlessBilling, PaymentMethod,
        CAST(MonthlyCharges AS DECIMAL(10,2)) AS MonthlyCharges, -- Format as decimal
        -- Clean whitespace and convert TotalCharges to decimal
        CAST(NULLIF(LTRIM(RTRIM(TotalCharges)), '') AS DECIMAL(10,2)) AS TotalCharges,
        -- Binary flag for Churn status (Golden rule for analysis)
        CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END AS is_churned
    FROM raw_telco_churn
) AS clean_data;

-- Verify transformation results
SELECT TOP 10 customerID, tenure, tenure_segment, TotalCharges, is_churned 
FROM stg_telco_churn;