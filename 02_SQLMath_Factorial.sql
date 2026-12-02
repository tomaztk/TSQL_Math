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


-- ####################################################
-- USING PRODUCT() / will work only in SQL Server 2025
-- ####################################################

DECLARE @N int = 10;

SELECT
    @N AS n
    ,PRODUCT(CAST(value AS decimal(38,0))) AS factorial
FROM GENERATE_SERIES(1, @N);



-- added just to show all calculations
DECLARE @N int = 20;
SELECT
    n.value AS n,
    PRODUCT(CAST(f.value AS decimal(38,0))) AS factorial
FROM GENERATE_SERIES(1, @N) AS n
JOIN GENERATE_SERIES(1, @N) AS f
    ON f.value <= n.value
GROUP BY n.value
ORDER BY n.value;






CREATE OR ALTER PROCEDURE dbo.GenerateFactorial_P
    @MaxN int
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


SELECT
    n.value AS n,
    PRODUCT(CAST(f.value AS decimal(38,0))) AS factorial
FROM GENERATE_SERIES(1, @MaxN) AS n
JOIN GENERATE_SERIES(1, @MaxN) AS f
    ON f.value <= n.value
GROUP BY n.value
ORDER BY n.value;


END;
GO


-- run procedure
EXEC dbo.GenerateFactorial_P @MaxN = 33
GO


-- ####################################################
--         Benchmark test
-- ####################################################

SET STATISTICS TIME ON;
SET STATISTICS IO ON;

-- run procedure 1
EXEC dbo.GenerateFactorial @MaxN = 33
GO

SET STATISTICS TIME Off;
SET STATISTICS IO OFF;

SET STATISTICS TIME ON;
SET STATISTICS IO ON;

-- run procedure 2
EXEC dbo.GenerateFactorial_P @MaxN = 33
GO

SET STATISTICS TIME Off;
SET STATISTICS IO Off;