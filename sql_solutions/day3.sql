-- Convert downloaded string to array
CREATE TEMP TABLE STR_TO_ARR AS (
SELECT LINE_NO
     , STRING_SPLIT(raw, '') AS RAW_ARR
FROM raw.day3
);


-- Explode the array into values in a column
CREATE TEMP TABLE ARR_UNNEST AS (
SELECT LINE_NO
     , UNNEST(RAW_ARR) AS VALS
FROM STR_TO_ARR
);


-- So now we have a pretty coordinate plane (19881 coordinates) with one row per coordinate and its value

-- +-------+------+----+
-- |line_no|COL_NO|VALS|
-- +-------+------+----+
-- |   27  |   1  |  . |
-- |   27  |   2  |  . |
-- |   27  |   3  |  . |
-- |   27  |   4  |  . |
-- |   27  |   5  |  # |
-- |   27  |   6  |  . |
-- |   27  |   7  |  . |
-- |   27  |   8  |  . |
-- |   27  |   9  |  # |
-- |   27  |   10 |  . |
-- +-------+------+----+

CREATE TEMP TABLE COORDINATE_PLANE AS (
SELECT LINE_NO
     , ROW_NUMBER() OVER(PARTITION BY LINE_NO) AS COL_NO
     , VALS
FROM ARR_UNNEST
);

-- So what does it mean to be a square?
-- We need 4 sides fo the same length
-- We need 4 90 degree angles
-- All values need to be a # not a .


-- So now I'm thinking we just create all combinations of 4 points from this plane
-- The good thing is I dont think we care about rotated squares based on the examples
-- x1, y1, x2, y2, x3, y3, x4, y4
-- Then we just filter them based upon the above criteria
-- All combinations is an absurd number, so I need to generate all combinations of 4 points that could plausibly be a square

-- our grid is 141x141 so our squares can have sides ranging from 1-140 in length
-- so for any square of length l how many times can it fit on our grid
-- if we have l = 140 then the answer is 1 (all 4 outer corners)
-- if we decrease to 139 then we have some wiggle room one point either way on the x dimension and one point either way on the y dimension
-- so if we do (141-139)^2 = 4, we can fit 4 of these squares on our 141x141 plane
-- if we do this from 140 -> 1 (all lengths) we sum (141-l)^2 for l>=1 through l <=140 and this produces which equals 924,490 possible squares
-- So if we get our points correct we should get a COUNT(1) equal to 924,490


-- Grab just the points out of our plane
CREATE TEMP TABLE points AS (
SELECT LINE_NO AS x
     , COL_NO AS y
FROM COORDINATE_PLANE
);

-- So we have every point in the points temp table
-- We need to treat each point in this table as a corner of a square, I'm going to say each point is the bottom left corner
-- (x4,y4) --- (x3,y3)
--   |            |
--   |            |
-- (x1,y1) --- (x2,y2)

-- For this point we need to calculate how much space it has to the right and above to form a square
-- The minimum of these two numbers is the max side length of the square a.k.a the possible side lengths available
-- To derive these possible side lengths we can do this for any (x, y) SELECT * FROM GENERATE_SERIES(1, LEAST(141 - x, 141 - y))
-- so if we start at x1, y1 we know that all possible x2, y2 will have the same y but x will get x + 1, x + 2 ... x + least(141 - x, 141 - y)
-- and then for x3, y3 we need to add to both x and y since that is the opposite corner
-- and then for x4, y4 we just need to add to y
-- so for each x,y we cross join and add as per above

CREATE TEMP TABLE COMBINATIONS AS (
SELECT P.X AS X1
     , P.Y AS Y1
     , P.X + D AS X2
     , P.Y AS Y2
     , P.X + D AS X3
     , P.Y + D AS Y3
     , P.X AS X4
     , P.Y + D AS Y4
FROM POINTS AS P
CROSS JOIN GENERATE_SERIES(
1,
LEAST(141 - P.X, 141 - P.Y)
) AS SIDES(D)
);

-- So now we have a list of all combinations of 4 xy pairs that can form a square from our grid now we just need to check them for trees
-- Out of all possible squares which ones all of a tree on the corner
-- The count of this is our answer
SELECT C.X1
     , C.Y1
     , CP.VALS AS X1Y1_VALUE
     , C.X2
     , C.Y2
     , CP1.VALS AS X2Y2_VALUE
     , C.X3
     , C.Y3
     , CP2.VALS AS X3Y3_VALUE
     , C.X4
     , C.Y4
     , CP3.VALS AS X4Y4_VALUE
FROM COMBINATIONS C
LEFT JOIN COORDINATE_PLANE CP  ON  CP.LINE_NO = C.X1 AND  CP.COL_NO = C.Y1
LEFT JOIN COORDINATE_PLANE CP1 ON CP1.LINE_NO = C.X2 AND CP1.COL_NO = C.Y2
LEFT JOIN COORDINATE_PLANE CP2 ON CP2.LINE_NO = C.X3 AND CP2.COL_NO = C.Y3
LEFT JOIN COORDINATE_PLANE CP3 ON CP3.LINE_NO = C.X4 AND CP3.COL_NO = C.Y4
WHERE X1Y1_VALUE = '#'
  AND X2Y2_VALUE = '#'
  AND X3Y3_VALUE = '#'
  AND X4Y4_VALUE = '#'
;

-- I think rotated squares is possible, but I don't want to do it so I am going to resolve to one star today :)