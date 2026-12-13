USE SQLMath;
GO

-- vectors addition

DROP TABLE IF EXISTS #VectorA;
DROP TABLE IF EXISTS #VectorB;

CREATE TABLE #VectorA
(
    Position int PRIMARY KEY,
    Value decimal(18,4)
);

CREATE TABLE #VectorB
(
    Position int PRIMARY KEY,
    Value decimal(18,4)
);

INSERT INTO #VectorA VALUES
(1, 2),
(2, 3),
(3, 4);

INSERT INTO #VectorB VALUES
(1, 4),
(2, 5),
(3, 6);

-- Now we can add the vectors by matching their positions.
SELECT
    A.Position,
    A.Value AS ValueA,
    B.Value AS ValueB,
    A.Value + B.Value AS Result
FROM #VectorA AS A
INNER JOIN #VectorB AS B
    ON A.Position = B.Position
ORDER BY A.Position;


--- rewritten:

DROP TABLE IF EXISTS #Vectors;

CREATE TABLE #Vectors
(
    Name char(1) PRIMARY KEY,
    Vec  vector(3) NOT NULL
);

INSERT INTO #Vectors (Name, Vec) VALUES
('A', '[2, 3, 4]'),
('B', '[4, 5, 6]');

DECLARE @A vector(3) = (SELECT Vec FROM #Vectors WHERE Name = 'A');
DECLARE @B vector(3) = (SELECT Vec FROM #Vectors WHERE Name = 'B');

-- Position-by-position breakdown (like the original query)
SELECT
    CAST(A.[key] AS int) + 1         AS Position,   -- JSON keys are 0-based
    CAST(A.value AS float)           AS ValueA,
    CAST(B.value AS float)           AS ValueB,
    CAST(A.value AS float)
      + CAST(B.value AS float)       AS Result
FROM OPENJSON(CAST(@A AS nvarchar(max))) AS A
INNER JOIN OPENJSON(CAST(@B AS nvarchar(max))) AS B
    ON A.[key] = B.[key]
ORDER BY Position;

-- The sum as a single vector(3): [6, 8, 10]
SELECT CAST(
           JSON_ARRAYAGG(CAST(A.value AS float) + CAST(B.value AS float)
                         ORDER BY CAST(A.[key] AS int))
       AS vector(3)) AS VectorSum
FROM OPENJSON(CAST(@A AS nvarchar(max))) AS A
INNER JOIN OPENJSON(CAST(@B AS nvarchar(max))) AS B

    ON A.[key] = B.[key];


    -- scalar
DROP TABLE IF EXISTS #VectorA;

CREATE TABLE #VectorA
(
Position int PRIMARY KEY,
Value decimal(18,4)
);

INSERT INTO #VectorA VALUES
(1, 2),
(2, 3),
(3, 4);

DECLARE @Scalar decimal(18,4) = 3;

SELECT
    Position,
    Value,
    Value * @Scalar AS Result
FROM #VectorA
ORDER BY Position;



---- Vector DOT PRoduct

DROP TABLE IF EXISTS #VectorA;
DROP TABLE IF EXISTS #VectorB;

CREATE TABLE #VectorA
(
    Position int PRIMARY KEY,
    Value decimal(18,4)
);

CREATE TABLE #VectorB
(
    Position int PRIMARY KEY,
    Value decimal(18,4)
);

INSERT INTO #VectorA VALUES
(1, 2),
(2, 3),
(3, 4);

INSERT INTO #VectorB VALUES
(1, 4),
(2, 5),
(3, 6);

SELECT
    SUM(A.Value * B.Value) AS DotProduct
FROM #VectorA AS A
INNER JOIN #VectorB AS B
    ON A.Position = B.Position;


-- Vector magnitude:

DROP TABLE IF EXISTS #VectorA;
CREATE TABLE #VectorA (Position int PRIMARY KEY, Value decimal(18,4) );
INSERT INTO #VectorA VALUES (1, 2),(2, 3), (3, 4);

SELECT
    SQRT(SUM(Value * Value)) AS VectorMagnitude
FROM #VectorA;



-- Linear Transformation

DROP TABLE IF EXISTS #Transformation;
DROP TABLE IF EXISTS #InputVector;

CREATE TABLE #Transformation (
RowNumber int
,ColumnNumber int
,MatrixValue decimal(18,4) );

CREATE TABLE #InputVector ( Position int, Value decimal(18,4) );
INSERT INTO #Transformation VALUES (1, 1, 2), (1, 2, 0), (2, 1, 0), (2, 2, 3);
INSERT INTO #InputVector VALUES (1, 4), (2, 5);

SELECT
    M.RowNumber,
    SUM(M.MatrixValue * V.Value) AS Result
FROM #Transformation AS M
INNER JOIN #InputVector AS V
    ON M.ColumnNumber = V.Position
GROUP BY M.RowNumber
ORDER BY M.RowNumber;