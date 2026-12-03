USE SQLMAth;
GO


declare  @N int = 100
SELECT
    n.value AS number
    FROM GENERATE_SERIES(2,  @N) AS n
    LEFT JOIN GENERATE_SERIES(2,  @N) AS d
        ON 
            d.value <= FLOOR(SQRT(n.value))
        AND n.value % d.value = 0
GROUP BY 
    n.value
HAVING COUNT(d.value) = 0
ORDER BY number ASC



CREATE OR ALTER PROCEDURE dbo.GeneratePrimes
    @N int
AS
BEGIN
    SET NOCOUNT ON;

    IF @N IS NULL
        THROW 50001, 'The upper limit cannot be NULL.', 1;

    IF @N < 2
        THROW 50002, 'The upper limit must be at least 2.', 1;

    SELECT
            n.value AS number
        FROM GENERATE_SERIES(2,  @N) AS n
        LEFT JOIN GENERATE_SERIES(2,  @N) AS d
            ON d.value <= FLOOR(SQRT(n.value))
            AND n.value % d.value = 0
        GROUP BY n.value
    HAVING COUNT(d.value) = 0
ORDER BY number ASC;
END;
GO

-- usage
EXEC dbo.GeneratePrimes @N = 100;




