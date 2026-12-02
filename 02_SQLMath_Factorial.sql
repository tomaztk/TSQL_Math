USE SQLMAth;
GO

WITH Factorial AS
(
    SELECT
        0 AS n,
        CAST(1 AS decimal(38,0)) AS factorial

    UNION ALL

    SELECT
        n + 1,
        factorial * (n + 1)
    FROM Factorial
    WHERE n < 20
)
SELECT
    n,
    factorial
FROM Factorial
ORDER BY n
OPTION (MAXRECURSION 40);



CREATE OR ALTER PROCEDURE dbo.GenerateFactorial
    @MaxN tinyint
AS
BEGIN
    SET NOCOUNT ON;

    -- Validate input
    IF @MaxN IS NULL
        THROW 50001, 'The factorial position cannot be NULL.', 1;

    IF @MaxN < 0
        THROW 50002, 'The factorial position cannot be negative.', 1;

    IF @MaxN > 34
        THROW 50003, 'The factorial position cannot be greater than 34.', 1;

    ;WITH Factorial AS
    (
        SELECT
            0 AS n,
            CAST(1 AS decimal(38,0)) AS factorial

        UNION ALL

        SELECT
            n + 1,
            factorial * (n + 1)
        FROM Factorial
        WHERE n < @MaxN
    )
    SELECT
        n,
        factorial
    FROM Factorial
    ORDER BY n
    OPTION (MAXRECURSION 35);
END;
GO


-- run procedure
EXEC dbo.GenerateFactorial @MaxN = 33
GO