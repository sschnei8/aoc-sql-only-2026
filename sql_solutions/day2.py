import duckdb
con = duckdb.connect() 

# First Need to see how long the string is, it's 1041 chars
con.sql(
"""
SELECT len(raw) 
FROM 'data/day2.csv' 
"""
).show()

# Next we can split it into 1040 groups of two characters
con.sql(
"""
CREATE TEMP TABLE PAIRS AS (
WITH RECURSIVE NUM_LIST AS (
SELECT 1 as i
UNION ALL
SELECT i + 1
FROM NUM_LIST
WHERE i < 1040
),

SERIES AS ( -- Now we just have a series from 1 to 1040 with each number in its own row
SELECT i FROM NUM_LIST
)

-- sub string just extracts characters and its index starts at 1
-- so we cross join our list as we want to increment the start position by 1
-- And then take two chars from that start position 
SELECT SUBSTRING(D.RAW, S.i, 2) AS PAIR
FROM 'data/day2.csv' D
CROSS JOIN SERIES S
ORDER BY S.i
);
"""
).show()

# To visualize what this looks like we've basically exploded our string 1040 times 
# Each row now has the index value of where we want to start 
# And then we just substring it
# We only need 1040 because there are 1040 pairs, if we did one row per character our list row would just be v by itself which yields no movement
#┌───────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────┬───────┬─────────┐
#│                                                                raw                                                                │   i   │  PAIR   │
#│                                                              varchar                                                              │ int32 │ varchar │
#├───────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────┼───────┼─────────┤
#│ vroryryvooyvvvgovvvvvvyroyvvgvggrggrvyvrgyovygogygorvgyvgoyvgoyovogvoovvoorogvvgooyyvvovooryoovooyvyyorvoovoogooovygvvvgoroooorg… │     1 │ vr      │
#│ vroryryvooyvvvgovvvvvvyroyvvgvggrggrvyvrgyovygogygorvgyvgoyvgoyovogvoovvoorogvvgooyyvvovooryoovooyvyyorvoovoogooovygvvvgoroooorg… │     2 │ ro      │
#│ vroryryvooyvvvgovvvvvvyroyvvgvggrggrvyvrgyovygogygorvgyvgoyvgoyovogvoovvoorogvvgooyyvvovooryoovooyvyyorvoovoogooovygvvvgoroooorg… │     3 │ or      │
#│ vroryryvooyvvvgovvvvvvyroyvvgvggrggrvyvrgyovygogygorvgyvgoyvgoyovogvoovvoorogvvgooyyvvovooryoovooyvyyorvoovoogooovygvvvgoroooorg… │     4 │ ry      │
#│ vroryryvooyvvvgovvvvvvyroyvvgvggrggrvyvrgyovygogygorvgyvgoyvgoyovogvoovvoorogvvgooyyvvovooryoovooyvyyorvoovoogooovygvvvgoroooorg… │     5 │ yr      │
#│ vroryryvooyvvvgovvvvvvyroyvvgvggrggrvyvrgyovygogygorvgyvgoyvgoyovogvoovvoorogvvgooyyvvovooryoovooyvyyorvoovoogooovygvvvgoroooorg… │     6 │ ry      │
#│ vroryryvooyvvvgovvvvvvyroyvvgvggrggrvyvrgyovygogygorvgyvgoyvgoyovogvoovvoorogvvgooyyvvovooryoovooyvyyorvoovoogooovygvvvgoroooorg… │     7 │ yv      │
#│ vroryryvooyvvvgovvvvvvyroyvvgvggrggrvyvrgyovygogygorvgyvgoyvgoyovogvoovvoorogvvgooyyvvovooryoovooyvyyorvoovoogooovygvvvgoroooorg… │     8 │ vo      │
#│ vroryryvooyvvvgovvvvvvyroyvvgvggrggrvyvrgyovygogygorvgyvgoyvgoyovogvoovvoorogvvgooyyvvovooryoovooyvyyorvoovoogooovygvvvgoroooorg… │     9 │ oo      │
#│ vroryryvooyvvvgovvvvvvyroyvvgvggrggrvyvrgyovygogygorvgyvgoyvgoyovogvoovvoorogvvgooyyvvovooryoovooyvyyorvoovoogooovygvvvgoroooorg… │    10 │ oy      │
#│                                                                 ·                                                                 │     · │ ·       │
#│                                                                 ·                                                                 │     · │ ·       │
#│                                                                 ·                                                                 │     · │ ·       │
#│ vroryryvooyvvvgovvvvvvyroyvvgvggrggrvyvrgyovygogygorvgyvgoyvgoyovogvoovvoorogvvgooyyvvovooryoovooyvyyorvoovoogooovygvvvgoroooorg… │  1031 │ vr      │
#│ vroryryvooyvvvgovvvvvvyroyvvgvggrggrvyvrgyovygogygorvgyvgoyvgoyovogvoovvoorogvvgooyyvvovooryoovooyvyyorvoovoogooovygvvvgoroooorg… │  1032 │ ry      │
#│ vroryryvooyvvvgovvvvvvyroyvvgvggrggrvyvrgyovygogygorvgyvgoyvgoyovogvoovvoorogvvgooyyvvovooryoovooyvyyorvoovoogooovygvvvgoroooorg… │  1033 │ yo      │
#│ vroryryvooyvvvgovvvvvvyroyvvgvggrggrvyvrgyovygogygorvgyvgoyvgoyovogvoovvoorogvvgooyyvvovooryoovooyvyyorvoovoogooovygvvvgoroooorg… │  1034 │ ov      │
#│ vroryryvooyvvvgovvvvvvyroyvvgvggrggrvyvrgyovygogygorvgyvgoyvgoyovogvoovvoorogvvgooyyvvovooryoovooyvyyorvoovoogooovygvvvgoroooorg… │  1035 │ vg      │
#│ vroryryvooyvvvgovvvvvvyroyvvgvggrggrvyvrgyovygogygorvgyvgoyvgoyovogvoovvoorogvvgooyyvvovooryoovooyvyyorvoovoogooovygvvvgoroooorg… │  1036 │ gv      │
#│ vroryryvooyvvvgovvvvvvyroyvvgvggrggrvyvrgyovygogygorvgyvgoyvgoyovogvoovvoorogvvgooyyvvovooryoovooyvyyorvoovoogooovygvvvgoroooorg… │  1037 │ vo      │
#│ vroryryvooyvvvgovvvvvvyroyvvgvggrggrvyvrgyovygogygorvgyvgoyvgoyovogvoovvoorogvvgooyyvvovooryoovooyvyyorvoovoogooovygvvvgoroooorg… │  1038 │ ov      │
#│ vroryryvooyvvvgovvvvvvyroyvvgvggrggrvyvrgyovygogygorvgyvgoyvgoyovogvoovvoorogvvgooyyvvovooryoovooyvyyorvoovoogooovygvvvgoroooorg… │  1039 │ vy      │
#│ vroryryvooyvvvgovvvvvvyroyvvgvggrggrvyvrgyovygogygorvgyvgoyvgoyovogvoovvoorogvvgooyyvvovooryoovooyvyyorvoovoogooovygvvvgoroooorg… │  1040 │ yv      │
#└───────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────┴───────┴─────────┘

