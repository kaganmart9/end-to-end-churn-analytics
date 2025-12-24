USE TelcoChurn;

-- 1. Truncate/Delete existing data for idempotency
TRUNCATE TABLE fact_customer_churn;
DELETE FROM dim_customer;
DELETE FROM dim_plan;
DELETE FROM dim_payment;

-- 2. Populate Dimension tables with unique records
INSERT INTO dim_customer (customerID, gender, SeniorCitizen, Partner, Dependents)
SELECT DISTINCT customerID, gender, SeniorCitizen, Partner, Dependents FROM stg_telco_churn;

INSERT INTO dim_plan (Contract, InternetService, OnlineSecurity, OnlineBackup, DeviceProtection, TechSupport, StreamingTV, StreamingMovies)
SELECT DISTINCT Contract, InternetService, OnlineSecurity, OnlineBackup, DeviceProtection, TechSupport, StreamingTV, StreamingMovies FROM stg_telco_churn;

INSERT INTO dim_payment (PaymentMethod, PaperlessBilling)
SELECT DISTINCT PaymentMethod, PaperlessBilling FROM stg_telco_churn;

-- 3. Populate Fact table by joining staging with dimension keys
INSERT INTO fact_customer_churn
SELECT 
    c.customer_key, p.plan_key, pay.payment_key, s.tenure, s.tenure_segment,
    s.MonthlyCharges, s.TotalCharges, s.is_churned
FROM stg_telco_churn s
JOIN dim_customer c ON s.customerID = c.customerID
JOIN dim_plan p ON 
    s.Contract = p.Contract AND s.InternetService = p.InternetService AND 
    s.OnlineSecurity = p.OnlineSecurity AND s.OnlineBackup = p.OnlineBackup AND 
    s.DeviceProtection = p.DeviceProtection AND s.TechSupport = p.TechSupport AND 
    s.StreamingTV = p.StreamingTV AND s.StreamingMovies = p.StreamingMovies
JOIN dim_payment pay ON 
    s.PaymentMethod = pay.PaymentMethod AND s.PaperlessBilling = pay.PaperlessBilling;