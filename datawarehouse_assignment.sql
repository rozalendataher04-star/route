/* Data Warehouse Assignment - SQL Server (T-SQL) */

/* ========== Case Study 1: Restaurant ========== */
CREATE DATABASE Restaurant_DW;
GO
USE Restaurant_DW;
GO

CREATE TABLE Dim_Date (
    Date_Key INT PRIMARY KEY,          -- YYYYMMDD
    Full_Date DATE NOT NULL,
    [Day] TINYINT, [Month] TINYINT, [Quarter] TINYINT, [Year] SMALLINT
);
CREATE TABLE Dim_Branch (
    Branch_Key INT IDENTITY PRIMARY KEY,
    Branch_ID INT, Branch_Name NVARCHAR(100),
    Governorate NVARCHAR(50), Region NVARCHAR(50)
);
CREATE TABLE Dim_Product (
    Product_Key INT IDENTITY PRIMARY KEY,
    Product_ID INT, Product_Name NVARCHAR(100), Category NVARCHAR(50)
);
CREATE TABLE Dim_Waiter (
    Waiter_Key INT IDENTITY PRIMARY KEY,
    Employee_ID INT, Waiter_Name NVARCHAR(100)
);
CREATE TABLE Dim_Sales_Type (
    Sales_Type_Key INT IDENTITY PRIMARY KEY,
    Sales_Type VARCHAR(20)             -- Delivery, Dine-in, Take-away
);
CREATE TABLE Dim_Expense_Type (
    Expense_Type_Key INT IDENTITY PRIMARY KEY,
    Expense_Name NVARCHAR(100), Expense_Group NVARCHAR(50)
);
CREATE TABLE Dim_Job (
    Job_Key INT IDENTITY PRIMARY KEY,
    Job_Title NVARCHAR(50), Department NVARCHAR(50)
);

CREATE TABLE Fact_Sales (
    Sales_Key BIGINT IDENTITY PRIMARY KEY,
    Date_Key INT NOT NULL REFERENCES Dim_Date,
    Branch_Key INT NOT NULL REFERENCES Dim_Branch,
    Product_Key INT NOT NULL REFERENCES Dim_Product,
    Waiter_Key INT NOT NULL REFERENCES Dim_Waiter,
    Sales_Type_Key INT NOT NULL REFERENCES Dim_Sales_Type,
    Order_No INT NOT NULL,             -- degenerate dimension
    Quantity INT,
    Sales_Amount DECIMAL(12,2),
    Discount_Amount DECIMAL(12,2),
    Revenue_Amount DECIMAL(12,2),
    Cost_Amount DECIMAL(12,2)
);
CREATE TABLE Fact_Expense (
    Date_Key INT NOT NULL REFERENCES Dim_Date,
    Branch_Key INT NOT NULL REFERENCES Dim_Branch,
    Expense_Type_Key INT NOT NULL REFERENCES Dim_Expense_Type,
    Expense_Amount DECIMAL(12,2),
    PRIMARY KEY (Date_Key, Branch_Key, Expense_Type_Key)
);
CREATE TABLE Fact_HeadCount (
    Date_Key INT NOT NULL REFERENCES Dim_Date,
    Branch_Key INT NOT NULL REFERENCES Dim_Branch,
    Job_Key INT NOT NULL REFERENCES Dim_Job,
    Head_Count INT,                    -- semi-additive
    PRIMARY KEY (Date_Key, Branch_Key, Job_Key)
);
CREATE TABLE Fact_Menu (               -- factless
    Date_Key INT NOT NULL REFERENCES Dim_Date,
    Branch_Key INT NOT NULL REFERENCES Dim_Branch,
    Product_Key INT NOT NULL REFERENCES Dim_Product,
    PRIMARY KEY (Date_Key, Branch_Key, Product_Key)
);
GO

/* ========== Case Study 2: Real Estate ========== */
CREATE DATABASE RealEstate_DW;
GO
USE RealEstate_DW;
GO

