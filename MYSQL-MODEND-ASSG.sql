-- =====================================================
-- E-COMMERCE CUSTOMER CHURN ANALYSIS
-- MYSQL MODULE END ASSIGNMENT 2
-- =====================================================

-- DATABASE SELECTION

USE ecomm;


-- =====================================================
-- PART 1: DATA CLEANING
-- =====================================================


-- QUESTION 1: HANDLING MISSING VALUES

-- A. Impute MEAN for WarehouseToHome

UPDATE customer_churn
SET WarehouseToHome = (
    SELECT ROUND(AVG(WarehouseToHome))
    FROM (SELECT WarehouseToHome FROM customer_churn) AS t
)
WHERE WarehouseToHome IS NULL;


-- B. Impute MEAN for HourSpendOnApp

UPDATE customer_churn
SET HourSpendOnApp = (
    SELECT ROUND(AVG(HourSpendOnApp))
    FROM (SELECT HourSpendOnApp FROM customer_churn) AS t
)
WHERE HourSpendOnApp IS NULL;


-- C. Impute MEAN for OrderAmountHikeFromlastYear

UPDATE customer_churn
SET OrderAmountHikeFromlastYear = (
    SELECT ROUND(AVG(OrderAmountHikeFromlastYear))
    FROM (SELECT OrderAmountHikeFromlastYear FROM customer_churn) AS t
)
WHERE OrderAmountHikeFromlastYear IS NULL;


-- D. Impute MEAN for DaySinceLastOrder

UPDATE customer_churn
SET DaySinceLastOrder = (
    SELECT ROUND(AVG(DaySinceLastOrder))
    FROM (SELECT DaySinceLastOrder FROM customer_churn) AS t
)
WHERE DaySinceLastOrder IS NULL;


-- E. Impute MODE for Tenure

UPDATE customer_churn
SET Tenure = (
    SELECT mode_value
    FROM (
        SELECT Tenure AS mode_value
        FROM customer_churn
        WHERE Tenure IS NOT NULL
        GROUP BY Tenure
        ORDER BY COUNT(*) DESC, Tenure ASC
        LIMIT 1
    ) AS t
)
WHERE Tenure IS NULL;


-- F. Impute MODE for CouponUsed

UPDATE customer_churn
SET CouponUsed = (
    SELECT mode_value
    FROM (
        SELECT CouponUsed AS mode_value
        FROM customer_churn
        WHERE CouponUsed IS NOT NULL
        GROUP BY CouponUsed
        ORDER BY COUNT(*) DESC, CouponUsed ASC
        LIMIT 1
    ) AS t
)
WHERE CouponUsed IS NULL;


-- G. Impute MODE for OrderCount

UPDATE customer_churn
SET OrderCount = (
    SELECT mode_value
    FROM (
        SELECT OrderCount AS mode_value
        FROM customer_churn
        WHERE OrderCount IS NOT NULL
        GROUP BY OrderCount
        ORDER BY COUNT(*) DESC, OrderCount ASC
        LIMIT 1
    ) AS t
)
WHERE OrderCount IS NULL;


-- QUESTION 2: HANDLING OUTLIERS

DELETE FROM customer_churn
WHERE WarehouseToHome > 100;


-- QUESTION 3: DEALING WITH INCONSISTENCIES

UPDATE customer_churn
SET PreferredLoginDevice = 'Mobile Phone'
WHERE PreferredLoginDevice = 'Phone';


UPDATE customer_churn
SET PreferedOrderCat = 'Mobile Phone'
WHERE PreferedOrderCat = 'Mobile';


-- QUESTION 4: STANDARDIZING PAYMENT MODES

UPDATE customer_churn
SET PreferredPaymentMode = 'Cash on Delivery'
WHERE PreferredPaymentMode = 'COD';


UPDATE customer_churn
SET PreferredPaymentMode = 'Credit Card'
WHERE PreferredPaymentMode = 'CC';


-- =====================================================
-- PART 2: DATA TRANSFORMATION
-- =====================================================


-- QUESTION 5: COLUMN RENAMING

ALTER TABLE customer_churn
CHANGE COLUMN PreferedOrderCat PreferredOrderCat VARCHAR(30);


ALTER TABLE customer_churn
CHANGE COLUMN HourSpendOnApp HoursSpentOnApp INT;


-- QUESTION 6: CREATING NEW COLUMNS

-- A. Create ComplaintReceived column

