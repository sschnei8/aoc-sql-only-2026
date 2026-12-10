-- So in the example the center is simple enough to find because its the only number with 4 connections
-- 4--9--2
-- |  |  |
-- 1--6--5
-- |  |  |
-- 3--8--7

-- If this were to grow there would be tons of numbers with 4 connections even the center would only have 4 connections
-- However the center would have the most steps (up, down, left, right) before it hit a border
-- So the first thing we need to do is find our borders
-- Border will have at most three direct connections (edges) and corners will have at most two edges

-- Most connections is 4 (anything with 4 is not a border)
CREATE TEMP TABLE RAW_EDGES AS (
-- Go from:
-- +-------+-----------------+
-- |line_no|raw              |
-- +-------+-----------------+
-- |4      |1184-1316,568,489|
-- +-------+-----------------+

-- To
-- +-------+--------+-----------------+
-- |line_no|LIGHT_ID|LIGHT_CONNECTIONS|
-- +-------+--------+-----------------+
-- |4      |1184    |1316             |
-- |4      |1184    |568              |
-- |4      |1184    |489              |
-- +-------+--------+-----------------+
SELECT LINE_NO
     -- We isolate our main light ID
     , split_part(RAW,'-', 1) AS LIGHT_ID
     -- We add its connections to an array and then unnest it into rows
     , UNNEST(string_split(split_part(RAW,'-', 2), ',')) AS LIGHT_CONNECTIONS
FROM RAW.DAY6
);

-- Now for every possible ID we need the number of edges
CREATE TEMP TABLE EDGE_COUNT AS (
WITH CONNECTIONS_COUNT AS (
-- For each light ID count how many edges it has
SELECT LIGHT_ID
     , COUNT(1) AS NUM_EDGES
FROM RAW_EDGES
GROUP BY 1

UNION ALL

-- For each connection count how many edges it has
SELECT LIGHT_CONNECTIONS AS LIGHT_ID
     , COUNT(1) AS NUM_EDGES
FROM RAW_EDGES
GROUP BY 1
)

SELECT LIGHT_ID
     , SUM(NUM_EDGES) AS TOTAL_EDGES
FROM CONNECTIONS_COUNT
GROUP BY 1
);

-- Awesome so we found our 4 corners
-- And we have all our borders
-- And all possible centers
-- +-----------+--------+
-- |TOTAL_EDGES|count(1)|
-- +-----------+--------+
-- |2          |4       |
-- |3          |156     |
-- |4          |1521    |
-- +-----------+--------+

-- We know the center light will have the same number of steps in any direction to a border
-- So for each center light we need to count steps until we hit a border
-- The problem is that we have no idea about direction, so I can't really define "keep going North"
-- And if I dont have direction I could just be pathing randomly around the square
-- Well... each border piece has three connections and two of them must be other borders and we have this classified
-- So then I would know that the third connection is "one border" smaller, so I could just shrink the square down to the center
-- Wait, screw counting steps, I can just classify the borders/corners of any size square and filter them out
-- I can keep doing this until there is only one point left!!

-- For each pass we need to calculate all connections
-- Calculate Edges for each light_id
-- Filter out light_id where edges < 4
-- calculate all connections, etc...

-- Borders that need to be pruned
WITH BORDERS AS (
SELECT LIGHT_ID
FROM EDGE_COUNT
WHERE TOTAL_EDGES < 4
),
-- Prune borders based on id or connection
BORDER_PRUNE AS (
SELECT R.LIGHT_ID
     , R.LIGHT_CONNECTIONS
FROM RAW_EDGES R
    LEFT JOIN BORDERS B ON R.LIGHT_ID = B.LIGHT_ID
    LEFT JOIN BORDERS C ON R.LIGHT_CONNECTIONS = C.LIGHT_ID
WHERE B.LIGHT_ID IS NULL
  AND C.LIGHT_ID IS NULL
),

RECOUNT AS (
SELECT LIGHT_ID
     , COUNT(1) AS NUM_EDGES
FROM BORDER_PRUNE
GROUP BY 1

UNION ALL

-- For each connection count how many edges it has
SELECT LIGHT_CONNECTIONS AS LIGHT_ID
     , COUNT(1) AS NUM_EDGES
FROM BORDER_PRUNE
GROUP BY 1
)

SELECT TOTAL_EDGES, COUNT(1) FROM (
SELECT LIGHT_ID
     , SUM(NUM_EDGES) AS TOTAL_EDGES
FROM RECOUNT
GROUP BY 1
) GROUP BY 1

-- Ok I can't do this recursively, I'm writing it out above, but I don't think its the solution.
-- I think I need to recursively determine distance from border
-- The center will have the largest minimum depth because every other point will be closer to one of the borders in some direction

CREATE TEMP TABLE EDGES_SYM AS (
-- Get all combinations of ID - Connection and Connection - ID
SELECT LIGHT_ID          AS A
     , LIGHT_CONNECTIONS AS B
FROM RAW_EDGES
UNION
SELECT LIGHT_CONNECTIONS
     , LIGHT_ID
FROM RAW_EDGES
);
-- Get the number of connections per ID
CREATE TEMP TABLE DEG AS (
SELECT A        AS LIGHT_ID
     , COUNT(*) AS D
FROM EDGES_SYM
GROUP BY 1
);
-- So for this square we know each border length is 41, so to get to the center it would require 41 steps
-- So we can take the total number of borders / 4 and add 2 corners to get side length
-- CEIL(side length / 2) should give us max steps
CREATE TEMP TABLE CAP AS (
SELECT CEIL(((COUNT(DISTINCT LIGHT_ID) / 4::FLOAT)+ 2) / 2) AS MAX_DEPTH
FROM DEG
WHERE D = 3
);

CREATE TEMP TABLE RECUR_CHECK AS (
WITH RECURSIVE WALK AS (
SELECT D.LIGHT_ID
     , 0 AS DEPTH
     , C.MAX_DEPTH
FROM DEG D
    CROSS JOIN CAP C
WHERE D.D < 4 -- Filter for our borders and corners

UNION

-- Join our full list of connections back to our border LIGHT IDs selected above
-- Select the connection and increment depth by 1
SELECT E.B
     , W.DEPTH + 1
     , W.MAX_DEPTH
FROM WALK W
    INNER JOIN EDGES_SYM E ON E.A = W.LIGHT_ID
WHERE W.DEPTH < W.MAX_DEPTH -- While Depth < Max
)

SELECT * FROM WALK
);

-- For each ID find the minimum steps it took to reach a border
WITH DIST AS (
SELECT LIGHT_ID
     , MIN(DEPTH) AS STEPS_TO_BORDER
FROM RECUR_CHECK
GROUP BY 1
)
-- Select the MAX of all the mins
SELECT LIGHT_ID
FROM DIST
WHERE STEPS_TO_BORDER = (SELECT MAX(STEPS_TO_BORDER) FROM DIST)
;


