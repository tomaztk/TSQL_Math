USE SQLMAth;
GO

DECLARE @N int = 60;

;WITH PrimeFactors AS
(
    SELECT
        @N AS remaining,
        CAST(NULL AS int) AS factor

    UNION ALL

    SELECT
        remaining / p.factor,
        p.factor
    FROM PrimeFactors AS pf
    CROSS APPLY
    (
        SELECT TOP (1)
            d.value AS factor
        FROM GENERATE_SERIES(2, pf.remaining) AS d
        WHERE pf.remaining % d.value = 0
          AND NOT EXISTS
          (
              SELECT 1
              FROM GENERATE_SERIES(2, FLOOR(SQRT(d.value))) AS x
              WHERE d.value % x.value = 0
          )
        ORDER BY d.value
    ) AS p
    WHERE pf.remaining > 1
)
SELECT
    factor
FROM PrimeFactors
WHERE factor IS NOT NULL
ORDER BY factor
OPTION (MAXRECURSION 100);

---- testing
-- but not all numbers are primes

DECLARE @N as INT = 60;

SELECT
    d.value AS factor
FROM GENERATE_SERIES(2, @N) AS d
WHERE @N % d.value = 0;

-- just getting primes
-- but the number 2 appears twp times and onlz shows 1x
DECLARE @N int = 60;

SELECT
    p.value AS prime_factor
FROM GENERATE_SERIES(2, @N, 1) AS p
WHERE @N % p.value = 0
  AND NOT EXISTS
  (
      SELECT 1
      FROM GENERATE_SERIES(2, CAST(FLOOR(SQRT(p.value)) AS int), 1) AS d
      WHERE p.value % d.value = 0
  )
ORDER BY p.value;

-- solved solution


DECLARE @N int = 60;

WITH PrimeFactors AS
(
    SELECT
        @N                AS remaining,
        CAST(NULL AS int) AS factor

    UNION ALL

    SELECT
        pf.remaining / p.factor,
        p.factor
    FROM PrimeFactors AS pf
    CROSS APPLY
    (
        SELECT d.value AS factor
        FROM GENERATE_SERIES(2, pf.remaining, 1) AS d
        WHERE pf.remaining % d.value = 0
          AND NOT EXISTS
          (
              SELECT 1
              FROM GENERATE_SERIES(2, d.value - 1, 1) AS e
              WHERE pf.remaining % e.value = 0
          )
    ) AS p
    WHERE pf.remaining > 1
)
SELECT factor
FROM PrimeFactors
WHERE factor IS NOT NULL
ORDER BY factor
OPTION (MAXRECURSION 100);


---
-- run examples of 11, 88, 45, 89, 119, 4563
/*
DECLARE @N int = 4563; -- 3x3x3x13x13  = 4563

WITH PrimeFactors AS
(
    SELECT
        @N                AS remaining,
        CAST(NULL AS int) AS factor

    UNION ALL

    SELECT
        pf.remaining / p.factor,
        p.factor
    FROM PrimeFactors AS pf
    CROSS APPLY
    (
        SELECT d.value AS factor
        FROM GENERATE_SERIES(2, pf.remaining, 1) AS d
        WHERE pf.remaining % d.value = 0
          AND NOT EXISTS
          (
              SELECT 1
              FROM GENERATE_SERIES(2, d.value - 1, 1) AS e
              WHERE pf.remaining % e.value = 0
          )
    ) AS p
    WHERE pf.remaining > 1
)
SELECT factor
FROM PrimeFactors
WHERE factor IS NOT NULL
ORDER BY factor
OPTION (MAXRECURSION 100);
*/