ALTER TABLE customer_churn
ADD COLUMN ComplaintReceived VARCHAR(5);


UPDATE customer_churn
SET ComplaintReceived =
CASE
    WHEN Complain = 1 THEN 'Yes'
    ELSE 'No'
END;


-- B. Create ChurnStatus column

ALTER TABLE customer_churn
ADD COLUMN ChurnStatus VARCHAR(10);


UPDATE customer_churn
SET ChurnStatus =
CASE
    WHEN Churn = 1 THEN 'Churned'
    ELSE 'Active'
END;


-- QUESTION 7: DROPPING UNNECESSARY COLUMNS

ALTER TABLE customer_churn
DROP COLUMN Churn,
DROP COLUMN Complain;


-- =====================================================
-- PART 3: DATA EXPLORATION AND ANALYSIS
-- =====================================================


-- QUESTION 8:
-- Count of churned and active customers

SELECT
    ChurnStatus,
    COUNT(*) AS Total_Customers
FROM customer_churn
GROUP BY ChurnStatus;


-- QUESTION 9:
-- Average tenure and total cashback of churned customers

SELECT
    AVG(Tenure) AS Average_Tenure,
    SUM(CashbackAmount) AS Total_Cashback
FROM customer_churn
WHERE ChurnStatus = 'Churned';


-- QUESTION 10:
-- Percentage of churned customers who complained

SELECT
    ROUND(
        SUM(CASE
            WHEN ComplaintReceived = 'Yes' THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*), 2
    ) AS Complaint_Percentage
FROM customer_churn
WHERE ChurnStatus = 'Churned';


-- QUESTION 11:
-- City tier with the highest number of churned customers
-- whose preferred order category is Laptop & Accessory

SELECT
    CityTier,
    COUNT(*) AS Total_Customers
FROM customer_churn
WHERE ChurnStatus = 'Churned'
AND PreferredOrderCat = 'Laptop & Accessory'
GROUP BY CityTier
ORDER BY Total_Customers DESC
LIMIT 1;


-- QUESTION 12:
-- Most preferred payment mode among active customers

SELECT
    PreferredPaymentMode,
    COUNT(*) AS Total_Customers
FROM customer_churn
WHERE ChurnStatus = 'Active'
GROUP BY PreferredPaymentMode
ORDER BY Total_Customers DESC
LIMIT 1;


-- QUESTION 13:
-- Total order amount hike for single customers
-- who prefer mobile phones

SELECT
    SUM(OrderAmountHikeFromlastYear) AS Total_OrderAmount_Hike
FROM customer_churn
WHERE MaritalStatus = 'Single'
AND PreferredOrderCat = 'Mobile Phone';


-- QUESTION 14:
-- Average number of devices registered by UPI users

SELECT
    AVG(NumberOfDeviceRegistered) AS Average_Devices
FROM customer_churn
WHERE PreferredPaymentMode = 'UPI';


-- QUESTION 15:
-- City tier with the highest number of customers

SELECT
    CityTier,
    COUNT(*) AS Total_Customers
FROM customer_churn
GROUP BY CityTier
ORDER BY Total_Customers DESC
LIMIT 1;


-- QUESTION 16:
-- Gender that utilized the highest number of coupons

SELECT
    Gender,
    SUM(CouponUsed) AS Total_Coupons
FROM customer_churn
GROUP BY Gender
ORDER BY Total_Coupons DESC
LIMIT 1;


-- QUESTION 17:
-- Number of customers and maximum hours spent on app
-- in each preferred order category

SELECT
    PreferredOrderCat,
    COUNT(*) AS Total_Customers,
    MAX(HoursSpentOnApp) AS Maximum_Hours
FROM customer_churn
GROUP BY PreferredOrderCat;


-- QUESTION 18:
-- Total order count of customers who prefer Credit Card
-- and have the maximum satisfaction score

SELECT
    SUM(OrderCount) AS Total_Order_Count
FROM customer_churn
WHERE PreferredPaymentMode = 'Credit Card'
AND SatisfactionScore = (
    SELECT MAX(SatisfactionScore)
    FROM customer_churn
);


-- QUESTION 19:
-- Average satisfaction score of customers who complained

SELECT
    AVG(SatisfactionScore) AS Average_Satisfaction
FROM customer_churn
WHERE ComplaintReceived = 'Yes';


-- QUESTION 20:
-- Preferred order categories of customers
-- who used more than 5 coupons

SELECT DISTINCT
    PreferredOrderCat
