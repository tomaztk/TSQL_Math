USE SQLMath;
GO

-- Generate some data
DROP TABLE IF EXISTS #RegressionData;
CREATE TABLE #RegressionData
(X float,Y float);

INSERT INTO #RegressionData VALUES
(1, 3),
(2, 5),
(3, 7),
(4, 9),
(5, 11),
(6, 13);

SELECT *
FROM #RegressionData;


-- Calculate the coefficients

;WITH Averages AS
(
SELECT
     AVG(X) AS MeanX
    ,AVG(Y) AS MeanY
FROM #RegressionData
),
Coefficients AS
(
SELECT
     a.MeanX
    ,a.MeanY
    ,SUM((d.X - a.MeanX) * (d.Y - a.MeanY))/ NULLIF(SUM(POWER(d.X - a.MeanX, 2)),0) AS Slope
FROM #RegressionData AS d
CROSS JOIN Averages AS a
GROUP BY a.MeanX, a.MeanY
)
SELECT
    Slope
    ,MeanY - Slope * MeanX AS Intercept
FROM Coefficients;



---Make predictions
;WITH Averages AS
(
    SELECT
        AVG(X) AS MeanX
        ,AVG(Y) AS MeanY
    FROM #RegressionData
),
Coefficients AS
(
   SELECT
     a.MeanX
    ,a.MeanY
    ,SUM((d.X - a.MeanX) * (d.Y - a.MeanY))/ NULLIF(SUM(POWER(d.X - a.MeanX, 2)),0) AS Slope
    FROM #RegressionData AS d
    CROSS JOIN Averages AS a
    GROUP BY a.MeanX, a.MeanY
)
SELECT
    d.X
    ,d.Y AS ActualY
    ,c.MeanY - c.Slope * c.MeanX + c.Slope * d.X AS PredictedY
    ,d.Y - ( c.MeanY - c.Slope * c.MeanX+ c.Slope * d.X) AS Residual
FROM #RegressionData AS d
CROSS JOIN Coefficients AS c
ORDER BY d.X;


-- evaluate



;WITH Averages AS
(
SELECT
    AVG(X) AS MeanX
    ,AVG(Y) AS MeanY
FROM #RegressionData
),
Coefficients AS
(
SELECT
   a.MeanX
  ,a.MeanY
  ,SUM((d.X - a.MeanX) * (d.Y - a.MeanY))/ NULLIF(SUM(POWER(d.X - a.MeanX, 2)),0) AS Slope
FROM #RegressionData AS d
CROSS JOIN Averages AS a
GROUP BY a.MeanX, a.MeanY
),
Predictions AS
(
SELECT
        d.Y
    ,c.MeanY
    ,c.MeanY - c.Slope * c.MeanX  + c.Slope * d.X AS PredictedY
FROM #RegressionData AS d
CROSS JOIN Coefficients AS c
)
SELECT
    1.0 -  SUM(POWER(Y - PredictedY, 2)) /  NULLIF( SUM(POWER(Y - MeanY, 2)), 0 ) AS R2
    ,AVG(ABS(Y - PredictedY)) AS MeanAbsoluteError
    ,SQRT(AVG(POWER(Y - PredictedY, 2))) AS RootMeanSquaredError
FROM Predictions;



---- Procedure


CREATE OR ALTER PROCEDURE dbo.CalculateLinearRegression
AS
BEGIN
    SET NOCOUNT ON;

    ;WITH Averages AS
    (
        SELECT
            AVG(X) AS MeanX,
            AVG(Y) AS MeanY
        FROM #RegressionData
    ),
    Coefficients AS
    (
        SELECT
            a.MeanX,
            a.MeanY,
            SUM(
                (d.X - a.MeanX) *
                (d.Y - a.MeanY)
            )
            /
            NULLIF(
                SUM(POWER(d.X - a.MeanX, 2)),
                0
            ) AS Slope
        FROM #RegressionData AS d
        CROSS JOIN Averages AS a
        GROUP BY a.MeanX, a.MeanY
    ),
    Predictions AS
    (
        SELECT
            d.Y,
            c.MeanY,
            c.Slope,
            c.MeanY - c.Slope * c.MeanX
                + c.Slope * d.X AS PredictedY
        FROM #RegressionData AS d
        CROSS JOIN Coefficients AS c
    )
    SELECT
        MAX(Slope) AS Slope,
        MAX(MeanY - Slope * 0.0) AS Intercept,
        1.0 -
            SUM(POWER(Y - PredictedY, 2))
            / NULLIF(SUM(POWER(Y - MeanY, 2)), 0) AS R2,
        AVG(ABS(Y - PredictedY)) AS MeanAbsoluteError,
        SQRT(AVG(POWER(Y - PredictedY, 2))) AS RootMeanSquaredError
    FROM Predictions;
END;
GO


