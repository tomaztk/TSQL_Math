USE SQLMath;
GO

-- General Z

DECLARE @NumberOfSamples int = 10000;
DECLARE @Mean float = 100;
DECLARE @StandardDeviation float = 15;

;WITH RandomNumbers AS
(
SELECT
 s.value AS SampleNumber
,(ABS(CONVERT(bigint, CHECKSUM(NEWID()))) + 1.0) / 2147483649.0 AS U1
,ABS(CONVERT(bigint, CHECKSUM(NEWID()))) / 2147483648.0 AS U2

 FROM GENERATE_SERIES(1, @NumberOfSamples) AS s
),
NormalNumbers AS
(
SELECT
    SampleNumber
    ,SQRT(-2.0 * LOG(U1)) * COS(2.0 * PI() * U2) AS Z
FROM RandomNumbers
)
SELECT
  SampleNumber
, @Mean + @StandardDeviation * Z AS NormalValue
FROM NormalNumbers
ORDER BY SampleNumber;


--- General Z with calculation of mean and SD

DECLARE @NumberOfSamples int = 10000;
DECLARE @Mean float = 100;
DECLARE @StandardDeviation float = 15;

;WITH RandomNumbers AS
(
SELECT
 s.value AS SampleNumber
,(ABS(CONVERT(bigint, CHECKSUM(NEWID()))) + 1.0) / 2147483649.0 AS U1
,ABS(CONVERT(bigint, CHECKSUM(NEWID()))) / 2147483648.0 AS U2

 FROM GENERATE_SERIES(1, @NumberOfSamples) AS s
),
NormalNumbers AS
(
SELECT 
   @Mean + @StandardDeviation * (SQRT(-2.0 * LOG(U1)) * COS(2.0 * PI()*U2)) AS NormalValue
FROM RandomNumbers
)
SELECT
    COUNT(*) AS SampleCount
    ,AVG(NormalValue) AS SampleMean
    ,STDEV(NormalValue) AS SampleStandardDeviatio
    ,MIN(NormalValue) AS MinimumValue
    ,MAX(NormalValue) AS MaximumValue
FROM NormalNumbers
 

-- Deviations from mean; 1SD, 2SD, and 3SD

DECLARE @NumberOfSamples int = 10000;
DECLARE @Mean float = 100;
DECLARE @StandardDeviation float = 15;

;WITH RandomNumbers AS
(
SELECT
 s.value AS SampleNumber
,(ABS(CONVERT(bigint, CHECKSUM(NEWID()))) + 1.0) / 2147483649.0 AS U1
,ABS(CONVERT(bigint, CHECKSUM(NEWID()))) / 2147483648.0 AS U2

 FROM GENERATE_SERIES(1, @NumberOfSamples) AS s
),
NormalNumbers AS
(
SELECT 
   @Mean + @StandardDeviation * (SQRT(-2.0 * LOG(U1)) * COS(2.0 * PI()*U2)) AS NormalValue
FROM RandomNumbers
)
SELECT
  COUNT(*) AS TotalSamples
,100.0*AVG(CASE WHEN ABS(NormalValue - @Mean)<= @StandardDeviation THEN 1.0 ELSE 0.0 END) WithinOneStandardDeviation
,100.0 * AVG(CASE WHEN ABS(NormalValue - @Mean)<= 2 * @StandardDeviation THEN 1.0 ELSE 0.0 END) AS WithinTwoStandardDeviations
,100.0 * AVG(CASE WHEN ABS(NormalValue - @Mean) <= 3 * @StandardDeviation THEN 1.0 ELSE 0.0 END) AS WithinThreeStandardDeviations

FROM NormalNumbers;




---- visualization

DECLARE @NumberOfSamples int = 10000;
DECLARE @Mean float = 100;
DECLARE @StandardDeviation float = 15;
DECLARE @BucketCount int = 20;
DECLARE @BarWidth int = 50;

-- Generate normally distributed values
DROP TABLE IF EXISTS #NormalNumbers;

;WITH RandomNumbers AS
(
    SELECT
        s.value AS SampleNumber,
        (ABS(CONVERT(bigint, CHECKSUM(NEWID()))) + 1.0)
            / 2147483649.0 AS U1,
        ABS(CONVERT(bigint, CHECKSUM(NEWID())))
            / 2147483648.0 AS U2
    FROM GENERATE_SERIES(1, @NumberOfSamples) AS s
),
NormalNumbers AS
(
    SELECT
        SampleNumber,
        SQRT(-2.0 * LOG(U1))
            * COS(2.0 * PI() * U2) AS Z
    FROM RandomNumbers
)
SELECT
    SampleNumber,
    @Mean + @StandardDeviation * Z AS NormalValue
INTO #NormalNumbers
FROM NormalNumbers;

-- Determine the range of generated values
DECLARE @MinValue float;
DECLARE @MaxValue float;
DECLARE @BucketWidth float;

SELECT
    @MinValue = MIN(NormalValue),
    @MaxValue = MAX(NormalValue)
FROM #NormalNumbers;

SET @BucketWidth = (@MaxValue - @MinValue) / @BucketCount;

-- Assign values to buckets and count occurrences
;WITH AssignedBuckets AS
(
    SELECT
        CASE
            WHEN @BucketWidth = 0 THEN 1
            WHEN NormalValue >= @MaxValue THEN @BucketCount
            ELSE CONVERT(int,
                FLOOR((NormalValue - @MinValue) / @BucketWidth)
            ) + 1
        END AS BucketNumber
    FROM #NormalNumbers
),
BucketCounts AS
(
    SELECT
        BucketNumber,
        COUNT(*) AS Occurrences
    FROM AssignedBuckets
    GROUP BY BucketNumber
),
AllBuckets AS
(
    SELECT
        value AS BucketNumber,
        @MinValue + (value - 1) * @BucketWidth AS RangeStart,
        @MinValue + value * @BucketWidth AS RangeEnd
    FROM GENERATE_SERIES(1, @BucketCount)
),
Histogram AS
(
    SELECT
        b.BucketNumber,
        b.RangeStart,
        b.RangeEnd,
        ISNULL(c.Occurrences, 0) AS Occurrences
    FROM AllBuckets AS b
    LEFT JOIN BucketCounts AS c
        ON c.BucketNumber = b.BucketNumber
)
SELECT
    BucketNumber,
    CAST(RangeStart AS decimal(10,2)) AS RangeStart,
    CAST(RangeEnd AS decimal(10,2)) AS RangeEnd,
    Occurrences,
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
ORDER BY BucketNumber;