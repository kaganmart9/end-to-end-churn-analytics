USE TelcoChurn;

-- Dimension table for customer demographic details
CREATE TABLE dim_customer (
    customer_key INT IDENTITY(1,1) PRIMARY KEY, -- Surrogate Key
    customerID NVARCHAR(50),
    gender NVARCHAR(20),
    SeniorCitizen NVARCHAR(5),
    Partner NVARCHAR(5),
    Dependents NVARCHAR(5)
);

-- Dimension table for subscription plan details
CREATE TABLE dim_plan (
    plan_key INT IDENTITY(1,1) PRIMARY KEY,
    Contract NVARCHAR(30),
    InternetService NVARCHAR(30),
    OnlineSecurity NVARCHAR(30),
    OnlineBackup NVARCHAR(30),
    DeviceProtection NVARCHAR(30),
    TechSupport NVARCHAR(30),
    StreamingTV NVARCHAR(30),
    StreamingMovies NVARCHAR(30)
);

-- Dimension table for payment and billing methods
CREATE TABLE dim_payment (
    payment_key INT IDENTITY(1,1) PRIMARY KEY,
    PaymentMethod NVARCHAR(50),
    PaperlessBilling NVARCHAR(5)
);

-- Central Fact table containing metrics and keys to dimensions
CREATE TABLE fact_customer_churn (
    customer_key INT,
    plan_key INT,
    payment_key INT,
    tenure INT,
    tenure_segment NVARCHAR(30),
    MonthlyCharges DECIMAL(10,2),
    TotalCharges DECIMAL(10,2),
    is_churned INT
);