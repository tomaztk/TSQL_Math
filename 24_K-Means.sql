USE SQLMath;
GO

-- Get some data
DROP TABLE IF EXISTS #Observations;

CREATE TABLE #Observations
(ObservationID int PRIMARY KEY,
X float,Y float );

INSERT INTO #Observations VALUES
(1, 1.0, 1.0),
(2, 1.5, 2.0),
(3, 2.0, 1.5),
(4, 2.0, 2.5),
(5, 8.0, 8.0),
(6, 8.5, 9.0),
(7, 9.0, 8.5),
(8, 9.5, 9.0),
(9, 1.0, 8.0),
(10, 1.5, 9.0),
(11, 2.0, 8.5),
(12, 2.5, 9.5);

SELECT * FROM #Observations
ORDER BY ObservationID;


-- Initialize centroids

DECLARE @K int = 3;

DROP TABLE IF EXISTS #Centroids;

CREATE TABLE #Centroids
( ClusterID int PRIMARY KEY, X float, Y float );

INSERT INTO #Centroids (ClusterID, X, Y)
SELECT
    ClusterID,X,Y
FROM
(
    SELECT
        ROW_NUMBER() OVER (ORDER BY ObservationID) AS ClusterID
        ,X
        ,Y
    FROM #Observations
) AS InitialCentroids
WHERE ClusterID <= @K;

SELECT * FROM #Centroids
ORDER BY ClusterID;


-- assign observations to  clusters

DROP TABLE IF EXISTS #Assignments;

SELECT
    o.ObservationID
    ,o.X
    ,o.Y
    ,nearest.ClusterID
INTO #Assignments
FROM #Observations AS o
CROSS APPLY
(
    SELECT TOP (1)
        c.ClusterID
        ,SQRT( POWER(o.X - c.X, 2) + POWER(o.Y - c.Y, 2) ) AS Distance
    FROM #Centroids AS c
    ORDER BY Distance, c.ClusterID
) AS nearest;

SELECT * FROM #Assignments
ORDER BY ObservationID;


-- Recalculate and Update calculations

UPDATE c
SET
    c.X = a.AverageX
    ,c.Y = a.AverageY
FROM #Centroids AS c
INNER JOIN
(
    SELECT
        ClusterID
        ,AVG(X) AS AverageX
        ,AVG(Y) AS AverageY
    FROM #Assignments
    GROUP BY ClusterID
) AS a
    ON a.ClusterID = c.ClusterID;

SELECT * FROM #Centroids
ORDER BY ClusterID;


-- Repeat until convergance - complete K-Means algorithm

DECLARE @Tolerance float = 0.000001;
DECLARE @MaxIterations int = 100;
DECLARE @Iteration int = 0;
DECLARE @MaxMovement float = 1.0;

WHILE @Iteration < @MaxIterations
  AND @MaxMovement > @Tolerance
BEGIN
    -- Assign every observation to its closest centroid
    TRUNCATE TABLE #Assignments;

    INSERT INTO #Assignments
    ( ObservationID, X, Y, ClusterID)
    SELECT
         o.ObservationID
        ,o.X
        ,o.Y
        ,nearest.ClusterID
    FROM #Observations AS o
    CROSS APPLY
    (
        SELECT TOP (1)
             c.ClusterID
            ,SQRT( POWER(o.X - c.X, 2) + POWER(o.Y - c.Y, 2) ) AS Distance
        FROM #Centroids AS c
        ORDER BY Distance,  c.ClusterID
    ) AS nearest;

    -- Store the old centroids
    DROP TABLE IF EXISTS #OldCentroids;

    SELECT ClusterID, X, Y
    INTO #OldCentroids
    FROM #Centroids;

    -- Calculate the new centroids
    UPDATE c
    SET
        c.X = a.AverageX
        ,c.Y = a.AverageY
    FROM #Centroids AS c
    INNER JOIN
    (
        SELECT
            ClusterID
            ,AVG(X) AS AverageX
            ,AVG(Y) AS AverageY
        FROM #Assignments
        GROUP BY ClusterID
    ) AS a
        ON a.ClusterID = c.ClusterID;

    -- Calculate the largest centroid movement
    SELECT
        @MaxMovement = MAX(SQRT(POWER(c.X - old.X, 2) + POWER(c.Y - old.Y, 2)))
    FROM #Centroids AS c
    INNER JOIN #OldCentroids AS old
        ON old.ClusterID = c.ClusterID;

    SET @Iteration += 1;
END;

SELECT
    @Iteration AS Iterations,
    @MaxMovement AS FinalCentroidMovement;

SELECT * FROM #Centroids
ORDER BY ClusterID;



----- Check assignments

TRUNCATE TABLE #Assignments;
INSERT INTO #Assignments ( ObservationID, X, Y, ClusterID )

SELECT
    o.ObservationID,
    o.X,
    o.Y,
    nearest.ClusterID
FROM #Observations AS o
CROSS APPLY
(
    SELECT TOP (1)
        c.ClusterID
        ,SQRT( POWER(o.X - c.X, 2) + POWER(o.Y - c.Y, 2) ) AS Distance
    FROM #Centroids AS c
    ORDER BY Distance, c.ClusterID
) AS nearest;

SELECT ObservationID, X, Y, ClusterID
FROM #Assignments
ORDER BY ClusterID, ObservationID;

-- We can also calculate the total within-cluster sum of squares:

SELECT
    SUM(
        POWER(a.X - c.X, 2)
        + POWER(a.Y - c.Y, 2)
    ) AS WCSS
FROM #Assignments AS a
INNER JOIN #Centroids AS c
    ON c.ClusterID = a.ClusterID;