USE SQLMath;
GO

-- rectangle method
DECLARE @StartX float = 0;
DECLARE @EndX float = 3;
DECLARE @Intervals int = 100;

DECLARE @Width float = (@EndX - @StartX) / @Intervals;

SELECT
    SUM(POWER( @StartX + (value + 0.5) * @Width, 2) * @Width ) AS RectangleApproximation
FROM GENERATE_SERIES(0, @Intervals - 1);



-- trapezoidal rule


DECLARE @StartX float = 0;
DECLARE @EndX float = 3;
DECLARE @Intervals int = 100;
DECLARE @Width float = (@EndX - @StartX) / @Intervals;

;WITH Points AS (
 SELECT
  value AS PointNumber
 ,@StartX + value * @Width AS X
 FROM GENERATE_SERIES(0, @Intervals)
),
FunctionValues AS (
SELECT
  PointNumber
 ,X
 ,POWER(X, 2) AS Y
FROM Points
),
Trapezoids AS (
  SELECT
   PointNumber
  ,Y
  ,LEAD(Y) OVER (ORDER BY PointNumber) AS NextY
  FROM FunctionValues
)
SELECT
    SUM((Y + NextY) / 2.0 * @Width) AS TrapezoidalApproximation
FROM Trapezoids
WHERE NextY IS NOT NULL;


--- Simpson's Rule

DECLARE @StartX float = 0;
DECLARE @EndX float = 3;
DECLARE @Intervals int = 100;

IF @Intervals <= 0 OR @Intervals % 2 <> 0
    THROW 50001, 'The number of intervals must be a positive even number.', 1;

DECLARE @Width float = (@EndX - @StartX) / @Intervals;

;WITH Points AS (
    SELECT
        value AS PointNumber
    ,@StartX + value * @Width AS X
    FROM GENERATE_SERIES(0, @Intervals)
),
FunctionValues AS (
SELECT
    PointNumber
    ,POWER(X, 2) AS Y
FROM Points
)
SELECT
@Width / 3.0 * SUM( 
    CASE
        WHEN PointNumber IN (0, @Intervals) THEN Y
        WHEN PointNumber % 2 = 1 THEN 4.0 * Y
        ELSE 2.0 * Y
    END ) AS SimpsonApproximation
FROM FunctionValues;
