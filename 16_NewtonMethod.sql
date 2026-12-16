DECLARE @X float = 1.0;    
DECLARE @PreviousX float;
DECLARE @Tolerance float = 0.000000001;
DECLARE @MaxIterations int = 100;
DECLARE @Iteration int = 0;
DECLARE @FX float;
DECLARE @Derivative float;

WHILE @Iteration < @MaxIterations
BEGIN
SET @FX = @X * @X - 2.0;
SET @Derivative = 2.0 * @X;
IF ABS(@Derivative) < 0.000000000001
    BREAK;

SET @PreviousX = @X;

-- Newton-Raphson formula
SET @X = @X - @FX / @Derivative;
SET @Iteration += 1;

IF ABS(@X - @PreviousX) < @Tolerance
    BREAK;
END;

SELECT
    @X AS Approximation
,@Iteration AS Iterations
,@X * @X - 2.0 AS RemainingError;



-----------------
-- Example 2
-----------------
DECLARE @X float = 0.0;
DECLARE @Tolerance float = 0.000000001;
DECLARE @MaxIterations int = 100;
DECLARE @Iteration int = 0;
DECLARE @FX float;
DECLARE @Derivative float;

WHILE @Iteration < @MaxIterations
BEGIN
SET @FX = @X * @X * @X - 5.0 * @X + 1.0;
SET @Derivative = 3.0 * @X * @X - 5.0;

IF ABS(@Derivative) < 0.000000000001
    BREAK;

DECLARE @PreviousX float = @X;
SET @X = @X - @FX / @Derivative;
SET @Iteration += 1;

IF ABS(@FX) < @Tolerance OR ABS(@X - @PreviousX) < @Tolerance
    BREAK;
END;

SELECT
    @X AS Approximation
,@Iteration AS Iterations
,@X * @X * @X - 5.0 * @X + 1.0 AS RemainingError;

