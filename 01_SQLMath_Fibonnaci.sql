USE SQLMAth;
GO


WITH Fibonacci AS
(
    SELECT
        0 AS n
        , CAST(0 AS decimal(38,0)) AS cur_val
        , CAST(1 AS decimal(38,0)) AS next_val

    UNION ALL

    SELECT
         n + 1
        ,next_val
        ,cur_val + next_val
    FROM Fibonacci
    WHERE n < 110
)
SELECT
    n
    ,cur_val AS fibonacci
FROM Fibonacci
ORDER BY n
OPTION (MAXRECURSION 150);


-- Procedure

CREATE OR ALTER PROCEDURE dbo.GenerateFibonacci
    @MaxN int
AS
BEGIN
    SET NOCOUNT ON;

    -- Validate input
    IF @MaxN IS NULL
        THROW 50001, 'The Fibonacci position cannot be NULL.', 1;

    IF @MaxN < 0
        THROW 50002, 'The Fibonacci position cannot be negative.', 1;

    IF @MaxN > 150
        THROW 50003, 'The Fibonacci position cannot be greater than 150.', 1;

    ;WITH Fibonacci AS
    (
        SELECT
            0 AS n,
            CAST(0 AS decimal(38,0)) AS cur_val,
            CAST(1 AS decimal(38,0)) AS next_val

        UNION ALL

        SELECT
            n + 1,
            next_val,
            cur_val + next_val
        FROM Fibonacci
        WHERE n < @MaxN
    )
    SELECT
        n,
        cur_val AS fibonacci
    FROM Fibonacci
    ORDER BY n
    OPTION (MAXRECURSION 150);
END;
GO

-- run procedure
EXEC dbo.GenerateFibonacci @MaxN = 150;