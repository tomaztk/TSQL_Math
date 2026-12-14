USE SQLMath;
GO

-- Calculating FFT

DECLARE @SampleCount int = 16;
DECLARE @SamplingRate float = 16.0;
DROP TABLE IF EXISTS #Signal;

CREATE TABLE #Signal
(
 SampleNumber int
,SignalValue float
);

INSERT INTO #Signal(SampleNumber, SignalValue)
SELECT
s.value
,SIN(
    2.0 * PI() * 2.0 * s.value / @SampleCount
)
+
0.5 * SIN(
    2.0 * PI() * 3.0 * s.value / @SampleCount
)
FROM GENERATE_SERIES(0, @SampleCount - 1) AS s;

SELECT
 SampleNumber
,SignalValue
FROM #Signal
ORDER BY SampleNumber;

-- Calculating DFT


DECLARE @SampleCount int = 16;
DECLARE @SamplingRate float = 16.0;

;WITH DFT AS
(
    SELECT
 f.value AS FrequencyBin
,f.value * @SamplingRate / @SampleCount AS FrequencyHz
,SUM( s.SignalValue * COS( 2.0 * PI() * f.value * s.SampleNumber / @SampleCount ) ) AS RealPart
,SUM( -s.SignalValue * SIN( 2.0 * PI() * f.value * s.SampleNumber / @SampleCount ) ) AS ImaginaryPart
 
 FROM GENERATE_SERIES(
    0
 ,@SampleCount / 2
    ) AS f

    CROSS JOIN #Signal AS s
    GROUP BY f.value
),
Spectrum AS
(
    SELECT
    FrequencyBin
    ,FrequencyHz
    ,RealPart
    ,ImaginaryPart
    ,SQRT( POWER(RealPart, 2) + POWER(ImaginaryPart, 2) ) AS Magnitude

    FROM DFT
)
SELECT
FrequencyBin
,FrequencyHz
,RealPart
,ImaginaryPart
,Magnitude
,CASE WHEN FrequencyBin = 0 OR FrequencyBin = @SampleCount / 2 THEN Magnitude / @SampleCount
   ELSE 2.0 * Magnitude / @SampleCount END AS Amplitude

FROM Spectrum
ORDER BY FrequencyBin;
