USE SQLMath;
GO

DROP TABLE IF EXISTS #MatrixA;
DROP TABLE IF EXISTS #MatrixB;

CREATE TABLE #MatrixA
(
    RowNumber int,
    ColumnNumber int,
    MatrixValue decimal(18, 4)
);

CREATE TABLE #MatrixB
(
    RowNumber int,
    ColumnNumber int,
    MatrixValue decimal(18, 4)
);

INSERT INTO #MatrixA
    (RowNumber, ColumnNumber, MatrixValue)
VALUES
    (1, 1, 1), (1, 2, 2), (1, 3, 3),
    (2, 1, 4), (2, 2, 5), (2, 3, 6);

INSERT INTO #MatrixB
    (RowNumber, ColumnNumber, MatrixValue)
VALUES
    (1, 1, 7),  (1, 2, 8),
    (2, 1, 9),  (2, 2, 10),
    (3, 1, 11), (3, 2, 12);



SELECT
     A.RowNumber
    ,B.ColumnNumber
    ,SUM(A.MatrixValue * B.MatrixValue) AS MatrixValue
FROM #MatrixA AS A
INNER JOIN #MatrixB AS B
    ON A.ColumnNumber = B.RowNumber
GROUP BY A.RowNumber, B.ColumnNumber
ORDER BY A.RowNumber,B.ColumnNumber;


-- calculating determinant of a matrix using PRODUCT()
-- det of an upper/lower triangular (or diagonal) matrix, e.g. after LU decomposition
SELECT
      PRODUCT(CASE WHEN RowNumber = ColumnNumber     THEN MatrixValue END)
     - PRODUCT(CASE WHEN RowNumber + ColumnNumber = 3 THEN MatrixValue END) AS Determinant
   
FROM (SELECT
    A.RowNumber AS Rownumber
    ,B.ColumnNumber as columnnumber
      ,SUM(A.MatrixValue * B.MatrixValue) AS MatrixValue
FROM #MatrixA AS A
INNER JOIN #MatrixB AS B
    ON A.ColumnNumber = B.RowNumber
GROUP BY A.RowNumber, B.ColumnNumber ) as s





-- same calculatioin but using vector datatype
WITH ARows AS (
    SELECT RowNumber
    ,CAST('[' + STRING_AGG(CAST(MatrixValue AS varchar(40)), ',') 
    WITHIN GROUP (ORDER BY ColumnNumber) + ']' AS VECTOR(3)) AS v
    FROM #MatrixA
    GROUP BY RowNumber
), BCols AS (
    SELECT ColumnNumber
    ,CAST('[' + STRING_AGG(CAST(MatrixValue AS varchar(40)), ',')
    WITHIN GROUP (ORDER BY RowNumber) + ']' AS VECTOR(3)) AS v
    FROM #MatrixB
    GROUP BY ColumnNumber
)
SELECT a.RowNumber, b.ColumnNumber,
       -VECTOR_DISTANCE('dot', a.v, b.v) AS MatrixValue
FROM ARows a CROSS JOIN BCols b
ORDER BY a.RowNumber, b.ColumnNumber;


---------------------------------
--- Going Rouge with data type :D
---------------------------------


CREATE TYPE dbo.Matrix AS TABLE
(
    RowNumber    int            NOT NULL CHECK (RowNumber    >= 1),
    ColumnNumber int            NOT NULL CHECK (ColumnNumber >= 1),
    MatrixValue  decimal(18, 4) NOT NULL,
    PRIMARY KEY (RowNumber, ColumnNumber)
);
GO


CREATE OR ALTER FUNCTION dbo.MatrixShape (@M dbo.Matrix READONLY)
RETURNS TABLE
AS
RETURN
    SELECT
        NumRows    = MAX(RowNumber),
        NumColumns = MAX(ColumnNumber),
        IsComplete = CASE WHEN COUNT_BIG(*) = CONVERT(bigint, MAX(RowNumber)) * MAX(ColumnNumber)
                          THEN CAST(1 AS bit) ELSE CAST(0 AS bit) END
    FROM @M;
GO


CREATE OR ALTER PROCEDURE dbo.MatrixMultiply
    @A dbo.Matrix READONLY,
    @B dbo.Matrix READONLY
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @RowsA int, @ColsA int, @CompleteA bit,
            @RowsB int, @ColsB int, @CompleteB bit,
            @Msg nvarchar(2048);

    SELECT @RowsA = NumRows, @ColsA = NumColumns, @CompleteA = IsComplete FROM dbo.MatrixShape(@A);
    SELECT @RowsB = NumRows, @ColsB = NumColumns, @CompleteB = IsComplete FROM dbo.MatrixShape(@B);

    IF @CompleteA = 0
        THROW 50002, N'Matrix A is empty or has missing elements.', 1;

    IF @CompleteB = 0
        THROW 50003, N'Matrix B is empty or has missing elements.', 1;

    IF @ColsA <> @RowsB
    BEGIN
        SET @Msg = CONCAT(N'Cannot multiply a ', @RowsA, N'x', @ColsA,
                          N' matrix by a ', @RowsB, N'x', @ColsB,
                          N' matrix: columns of A must equal rows of B.');
        THROW 50001, @Msg, 1;
    END;

    SELECT
        A.RowNumber,
        B.ColumnNumber,
        SUM(A.MatrixValue * B.MatrixValue) AS MatrixValue
    FROM @A AS A
    INNER JOIN @B AS B
        ON A.ColumnNumber = B.RowNumber
    GROUP BY A.RowNumber, B.ColumnNumber
    ORDER BY A.RowNumber, B.ColumnNumber;
END;
GO

-- all together

DECLARE @A dbo.Matrix, @B dbo.Matrix, @C dbo.Matrix;

INSERT INTO @A VALUES (1,1,1), (1,2,2), (1,3,3),
                      (2,1,4), (2,2,5), (2,3,6);

INSERT INTO @B VALUES (1,1,7),  (1,2,8),
                      (2,1,9),  (2,2,10),
                      (3,1,11), (3,2,12);

INSERT INTO @C
EXEC dbo.MatrixMultiply @A, @B;  
SELECT * FROM @C;             