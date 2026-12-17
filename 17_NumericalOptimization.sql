USE SQLMath;
GO

DECLARE @X float = 10.0;
DECLARE @LearningRate float = 0.1;
DECLARE @Tolerance float = 0.000000001;
DECLARE @MaxIterations int = 1000;

DECLARE @Gradient float;
DECLARE @PreviousX float;
DECLARE @Iteration int = 0;
DECLARE @Converged bit = 0;

WHILE @Iteration < @MaxIterations
BEGIN
    -- Derivative of f(x) = x^2 - 4x + 7
    SET @Gradient = 2.0 * @X - 4.0;

    SET @PreviousX = @X;

    -- Gradient descent update
    SET @X = @X - @LearningRate * @Gradient;

    SET @Iteration += 1;

    IF ABS(@X - @PreviousX) < @Tolerance
    BEGIN
        SET @Converged = 1;
        BREAK;
    END;
END;

SELECT
    @X AS MinimumX
    ,@X * @X - 4.0 * @X + 7.0 AS MinimumValue
    ,@Iteration AS Iterations
    ,@Converged AS Converged;



-- harder formula
DECLARE @X float = 10.0;
DECLARE @Y float = -5.0;
DECLARE @LearningRate float = 0.1;
DECLARE @Tolerance float = 0.000000001;
DECLARE @MaxIterations int = 1000;
DECLARE @GradientX float;
DECLARE @GradientY float;
DECLARE @PreviousX float;
DECLARE @PreviousY float;
DECLARE @Iteration int = 0;
DECLARE @Converged bit = 0;

WHILE @Iteration < @MaxIterations
BEGIN
-- Partial derivatives
SET @GradientX = 2.0 * (@X - 3.0);
SET @GradientY = 2.0 * (@Y - 5.0);

SET @PreviousX = @X;
SET @PreviousY = @Y;

-- Update both variables
SET @X = @X - @LearningRate * @GradientX;
SET @Y = @Y - @LearningRate * @GradientY;

SET @Iteration += 1;

IF ABS(@X - @PreviousX) < @Tolerance
    AND ABS(@Y - @PreviousY) < @Tolerance
BEGIN
    SET @Converged = 1;
    BREAK;
END;
END;

SELECT
     @X AS MinimumX
    ,@Y AS MinimumY
    ,(@X - 3.0) * (@X - 3.0) + (@Y - 5.0) * (@Y - 5.0) AS MinimumValue
    ,@Iteration AS Iterations
    ,@Converged AS Converged;