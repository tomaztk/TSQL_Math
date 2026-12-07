USE [SQLMath];
GO

-- random walk :-) with number of steps and positions

DECLARE @NumberOfSteps int = 20;

;WITH RandomSteps AS
(
    SELECT
    value AS StepNumber
    ,CASE WHEN RAND(CHECKSUM(NEWID())) < 0.5 THEN -1 ELSE 1 END AS Movement
    FROM GENERATE_SERIES(1, @NumberOfSteps)
),
RandomWalk AS
(
    SELECT
    StepNumber
    ,Movement
    ,SUM(Movement) OVER (ORDER BY StepNumber ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS Position
    FROM RandomSteps
)
SELECT
 0 AS StepNumber
,0 AS Movement
,0 AS Position

UNION ALL

SELECT
    StepNumber
    ,Movement
    ,Position
FROM RandomWalk
ORDER BY StepNumber;


-------------------------
---- with temp table
-------------------------


DECLARE @NumberOfSteps int = 50;

DROP TABLE IF EXISTS #Walk;

CREATE TABLE #Walk
(
 StepNumber int
,Direction varchar(5)
,X int
,Y int
);

-- Starting position
INSERT INTO #Walk VALUES (0, 'START', 0, 0);

;WITH RandomMoves AS
(
    SELECT
     s.value AS StepNumber
    ,m.Move
    FROM GENERATE_SERIES(1, @NumberOfSteps) AS s
    CROSS APPLY
    ( 
       SELECT CAST(FLOOR(RAND(CHECKSUM(NEWID())) * 4) AS int) + 1 AS Move
    ) AS m
),
Movements AS
(
    SELECT
    StepNumber
    ,CASE Move
        WHEN 1 THEN 'UP'
        WHEN 2 THEN 'DOWN'
        WHEN 3 THEN 'LEFT'
        WHEN 4 THEN 'RIGHT'
    END AS Direction,
    CASE Move
        WHEN 3 THEN -1
        WHEN 4 THEN  1
        ELSE 0
    END AS DX,
    CASE Move
        WHEN 1 THEN  1
        WHEN 2 THEN -1
        ELSE 0
    END AS DY
    FROM RandomMoves
),
RandomWalk AS
(
   SELECT
     StepNumber
    ,Direction
    ,SUM(DX) OVER (ORDER BY StepNumber ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS X
    ,SUM(DY) OVER (ORDER BY StepNumber ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS Y
    FROM Movements
)
INSERT INTO #Walk
(
    StepNumber
    ,Direction
    ,X
    ,Y
)
SELECT
    StepNumber
    ,Direction
    ,X
    ,Y
FROM RandomWalk;

-- Show the path
SELECT
    StepNumber
    ,Direction
    ,X
    ,Y
FROM #Walk
ORDER BY StepNumber;


---------------------
--- version 2 with visible path
---------------------



DECLARE @MinX int;
DECLARE @MaxX int;
DECLARE @MinY int;
DECLARE @MaxY int;
DECLARE @Columns nvarchar(max);
DECLARE @SQL nvarchar(max);

-- Find the boundaries of the walk
SELECT
    @MinX = MIN(X),
    @MaxX = MAX(X),
    @MinY = MIN(Y),
    @MaxY = MAX(Y)
FROM #Walk;

-- Create one column for every X coordinate
SELECT
    @Columns = STRING_AGG
    (
        CAST(
            'MAX(CASE WHEN X = '
            + CAST(value AS varchar(12))
            + ' THEN CellVisits ELSE '''' END) AS '
            + QUOTENAME('X_' + CAST(value AS varchar(12)))
            AS nvarchar(max)
        ),
        ','
    ) WITHIN GROUP (ORDER BY value)
FROM GENERATE_SERIES(@MinX, @MaxX);

-- Build the grid
SET @SQL = N'
;WITH CellVisits AS
(
    SELECT
        X,
        Y,
        STRING_AGG
        (
            CAST(
                CASE
                    WHEN StepNumber = 0 THEN ''X''
                    ELSE CAST(StepNumber AS varchar(12))
                END
                AS varchar(max)
            ),
            ''; ''
        ) WITHIN GROUP (ORDER BY StepNumber) AS CellVisits
    FROM #Walk
    GROUP BY X, Y
),
Grid AS
(
    SELECT
        x.value AS X,
        y.value AS Y,
        COALESCE(v.CellVisits, '''') AS CellVisits
    FROM GENERATE_SERIES(@MinX, @MaxX) AS x
    CROSS JOIN GENERATE_SERIES(@MinY, @MaxY) AS y
    LEFT JOIN CellVisits AS v
        ON v.X = x.value
        AND v.Y = y.value
)
SELECT
    Y,
    ' + @Columns + N'
FROM Grid
GROUP BY Y
ORDER BY Y DESC;';

EXEC sys.sp_executesql
    @SQL,
    N'@MinX int, @MaxX int, @MinY int, @MaxY int',
    @MinX = @MinX,
    @MaxX = @MaxX,
    @MinY = @MinY,
    @MaxY = @MaxY;