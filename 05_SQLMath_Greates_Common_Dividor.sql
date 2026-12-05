USE [SQLMath];
GO

-- GCD


DECLARE @A int = 60;
DECLARE @B INT =84;

;with Euclidian AS (

SELECT 
CAST(@A AS bigint) AS a
,CAST(@B as bigint) AS b

UNION ALL

SELECT
 b
 ,a % b
FROM Euclidian
WHERE b <> 0
)
SELECT 
a as GCD
FROM Euclidian
WHERE b= 0;

-- LCM


DECLARE @A int = 60;
DECLARE @B INT =84;

;with Euclidian AS (
SELECT 
CAST(@A AS bigint) AS a
,CAST(@B as bigint) AS b

UNION ALL

SELECT
b
,a % b
FROM Euclidian
WHERE b <> 0
),

GCD AS (
    SELECT a AS gcd
    FROM Euclidian
    WHERE b = 0

)
SELECT
@A AS N1
,@B AS N2
,gcd 
,CAST(@A AS DECIMAL(38,0)) * @B / gcd AS LCM
FROM GCD
OPTION (MAXRECURSION 100);


-- Combined in a Procedure

CREATE OR ALTER PROCEDURE dbo.CalculateGCD_LCM
@A INT
,@B INT
AS
BEGIN

IF @A IS NULL or @B IS NULL
 THROW 50001, 'Both numbers must be provided!', 1;

IF @A <= 0 OR @B <= 0
 THROW 50002, 'Both numbers must be positive integers!', 1;

;with Euclidian AS (
SELECT 
CAST(@A AS bigint) AS a
,CAST(@B as bigint) AS b

UNION ALL

SELECT
b
,a % b
FROM Euclidian
WHERE b <> 0
),

GCD AS (
    SELECT a AS gcd
    FROM Euclidian
    WHERE b = 0

)

SELECT
@A AS N1
,@B AS N2
,gcd 
,CAST(@A AS DECIMAL(38,0)) * @B / gcd AS LCM
FROM GCD
OPTION (MAXRECURSION 100);

END;
GO


-- Run
EXEC dbo.CalculateGCD_LCM
@A = 84
,@B = 60;
GO

