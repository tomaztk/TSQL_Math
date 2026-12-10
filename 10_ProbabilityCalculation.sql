USE [SQLMath];
GO


;WITH DiceRolls AS
(
SELECT
  d1.value AS Die1
 ,d2.value AS Die2
 ,d1.value + d2.value AS DiceSum
FROM GENERATE_SERIES(1, 6) AS d1
CROSS JOIN GENERATE_SERIES(1, 6) AS d2
)
SELECT
 COUNT(*) AS TotalOutcomes
,SUM(CASE WHEN DiceSum = 7 THEN 1 ELSE 0 END) AS OutcomesWithSum7
,1.0 * SUM(CASE WHEN DiceSum = 7 THEN 1 ELSE 0 END) / COUNT(*) AS ProbabilitySum

FROM DiceRolls;


-- calculating probablities at once

;WITH DiceRolls AS
(
SELECT
d1.value AS Die1
,d2.value AS Die2
,d1.value + d2.value AS DiceSum
FROM GENERATE_SERIES(1, 6) AS d1
CROSS JOIN GENERATE_SERIES(1, 6) AS d2
)
SELECT
  COUNT(*) AS TotalOutcomes
,AVG(CASE WHEN DiceSum = 7 THEN 1.0 ELSE 0.0 END) AS ProbabilitySum7
,AVG(CASE WHEN DiceSum > 9 THEN 1.0 ELSE 0.0 END) AS ProbabilitySumGreaterThan9
,AVG(CASE WHEN Die1 = 6 OR Die2 = 6 THEN 1.0 ELSE 0.0 END) AS ProbabilityAtLeastOneSix
,AVG(CASE WHEN Die1 % 2 = 0 AND Die2 % 2 = 0 THEN 1.0 ELSE 0.0 END) AS ProbabilityBothEven
,AVG(CASE WHEN DiceSum = 7 OR Die1 = 6 OR Die2 = 6 THEN 1.0 ELSE 0.0 END) AS ProbabilitySum7OrAtLeastOneSix

FROM DiceRolls;

-- complement rule

DECLARE @ProbabilityOfSix float = 1.0 / 6.0;
DECLARE @NumberOfDice int = 2;

SELECT
    1.0 - POWER( 1.0 - @ProbabilityOfSix, @NumberOfDice) AS ProbabilityAtLeastOneSix;

-- conditional probability


;WITH DiceRolls AS
(SELECT
 d1.value AS Die1
,d2.value AS Die2
,d1.value + d2.value AS DiceSum
FROM GENERATE_SERIES(1, 6) AS d1
CROSS JOIN GENERATE_SERIES(1, 6) AS d2
)
SELECT
COUNT(*) AS TotalPossibleOutcomes
,SUM(CASE WHEN DiceSum = 7 THEN 1 ELSE 0 END) AS MatchingOutcomes
,1.0 * SUM(CASE WHEN DiceSum = 7 THEN 1 ELSE 0 END) / NULLIF(COUNT(*), 0) AS ConditionalProbability

FROM DiceRolls
WHERE Die1 = 4;