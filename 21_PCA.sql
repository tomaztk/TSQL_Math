DROP TABLE IF EXISTS #Data;

CREATE TABLE #Data
(
ObservationID int,
X float,
Y float,
Z float
);

INSERT INTO #Data VALUES
(1, 2, 1, 3),
(2, 3, 2, 4),
(3, 4, 3, 5),
(4, 5, 4, 6),
(5, 6, 5, 7),
(6, 7, 6, 8);

SELECT *
FROM #Data;

-- center the data
DROP TABLE IF EXISTS #CenteredData;

SELECT
    ObservationID,
    X - AVG(X) OVER () AS X,
    Y - AVG(Y) OVER () AS Y,
    Z - AVG(Z) OVER () AS Z
INTO #CenteredData
FROM #Data;


-- calculate the co-variate matrix
SELECT
    AVG(X * X) * COUNT(*) / (COUNT(*) - 1) AS Cov_XX,
    AVG(X * Y) * COUNT(*) / (COUNT(*) - 1) AS Cov_XY,
    AVG(X * Z) * COUNT(*) / (COUNT(*) - 1) AS Cov_XZ,

    AVG(Y * X) * COUNT(*) / (COUNT(*) - 1) AS Cov_YX,
    AVG(Y * Y) * COUNT(*) / (COUNT(*) - 1) AS Cov_YY,
    AVG(Y * Z) * COUNT(*) / (COUNT(*) - 1) AS Cov_YZ,

    AVG(Z * X) * COUNT(*) / (COUNT(*) - 1) AS Cov_ZX,
    AVG(Z * Y) * COUNT(*) / (COUNT(*) - 1) AS Cov_ZY,
    AVG(Z * Z) * COUNT(*) / (COUNT(*) - 1) AS Cov_ZZ
FROM #CenteredData;


---covariance matrix calculation
DECLARE @X float = 1.0;
DECLARE @Y float = 1.0;
DECLARE @Z float = 1.0;

DECLARE @NewX float;
DECLARE @NewY float;
DECLARE @NewZ float;

DECLARE @AX float;
DECLARE @AY float;
DECLARE @AZ float;

DECLARE @Norm float;
DECLARE @Difference float = 1.0;
DECLARE @Tolerance float = 0.000000001;
DECLARE @Iteration int = 0;
DECLARE @MaxIterations int = 1000;

WHILE @Difference > @Tolerance
  AND @Iteration < @MaxIterations
BEGIN
    -- Multiply the covariance matrix by the current vector
    SET @AX = 3.5 * @X + 3.5 * @Y + 3.5 * @Z;
    SET @AY = 3.5 * @X + 3.5 * @Y + 3.5 * @Z;
    SET @AZ = 3.5 * @X + 3.5 * @Y + 3.5 * @Z;

    -- Normalize the resulting vector
    SET @Norm = SQRT(
          @AX * @AX
        + @AY * @AY
        + @AZ * @AZ
    );

    SET @NewX = @AX / @Norm;
    SET @NewY = @AY / @Norm;
    SET @NewZ = @AZ / @Norm;

    SET @Difference =
        SQRT(
              POWER(@NewX - @X, 2)
            + POWER(@NewY - @Y, 2)
            + POWER(@NewZ - @Z, 2)
        );

    SET @X = @NewX;
    SET @Y = @NewY;
    SET @Z = @NewZ;

    SET @Iteration += 1;
END;

-- Calculate the dominant eigenvalue using the Rayleigh quotient
SET @AX = 3.5 * @X + 3.5 * @Y + 3.5 * @Z;
SET @AY = 3.5 * @X + 3.5 * @Y + 3.5 * @Z;
SET @AZ = 3.5 * @X + 3.5 * @Y + 3.5 * @Z;

SELECT
    @Iteration AS Iterations,
    @X AS PrincipalDirectionX,
    @Y AS PrincipalDirectionY,
    @Z AS PrincipalDirectionZ,
    @X * @AX + @Y * @AY + @Z * @AZ AS Eigenvalue;


-- Data projection

DECLARE @PC1_X float = 0.577350269;
DECLARE @PC1_Y float = 0.577350269;
DECLARE @PC1_Z float = 0.577350269;

SELECT
    ObservationID,
    X,
    Y,
    Z,
    X * @PC1_X
        + Y * @PC1_Y
        + Z * @PC1_Z AS PrincipalComponent1
FROM #CenteredData
ORDER BY ObservationID;