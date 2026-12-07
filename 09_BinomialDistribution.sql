USE [SQLMath];
GO


DECLARE @NumberOfTrials int = 10;
DECLARE @ProbabilityOfSuccess float = 0.2;

;WITH BinomialDistribution AS
(
    -- Probability of zero successes
    SELECT
        0 AS NumberOfSuccesses,
        POWER(
            1.0 - @ProbabilityOfSuccess,
            @NumberOfTrials
        ) AS Probability

    UNION ALL

    -- Calculate the next probability
    SELECT
        NumberOfSuccesses + 1,
        CASE
            WHEN @ProbabilityOfSuccess = 0 THEN 0
            WHEN @ProbabilityOfSuccess = 1 THEN
                CASE
                    WHEN NumberOfSuccesses + 1 = @NumberOfTrials
                    THEN 1.0
                    ELSE 0.0
                END
            ELSE
                Probability
                * (@NumberOfTrials - NumberOfSuccesses)
                * @ProbabilityOfSuccess
                / (
                    (NumberOfSuccesses + 1)
                    * (1.0 - @ProbabilityOfSuccess)
                )
        END
    FROM BinomialDistribution
    WHERE NumberOfSuccesses < @NumberOfTrials
)
SELECT
    NumberOfSuccesses,
    Probability,
    Probability * 100 AS ProbabilityPercentage
FROM BinomialDistribution
ORDER BY NumberOfSuccesses
OPTION (MAXRECURSION 100);


-- simulation

DECLARE @NumberOfExperiments int = 10000;
DECLARE @NumberOfTrials int = 10;
DECLARE @ProbabilityOfSuccess float = 0.2;

DROP TABLE IF EXISTS #BinomialSamples;

;WITH TrialResults AS
(
    SELECT
        e.value AS ExperimentNumber,
        t.value AS TrialNumber,

        CASE
            WHEN
                (ABS(CONVERT(bigint, CHECKSUM(NEWID()))) + 1.0)
                / 2147483649.0 <= @ProbabilityOfSuccess
            THEN 1
            ELSE 0
        END AS IsSuccess

    FROM GENERATE_SERIES(1, @NumberOfExperiments) AS e
    CROSS JOIN GENERATE_SERIES(1, @NumberOfTrials) AS t
)
SELECT
    ExperimentNumber,
    SUM(IsSuccess) AS NumberOfSuccesses
INTO #BinomialSamples
FROM TrialResults
GROUP BY ExperimentNumber;

-- Show the first experiments
SELECT TOP (20)
    ExperimentNumber,
    NumberOfSuccesses
FROM #BinomialSamples
ORDER BY ExperimentNumber;


---- visualization

DECLARE @NumberOfTrials int = 10;
DECLARE @BarWidth int = 50;

;WITH SuccessCounts AS
(
    SELECT
        NumberOfSuccesses,
        COUNT(*) AS Occurrences
    FROM #BinomialSamples
    GROUP BY NumberOfSuccesses
),
Histogram AS
(
    SELECT
        n.value AS NumberOfSuccesses,
        ISNULL(s.Occurrences, 0) AS Occurrences
    FROM GENERATE_SERIES(0, @NumberOfTrials) AS n
    LEFT JOIN SuccessCounts AS s
        ON s.NumberOfSuccesses = n.value
)
SELECT
    NumberOfSuccesses,
    Occurrences,
    CAST(
        100.0 * Occurrences
        / SUM(Occurrences) OVER ()
        AS decimal(6,2)
    ) AS Percentage,
    REPLICATE
    (
        '*',
        CASE
            WHEN Occurrences = 0 THEN 0
            WHEN ROUND(
                1.0 * Occurrences * @BarWidth
                / MAX(Occurrences) OVER (),
                0
            ) < 1 THEN 1
            ELSE CONVERT(int, ROUND(
                1.0 * Occurrences * @BarWidth
                / MAX(Occurrences) OVER (),
                0
            ))
        END
    ) AS Histogram
FROM Histogram
ORDER BY NumberOfSuccesses;