CREATE TABLE Dim_Date (
    Date_Key INT PRIMARY KEY,
    Full_Date DATE NOT NULL,
    [Day] TINYINT, [Month] TINYINT, [Quarter] TINYINT, [Year] SMALLINT
);
CREATE TABLE Dim_Time (
    Time_Key INT PRIMARY KEY,          -- HHMM
    [Hour] TINYINT, [Minute] TINYINT, Day_Period VARCHAR(20)
);
CREATE TABLE Dim_Estate (
    Estate_Key INT IDENTITY PRIMARY KEY,
    IDEstate INT, Category NVARCHAR(50), Area NVARCHAR(50),
    City NVARCHAR(50), Province NVARCHAR(50),
    Rooms INT, Bedrooms INT, Garage BIT, Meters DECIMAL(10,2)
);
CREATE TABLE Dim_Owner (
    Owner_Key INT IDENTITY PRIMARY KEY,
    IDOwner INT, [Name] NVARCHAR(50), Surname NVARCHAR(50),
    [Address] NVARCHAR(200), City NVARCHAR(50), Phone VARCHAR(20)
);
CREATE TABLE Dim_Customer (            -- SCD Type 2
    Customer_Key INT IDENTITY PRIMARY KEY,
    IDCust INT, [Name] NVARCHAR(50), Surname NVARCHAR(50),
    Budget DECIMAL(14,2), [Address] NVARCHAR(200),
    City NVARCHAR(50), Phone VARCHAR(20),
    Start_Date DATE, End_Date DATE, Is_Current BIT
);
CREATE TABLE Dim_Agent (               -- SCD Type 2
    Agent_Key INT IDENTITY PRIMARY KEY,
    IDAgent INT, [Name] NVARCHAR(50), Surname NVARCHAR(50),
    Office NVARCHAR(100), [Address] NVARCHAR(200),
    City NVARCHAR(50), Phone VARCHAR(20),
    Start_Date DATE, End_Date DATE, Is_Current BIT
);
CREATE TABLE Dim_Status (
    Status_Key INT IDENTITY PRIMARY KEY,
    [Status] NVARCHAR(30)
);

CREATE TABLE Fact_Sale (
    Sale_Key BIGINT IDENTITY PRIMARY KEY,
    Date_Key INT NOT NULL REFERENCES Dim_Date,
    Time_Key INT NOT NULL REFERENCES Dim_Time,
    Estate_Key INT NOT NULL REFERENCES Dim_Estate,
    Owner_Key INT NOT NULL REFERENCES Dim_Owner,
    Customer_Key INT NOT NULL REFERENCES Dim_Customer,
    Agent_Key INT NOT NULL REFERENCES Dim_Agent,
    Status_Key INT NOT NULL REFERENCES Dim_Status,
    Agreed_Price DECIMAL(14,2),
    Sale_Count INT NOT NULL DEFAULT 1
);
CREATE TABLE Fact_Rent (
    Rent_Key BIGINT IDENTITY PRIMARY KEY,
    Date_Key INT NOT NULL REFERENCES Dim_Date,
    Time_Key INT NOT NULL REFERENCES Dim_Time,
    Estate_Key INT NOT NULL REFERENCES Dim_Estate,
    Owner_Key INT NOT NULL REFERENCES Dim_Owner,
    Customer_Key INT NOT NULL REFERENCES Dim_Customer,
    Agent_Key INT NOT NULL REFERENCES Dim_Agent,
    Status_Key INT NOT NULL REFERENCES Dim_Status,
    Rent_Price DECIMAL(14,2),
    Rent_Count INT NOT NULL DEFAULT 1
);
CREATE TABLE Fact_Visit (
    Visit_Key BIGINT IDENTITY PRIMARY KEY,
    Date_Key INT NOT NULL REFERENCES Dim_Date,
    Estate_Key INT NOT NULL REFERENCES Dim_Estate,
    Owner_Key INT NOT NULL REFERENCES Dim_Owner,
    Customer_Key INT NOT NULL REFERENCES Dim_Customer,
    Agent_Key INT NOT NULL REFERENCES Dim_Agent,
    Duration INT,                      -- minutes
    Visit_Count INT NOT NULL DEFAULT 1
);
CREATE TABLE Fact_Appointment (        -- factless
    Appointment_Key BIGINT IDENTITY PRIMARY KEY,
    Date_Key INT NOT NULL REFERENCES Dim_Date,
    Time_Key INT NOT NULL REFERENCES Dim_Time,
    Estate_Key INT NOT NULL REFERENCES Dim_Estate,
    Owner_Key INT NOT NULL REFERENCES Dim_Owner,
    Agent_Key INT NOT NULL REFERENCES Dim_Agent,
    Client_Name NVARCHAR(100)          -- degenerate dimension
);
GO
