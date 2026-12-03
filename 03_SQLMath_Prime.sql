USE SQLMAth;
GO


DECLARE  @N INT = 100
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




-- possible solutions
-- and benchmark comparison

SET STATISTICS IO ON;
SET STATISTICS TIME ON;

DECLARE @max int = 1000;
SELECT n.value AS number
FROM GENERATE_SERIES(2, @max, 1) AS n
WHERE NOT EXISTS (
    SELECT 1
    FROM GENERATE_SERIES(2, CAST(SQRT(@max) AS int), 1) AS d
    WHERE d.value * d.value <= n.value
      AND n.value % d.value = 0
)
ORDER BY n.value;
SET STATISTICS IO Off;
SET STATISTICS TIME off;


SET STATISTICS IO ON;
SET STATISTICS TIME ON;

DECLARE  @N INT = 1000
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
ORDER BY number ASC;

SET STATISTICS IO Off;
SET STATISTICS TIME off;