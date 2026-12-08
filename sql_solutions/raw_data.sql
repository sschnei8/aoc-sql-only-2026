CREATE SCHEMA IF NOT EXISTS raw;

CREATE TABLE raw.day1 AS (
SELECT * FROM "/Users/iamsam/WorkingFiles/aoc-2026/data/day1.csv"
);

CREATE TABLE raw.day2 AS (
SELECT * FROM "/Users/iamsam/WorkingFiles/aoc-2026/data/day2.csv"
);

CREATE TABLE raw.day3 AS (
SELECT * FROM "/Users/iamsam/WorkingFiles/aoc-2026/data/day3.csv"
);

CREATE TABLE raw.day4 AS (
SELECT * FROM "/Users/iamsam/WorkingFiles/aoc-2026/data/day4.csv"
);
