USE [SQLMath];
GO


DECLARE @PriorProbability float = 0.02;
DECLARE @Sensitivity float = 0.95;
DECLARE @FalsePositiveRate float = 0.05;
DECLARE @EvidenceProbability float;

-- Calculate the probability of a positive test result
SET @EvidenceProbability =
    @Sensitivity * @PriorProbability + @FalsePositiveRate * (1.0 - @PriorProbability);

-- Apply Bayes' theorem
SELECT
 @PriorProbability AS PriorProbability
,@Sensitivity AS Sensitivity
,@FalsePositiveRate AS FalsePositiveRate
,@EvidenceProbability AS EvidenceProbability
,@Sensitivity * @PriorProbability  / NULLIF(@EvidenceProbability, 0) AS PosteriorProbability;


--- as procedure:

CREATE OR ALTER PROCEDURE dbo.CalculateBayesianProbability
    @PriorProbability float
    ,@Sensitivity float
    ,@FalsePositiveRate float
AS
BEGIN
 

IF @PriorProbability IS NULL OR @Sensitivity IS NULL OR @FalsePositiveRate IS NULL
THROW 50001, 'All probabilities must be provided.', 1 ;
IF @PriorProbability < 0 OR @PriorProbability > 1 THROW 50002, 'Prior probability must be between 0 and 1.', 1;
IF @Sensitivity < 0 OR @Sensitivity > 1 THROW 50003, 'Sensitivity must be between 0 and 1.', 1;
IF @FalsePositiveRate < 0 OR @FalsePositiveRate > 1 THROW 50004, 'False positive rate must be between 0 and 1.', 1;

DECLARE @EvidenceProbability float;
SET @EvidenceProbability =  @Sensitivity * @PriorProbability + @FalsePositiveRate * (1.0 - @PriorProbability);

SELECT
    @PriorProbability AS PriorProbability
,@Sensitivity AS Sensitivity
,@FalsePositiveRate AS FalsePositiveRate
,@EvidenceProbability AS EvidenceProbability

,CASE WHEN @EvidenceProbability = 0 THEN NULL ELSE @Sensitivity * @PriorProbability / @EvidenceProbability
END AS PosteriorProbability;
END;


-- run the procedure
EXEC dbo.CalculateBayesianProbability
     @PriorProbability = 0.02
    ,@Sensitivity = 0.95
    ,@FalsePositiveRate = 0.05;



--- multiple pieces of information

DECLARE @PriorProbability float = 0.02;
DECLARE @Sensitivity float = 0.95;
DECLARE @FalsePositiveRate float = 0.05;
DECLARE @PosteriorProbability float;
DECLARE @EvidenceProbability float;

DECLARE @TestNumber int = 1;

WHILE @TestNumber <= 2
BEGIN
SET @EvidenceProbability = @Sensitivity * @PriorProbability+ @FalsePositiveRate * (1.0 - @PriorProbability);
SET @PosteriorProbability = @Sensitivity * @PriorProbability / NULLIF(@EvidenceProbability, 0);

SELECT
        @TestNumber AS TestNumber
    ,@PriorProbability AS PriorProbability
    ,@EvidenceProbability AS EvidenceProbability
    ,@PosteriorProbability AS PosteriorProbability;

SET @PriorProbability = @PosteriorProbability;
SET @TestNumber += 1;
END;