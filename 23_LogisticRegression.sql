USE SQLMath;
GO

-- sample data
DROP TABLE IF EXISTS #LogisticData;
CREATE TABLE #LogisticData ( X float,Y int );

INSERT INTO #LogisticData VALUES
(0.1, 0),
(0.2, 0),
(0.3, 0),
(0.4, 0),
(0.5, 1),
(0.6, 0),
(0.7, 1),
(0.8, 1),
(0.9, 0),
(1.0, 1),
(1.1, 1),
(1.2, 1);

SELECT *
FROM #LogisticData;

-- sigmoid function

DECLARE @Z float = 1.5;

SELECT
    @Z AS Z
    ,CASE WHEN @Z >= 0 THEN 1.0 / (1.0 + EXP(-@Z))
        ELSE EXP(@Z) / (1.0 + EXP(@Z)) END AS Probability;

-- calculate for complete dataset
SELECT
    X
    ,Y
    ,CASE WHEN X >= 0 THEN 1.0 / (1.0 + EXP(-X)) ELSE EXP(X) / (1.0 + EXP(X))
    END AS Probability
FROM #LogisticData;


-- Gradient descent

DECLARE @B0 float = 0.0;
DECLARE @B1 float = 0.0;

DECLARE @LearningRate float = 0.5;
DECLARE @Tolerance float = 0.00000001;

DECLARE @GradientB0 float;
DECLARE @GradientB1 float;

DECLARE @GradientMagnitude float = 1.0;
DECLARE @Iteration int = 0;
DECLARE @MaxIterations int = 20000;

WHILE @Iteration < @MaxIterations
BEGIN
    ;WITH Scores AS
    (
        SELECT
            X
            ,Y
            ,@B0 + @B1 * X AS Z
        FROM #LogisticData
    ),
    Probabilities AS
    (
        SELECT
             X
            ,Y
            ,CASE WHEN Z >= 0  THEN 1.0 / (1.0 + EXP(-Z))
                ELSE  EXP(Z) / (1.0 + EXP(Z))
            END AS P
        FROM Scores
    )
    SELECT
        @GradientB0 = AVG(P - Y),
        @GradientB1 = AVG((P - Y) * X)
    FROM Probabilities;

    SET @GradientMagnitude = SQRT( POWER(@GradientB0, 2)+ POWER(@GradientB1, 2));

    IF @GradientMagnitude <= @Tolerance
        BREAK;

    SET @B0 = @B0 - @LearningRate * @GradientB0;
    SET @B1 = @B1 - @LearningRate * @GradientB1;

    SET @Iteration += 1;
END;

SELECT
    @B0 AS Intercept,
    @B1 AS Coefficient,
    @Iteration AS Iterations,
    @GradientMagnitude AS FinalGradientMagnitude;

-- Loss function

;WITH Scores AS
(
    SELECT
        X
        ,Y
        ,@B0 + @B1 * X AS Z
    FROM #LogisticData
),
Losses AS
(
    SELECT
        CASE
            WHEN Z >= 0  THEN Z * (1 - Y) + LOG(1.0 + EXP(-Z))
            ELSE  -Y * Z + LOG(1.0 + EXP(Z))
        END AS Loss
    FROM Scores
)
SELECT AVG(Loss) AS BinaryCrossEntropy
FROM Losses;


-- Predictions

SELECT
    X
    ,Y AS ActualClass
    ,CASE
        WHEN @B0 + @B1 * X >= 0 THEN 1.0 / (1.0 + EXP(-(@B0 + @B1 * X)))
        ELSE EXP(@B0 + @B1 * X) / (1.0 + EXP(@B0 + @B1 * X))
    END AS PredictedProbability
    ,CASE WHEN @B0 + @B1 * X >= 0 THEN 1  ELSE 0 END AS PredictedClass
FROM #LogisticData
ORDER BY X;




-- evaluate predictions

;WITH Predictions AS
(
    SELECT
        Y AS ActualClass,
        CASE
            WHEN @B0 + @B1 * X >= 0 THEN 1
            ELSE 0
        END AS PredictedClass
    FROM #LogisticData
)
SELECT
    COUNT(*) AS TotalObservations,
    SUM(
        CASE
            WHEN ActualClass = PredictedClass THEN 1
            ELSE 0
        END
    ) AS CorrectPredictions,
    AVG(
        CASE
            WHEN ActualClass = PredictedClass THEN 1.0
            ELSE 0.0
        END
    ) AS Accuracy