# Now the goal is to generate two char pairs and their distance 
# If I have these I can then do I simple join back against all our pairs above and sum the distance 
# I will need to add 5 since we initially start at r
con.sql(
"""
CREATE TEMP TABLE PAIR_DISTANCE AS (
-- Double our string so I can generate all pairs/distances
WITH MAIN_STRING AS ( 
SELECT REPEAT('roygbv', 2) AS POSITIONS
),

-- Turn into an arr
ARRAY_STR AS (
SELECT STRING_SPLIT(POSITIONS, '') AS ARR 
FROM MAIN_STRING
),

-- Unnest the array so each letter sits in a column and add an index that starts at 1
-- To visualize:
-- ┌─────────┬───────┐
-- │ letter  │  pos  │
-- │ varchar │ int64 │
-- ├─────────┼───────┤
-- │ r       │     1 │
-- │ o       │     2 │
-- │ y       │     3 │
-- │ g       │     4 │
-- │ b       │     5 │
-- │ v       │     6 │
-- │ r       │     7 │
-- │ o       │     8 │
-- │ y       │     9 │
-- │ g       │    10 │
-- │ b       │    11 │
-- │ v       │    12 │
-- └─────────┴───────┘
ELEMS AS (
SELECT UNNEST(ARR) AS LETTER
     , GENERATE_SUBSCRIPTS(ARR, 1) AS POS
FROM ARRAY_STR
)

-- Example of what this looks like for all r pairs
-- ┌─────────┬──────────┐
-- │  PAIR   │ DISTANCE │
-- │ varchar │  int64   │
-- ├─────────┼──────────┤
-- │ ro      │        1 │
-- │ ry      │        2 │
-- │ rg      │        3 │
-- │ rb      │        4 │
-- │ rv      │        5 │
-- │ rr      │        6 │
-- └─────────┴──────────┘
SELECT A.LETTER || B.LETTER AS PAIR
     , B.POS - A.POS        AS DISTANCE 
FROM ELEMS A
INNER JOIN ELEMS B ON A.POS < B.POS
WHERE DISTANCE <=6 -- I repeated the string to get 'rr', 'oo', etc... but this means we get dups 
GROUP BY ALL
);
"""
).show()

