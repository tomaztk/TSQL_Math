USE SQLMath;
GO

DROP TABLE IF EXISTS #Transitions;
CREATE TABLE #Transitions
(
    CurrentState varchar(20) NOT NULL,
    NextState    varchar(20) NOT NULL,
    Probability  float       NOT NULL,
    PRIMARY KEY (CurrentState, NextState)
);

-- Generate some random data
INSERT INTO #Transitions (CurrentState, NextState, Probability)
VALUES
    ('Browsing',  'Browsing',  0.60),
    ('Browsing',  'Purchased', 0.30),
    ('Browsing',  'Inactive',  0.10),

    ('Purchased', 'Browsing',  0.20),
    ('Purchased', 'Purchased', 0.70),
    ('Purchased', 'Inactive',  0.10),

    ('Inactive',  'Browsing',  0.10),
    ('Inactive',  'Purchased', 0.00),
    ('Inactive',  'Inactive',  0.90);


SELECT
    CurrentState
    ,SUM(Probability) AS TotalProbability
    ,CASE WHEN ABS(SUM(Probability) - 1.0) < 1e-9 THEN 'OK' ELSE 'CHECK ME' END AS RowCheck
FROM #Transitions
GROUP BY CurrentState;





---
;WITH StateProbabilities AS
(
SELECT
     CAST('Browsing' AS varchar(20)) AS State
    ,CAST(1.0 AS float)   AS Probability
)
SELECT
    t.NextState AS State
    ,SUM(s.Probability * t.Probability) AS Probability
FROM StateProbabilities AS s
INNER JOIN #Transitions AS t
    ON t.CurrentState = s.State
GROUP BY t.NextState
ORDER BY t.NextState;


SELECT
    a.CurrentState
    ,b.NextState
    ,SUM(a.Probability * b.Probability) AS TwoStepProbability
FROM #Transitions AS a
INNER JOIN #Transitions AS b
    ON b.CurrentState = a.NextState
GROUP BY
    a.CurrentState,
    b.NextState
ORDER BY
    a.CurrentState,
    b.NextState;


-- 20 steps

DECLARE @NumberOfSteps int         = 20;
DECLARE @CurrentState  varchar(20) = 'Browsing';
DECLARE @Step          int         = 0;
DECLARE @RandomValue   float;

DROP TABLE IF EXISTS #CustomerJourney;

CREATE TABLE #CustomerJourney
(
    StepNumber    int         NOT NULL,
    CustomerState varchar(20) NOT NULL
);

INSERT INTO #CustomerJourney (StepNumber, CustomerState)
VALUES (0, @CurrentState);

WHILE @Step < @NumberOfSteps
BEGIN

    SET @RandomValue = RAND(CHECKSUM(NEWID()));

    -- Pick the first state whose cumulative probability exceeds the random number.
    -- The tie-breaker on NextState matches the window ordering, so a state with
    -- zero probability can never be chosen over the state before it.
    SELECT TOP (1)
        @CurrentState = c.NextState
    FROM
    (
    SELECT
     NextState
    ,SUM(Probability) OVER (ORDER BY NextState ROWS UNBOUNDED PRECEDING) AS CumulativeProbability
    FROM #Transitions
    WHERE CurrentState = @CurrentState
    ) AS c
    WHERE c.CumulativeProbability > @RandomValue
    ORDER BY
        c.CumulativeProbability,
        c.NextState;

    SET @Step += 1;

    INSERT INTO #CustomerJourney (StepNumber, CustomerState)
    VALUES (@Step, @CurrentState);
END;

SELECT
    StepNumber,
    CustomerState
FROM #CustomerJourney
ORDER BY StepNumber;


-- dist

DECLARE @Iterations int = 100;

DROP TABLE IF EXISTS #StateDistribution;
CREATE TABLE #StateDistribution
(State varchar(20) PRIMARY KEY, Probability float);

INSERT INTO #StateDistribution
VALUES
    ('Browsing', 1.0),
    ('Purchased', 0.0),
    ('Inactive', 0.0);

DECLARE @Iteration int = 0;

WHILE @Iteration < @Iterations
BEGIN
    DROP TABLE IF EXISTS #NextDistribution;

    SELECT
        t.NextState AS State,
        SUM(s.Probability * t.Probability) AS Probability
    INTO #NextDistribution
    FROM #StateDistribution AS s
    INNER JOIN #Transitions AS t
        ON t.CurrentState = s.State
    GROUP BY t.NextState;

    TRUNCATE TABLE #StateDistribution;

    INSERT INTO #StateDistribution
    SELECT
        State,
        Probability
    FROM #NextDistribution;

    SET @Iteration += 1;
END;

SELECT
    State,
    Probability
FROM #StateDistribution
ORDER BY State;