USE [SQLMath];
GO

-- ### Checking PI() function in T-SQL

SELECT PI()
-- 3.14159265358979


SELECT CAST(PI() AS DECIMAL(38,37))
-- 3.1415926535897931159979634685441851616


SELECT CAST(PI() AS VARCHAR(800))
-- 3.14159

-- ----- ----- ----- ----- ----- ----- ----- ---
-- MONTE CARLO Method for estimation PI
-- ----- ----- ----- ----- ----- ----- ----- ---

DECLARE @N INT = 100000;

;WITH RandomPoints AS (
	SELECT 
	2.00 * r.x - 1.00 AS x
	,2.00 * r.y - 1.00 AS y
	FROM generate_series(1, @N) AS s
	CROSS APPLY
	(
	 SELECT
	   RAND(CHECKSUM(NEWID())) AS X
	   ,RAND(CHECKSUM(NEWID())) AS Y
	) AS r
)
SELECT
COUNT_BIG(*) AS TotalPoints
,SUM( CASE WHEN x*x + y*y <= 1 THEN 1 ELSE 0 END) AS PointsInsideCircle
,CAST(4.0 AS FLOAT)*SUM(CASE WHEN  x*x + y*y <= 1 THEN 1 ELSE 0 END)/COUNT_BIG(*) AS EstimatedPI
FROM RandomPOints