# Now just join in our distances, sum, and add 5 because we start at r and first letter is v
con.sql(
"""
WITH PAIR_JOIN AS (
SELECT P.PAIR
     , PD.DISTANCE
FROM PAIRS P
INNER JOIN PAIR_DISTANCE PD USING(PAIR)
)

-- And we get our answer
SELECT SUM(DISTANCE) + 5
FROM PAIR_JOIN
"""
).show()

# Now for maximum length 

con.sql(
"""
WITH RAW_STRING_TO_ARR AS (
SELECT STRING_SPLIT(raw, '') AS ARR 
FROM 'data/day2.csv'
),

-- Turn into an arr
ARR_ELEM AS (
SELECT UNNEST(ARR) AS LETTER
     , GENERATE_SUBSCRIPTS(ARR, 1) AS POS
FROM RAW_STRING_TO_ARR
),

-- Huh just realizing now that b is never used
-- The longest thing we can do is to group all our letters because it has to do a full 6 each time
-- The number of jumps will be the count of the letter minus 1 except for the start since r->r is 6

-- But how do we order the letters to maximize the jumps after it completes one of the letters?

-- With roygbv we start at r, so I think first we start with r as that requires the most steps(6)
-- Then from r we go to v as thats 5 steps
-- Then after v we have g at 4 steps away because there is no b
-- Then after 6 we have 5 steps to y
-- Then after y we have 5 steps to o

-- This is just a case statement, I'm sure there is a way to do this without encoding the logic in a case statement but I have a job 
-- ... so... 

ELEM_SUMS AS (
SELECT LETTER
     , CASE WHEN LETTER = 'r' THEN COUNT(1) * 6 -- start at r so we dont need to subtract 1
            WHEN LETTER = 'v' THEN ((COUNT(1)-1) * 6) + 5 -- 5 steps from r -> v
            WHEN LETTER = 'g' THEN ((COUNT(1)-1) * 6) + 4 -- 4 steps from v -> g
            WHEN LETTER = 'y' THEN ((COUNT(1)-1) * 6) + 5 -- 5 steps from g -> y
            WHEN LETTER = 'o' THEN ((COUNT(1)-1) * 6) + 5 -- 5 steps from y -> o
            END AS STEPS

FROM ARR_ELEM
GROUP BY 1
)

SELECT SUM(STEPS) FROM ELEM_SUMS
"""
).show()