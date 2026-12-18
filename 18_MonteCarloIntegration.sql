DECLARE @NumberOfSamples int = 100000;

;WITH RandomSamples AS
(
    SELECT RAND(CHECKSUM(NEWID())) AS X
    FROM GENERATE_SERIES(1, @NumberOfSamples)
),
FunctionValues AS
(
SELECT
     X
    ,X * X AS FunctionValue
FROM RandomSamples
)
SELECT
    COUNT_BIG(*) AS NumberOfSamples
    ,AVG(FunctionValue) AS EstimatedIntegral
FROM FunctionValues;


----
DECLARE @A float = 2.0;
DECLARE @B float = 5.0;
DECLARE @NumberOfSamples int = 100000;

;WITH RandomSamples AS
(
    SELECT  @A + (@B - @A) * RAND(CHECKSUM(NEWID())) AS X
    FROM GENERATE_SERIES(1, @NumberOfSamples)
),
FunctionValues AS (
SELECT  X ,X * X AS FunctionValue
FROM RandomSamples
)
SELECT
    COUNT_BIG(*) AS NumberOfSamples
    ,@A AS StartPoint
    ,@B AS EndPoint
    ,(@B - @A) * AVG(FunctionValue) AS EstimatedIntegral
FROM FunctionValues;


-- two dimensions:

DECLARE @NumberOfSamples int = 100000;

;WITH RandomSamples AS
(
SELECT
    RAND(CHECKSUM(NEWID())) AS X
    ,RAND(CHECKSUM(NEWID())) AS Y
FROM GENERATE_SERIES(1, @NumberOfSamples)
),
FunctionValues AS
(
SELECT  X, Y, X * X + Y * Y AS FunctionValue
FROM RandomSamples
)
SELECT
    COUNT_BIG(*) AS NumberOfSamples
    ,AVG(FunctionValue) AS EstimatedVolume
FROM FunctionValues;


-- comparing accuracy

DECLARE @MaxSamples int = 100000;

DROP TABLE IF EXISTS #RandomSamples;

CREATE TABLE #RandomSamples
(
    SampleNumber int NOT NULL,
    FunctionValue float NOT NULL
);

INSERT INTO #RandomSamples
(
    SampleNumber,
    FunctionValue
)
SELECT
    value,
    x.X * x.X
FROM GENERATE_SERIES(1, @MaxSamples)
CROSS APPLY
(
    SELECT RAND(CHECKSUM(NEWID())) AS X
) AS x;

;WITH SampleSizes AS
(
    SELECT value AS NumberOfSamples
    FROM GENERATE_SERIES(1000, @MaxSamples, 1000)
),
Estimates AS
(
    SELECT
        s.NumberOfSamples,
        AVG(r.FunctionValue) AS EstimatedIntegral
    FROM SampleSizes AS s
    INNER JOIN #RandomSamples AS r
        ON r.SampleNumber <= s.NumberOfSamples
    GROUP BY s.NumberOfSamples
)
SELECT
    NumberOfSamples,
    EstimatedIntegral,
    ABS(EstimatedIntegral - 1.0 / 3.0) AS AbsoluteError
FROM Estimates
ORDER BY NumberOfSamples;