FROM customer_churn
WHERE CouponUsed > 5;


-- QUESTION 21:
-- Top 3 preferred order categories
-- with the highest average cashback amount

SELECT
    PreferredOrderCat,
    ROUND(AVG(CashbackAmount), 2) AS Average_Cashback
FROM customer_churn
GROUP BY PreferredOrderCat
ORDER BY Average_Cashback DESC
LIMIT 3;


-- QUESTION 22:
-- Preferred payment modes of customers whose
-- average tenure is 10 months and total orders exceed 500

SELECT
    PreferredPaymentMode,
    AVG(Tenure) AS Average_Tenure,
    SUM(OrderCount) AS Total_Orders
FROM customer_churn
GROUP BY PreferredPaymentMode
HAVING AVG(Tenure) = 10
AND SUM(OrderCount) > 500;


-- QUESTION 23:
-- Categorize customers based on warehouse distance
-- and display churn status breakdown

SELECT
    CASE
        WHEN WarehouseToHome <= 5
            THEN 'Very Close Distance'

        WHEN WarehouseToHome <= 10
            THEN 'Close Distance'

        WHEN WarehouseToHome <= 15
            THEN 'Moderate Distance'

        ELSE 'Far Distance'
    END AS Distance_Category,

    ChurnStatus,

    COUNT(*) AS Total_Customers

FROM customer_churn

GROUP BY
    Distance_Category,
    ChurnStatus

ORDER BY
    Distance_Category,
    ChurnStatus;


-- QUESTION 24:
-- Customer order details of married customers
-- living in City Tier 1 whose order count is
-- greater than the average order count

SELECT *
FROM customer_churn
WHERE MaritalStatus = 'Married'
AND CityTier = 1
AND OrderCount > (
    SELECT AVG(OrderCount)
    FROM customer_churn
);


-- =====================================================
-- PART 4: CUSTOMER RETURNS TABLE AND JOIN
-- =====================================================


-- QUESTION 25 (A):
-- Create customer_returns table

CREATE TABLE customer_returns (
    ReturnID INT PRIMARY KEY,
    CustomerID INT,
    ReturnDate DATE,
    RefundAmount INT
);


-- Insert customer return records

INSERT INTO customer_returns
(ReturnID, CustomerID, ReturnDate, RefundAmount)
VALUES
(1001, 50022, '2023-01-01', 2130),
(1002, 50316, '2023-01-23', 2000),
(1003, 51099, '2023-02-14', 2290),
(1004, 52321, '2023-03-08', 2510),
(1005, 52928, '2023-03-20', 3000),
(1006, 53749, '2023-04-17', 1740),
(1007, 54206, '2023-04-21', 3250),
(1008, 54838, '2023-04-30', 1990);


-- Display customer returns table

SELECT *
FROM customer_returns;


-- QUESTION 25 (B):
-- Display return details along with customer details
-- of customers who have churned and complained

SELECT
    cr.ReturnID,
    cr.CustomerID,
    cr.ReturnDate,
    cr.RefundAmount,
    cc.*
FROM customer_returns cr

INNER JOIN customer_churn cc
ON cr.CustomerID = cc.CustomerID

WHERE cc.ChurnStatus = 'Churned'
AND cc.ComplaintReceived = 'Yes';


-- =====================================================
-- PART 5: FINAL VERIFICATION
-- =====================================================


-- Check total customer records

SELECT COUNT(*) AS Total_Customers
FROM customer_churn;


-- Check missing values

SELECT
    SUM(WarehouseToHome IS NULL) AS Missing_WarehouseToHome,
    SUM(HoursSpentOnApp IS NULL) AS Missing_HoursSpentOnApp,
    SUM(Tenure IS NULL) AS Missing_Tenure,
    SUM(CouponUsed IS NULL) AS Missing_CouponUsed,
    SUM(OrderCount IS NULL) AS Missing_OrderCount,
    SUM(DaySinceLastOrder IS NULL) AS Missing_DaySinceLastOrder
FROM customer_churn;


-- Check churn status

SELECT
    ChurnStatus,
    COUNT(*) AS Total_Customers
FROM customer_churn
GROUP BY ChurnStatus;


-- Check complaint status

SELECT
    ComplaintReceived,
    COUNT(*) AS Total_Complaints
FROM customer_churn
GROUP BY ComplaintReceived;


-- Display final customer table

SELECT *
FROM customer_churn;


-- Display final customer returns table

SELECT *
FROM customer_returns;


