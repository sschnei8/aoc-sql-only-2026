-- Ok so we have 6 letters and a ? that is a wildcard
-- We want to find repeating patterns that minimize the number of instructions and cost

-- right off the bat any row that is only ? or ?+one letter can be one instruction
-- this is going to be logic in a case statement

-- 4056 of these barcodes
SELECT * FROM RAW.DAY4 ORDER BY line_no ASC;

-- Unnest letters so I can check which barcodes only need one instruction
CREATE TEMP TABLE ONE_INSTRUCTION AS (
WITH LETTER_SPLIT AS (
SELECT LINE_NO
     , UNNEST(STRING_SPLIT(RAW, '')) AS LETTERS
FROM RAW.DAY4
GROUP BY 1,2
),

-- If The barcode is ONLY '?' or if its just one letter + '?'
-- Then we only need one instruction and dont need to worry about patterns
NO_CHECK AS (
SELECT LINE_NO
     , MAX(CASE WHEN LETTERS ILIKE '?' THEN 1 ELSE 0 END) AS HAS_QUESTION
     , COUNT(DISTINCT LETTERS) AS NUM_LETTERS
FROM LETTER_SPLIT
GROUP BY 1
HAVING NUM_LETTERS = 1
    OR (NUM_LETTERS = 2 AND HAS_QUESTION = 1)
)

-- 2272 / 4056 only need one instruction
SELECT R.line_no
     , R.RAW
     , CASE WHEN N.LINE_NO IS NOT NULL THEN 1 ELSE NULL END AS INSTRUCTIONS_NEEDED
FROM RAW.DAY4 R
    LEFT JOIN NO_CHECK N USING(LINE_NO)
);

SELECT * FROM ONE_INSTRUCTION

-- So for something like ????bgy
-- I want to just kick out the ? and focus on the letters bgy
-- Actually I think I can just know that this is three instructions [ybg] works: ybgybgy
-- But this must be more complicated than stripping '?' and just counting the letters
-- Like there must be a case where we have letters + ? and the number of instructions would exceed the count of distinct letters
-- And that case is r?br

-- I'm sure this is solvable but Its getting to be a long day, and I'm tired so going to take the L right now!

