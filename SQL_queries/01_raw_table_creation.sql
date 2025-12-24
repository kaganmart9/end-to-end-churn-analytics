USE TelcoChurn;

-- Create the raw data table to hold initial CSV import
CREATE TABLE raw_telco_churn (
    customerID NVARCHAR(50),
    gender NVARCHAR(20),
    SeniorCitizen NVARCHAR(5),
    Partner NVARCHAR(5),
    Dependents NVARCHAR(5),
    tenure NVARCHAR(10),
    PhoneService NVARCHAR(5),
    MultipleLines NVARCHAR(30),
    InternetService NVARCHAR(30),
    OnlineSecurity NVARCHAR(30),
    OnlineBackup NVARCHAR(30),
    DeviceProtection NVARCHAR(30),
    TechSupport NVARCHAR(30),
    StreamingTV NVARCHAR(30),
    StreamingMovies NVARCHAR(30),
    Contract NVARCHAR(30),
    PaperlessBilling NVARCHAR(5),
    PaymentMethod NVARCHAR(50),
    MonthlyCharges NVARCHAR(20),
    TotalCharges NVARCHAR(20),
    Churn NVARCHAR(5)
);

-- Preliminary data check
SELECT TOP 10 * FROM raw_telco_churn;