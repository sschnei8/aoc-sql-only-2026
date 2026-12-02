import duckdb
con = duckdb.connect() 

#Most Often
con.sql(
"""
WITH TOP_THREE AS (
SELECT raw
     , count(1) CNT 
FROM 'data/day1.csv' 
GROUP BY 1
ORDER BY CNT DESC
LIMIT 3
)

SELECT PRODUCT(RAW) AS MOST_OFTEN FROM TOP_THREE
"""
).show()

#Least Often

con.sql(
"""
WITH TOP_THREE AS (
SELECT raw
     , count(1) CNT 
FROM 'data/day1.csv' 
GROUP BY 1
ORDER BY CNT ASC
LIMIT 3
)

SELECT PRODUCT(RAW) AS LEAST_OFTEN FROM TOP_THREE
"""
).show()
