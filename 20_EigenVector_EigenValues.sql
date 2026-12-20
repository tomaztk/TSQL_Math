USE SQLMath;
GO


DECLARE @X float = 1.0;
DECLARE @Y float = 0.0;
DECLARE @AX float;
DECLARE @AY float;
DECLARE @Magnitude float;
DECLARE @PreviousX float;
DECLARE @PreviousY float;
DECLARE @Tolerance float = 0.000000001;
DECLARE @MaxIterations int = 1000;
DECLARE @Iteration int = 0;
DECLARE @Converged bit = 0;

WHILE @Iteration < @MaxIterations
BEGIN
    SET @AX = 2.0 * @X + 1.0 * @Y;
    SET @AY = 1.0 * @X + 2.0 * @Y;

    SET @Magnitude = SQRT(@AX * @AX + @AY * @AY);

    IF @Magnitude = 0
        BREAK;

    -- Normalize the vector
    SET @PreviousX = @X;
    SET @PreviousY = @Y;
    SET @X = @AX / @Magnitude;
    SET @Y = @AY / @Magnitude;
    SET @Iteration += 1;

    IF SQRT(
        (@X - @PreviousX) * (@X - @PreviousX)
        + (@Y - @PreviousY) * (@Y - @PreviousY)
    ) < @Tolerance
    BEGIN
        SET @Converged = 1;
        BREAK;
    END;
END;

-- Calculate the eigenvalue using the Rayleigh quotient
SET @AX = 2.0 * @X + @Y;
SET @AY = @X + 2.0 * @Y;

DECLARE @Eigenvalue float =
    @X * @AX + @Y * @AY;

SELECT
    @Eigenvalue AS DominantEigenvalue
   ,@X AS EigenvectorX
   ,@Y AS EigenvectorY
   ,@Iteration AS Iterations
   ,@Converged AS Converged;