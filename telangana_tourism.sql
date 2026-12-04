DESCRIBE tourism_data;
USE parks_and_recreation;
DESCRIBE tourism_data;
SHOW DATABASES;

SHOW TABLES;
USE telangana_tourism;
DESCRIBE tourism_data;
#1.Check total records
USE telangana_tourism;

SELECT COUNT(*) AS total_records
FROM tourism_data;
#2.Check the data range
SELECT 
    MIN(year) AS first_year,
    MAX(year) AS last_year
FROM tourism_data;
#3.Total Visitors
SELECT 
    SUM(visitors) AS total_visits
FROM tourism_data;
#4 Total Visitors by year
SELECT 
    year,
    SUM(visitors) AS total_visits
FROM tourism_data
GROUP BY year
ORDER BY year;
#5 Top 10 districts
SELECT 
    district,
    SUM(visitors) AS total_visits
FROM tourism_data
GROUP BY district
ORDER BY total_visits DESC
LIMIT 10;
#6 Monthly tourism pattern
SELECT
    month_num,
    month,
    SUM(visitors) AS total_visits
FROM tourism_data
GROUP BY month_num, month
ORDER BY month_num;
#7 Top 10 individual district-year combinations
SELECT
    year,
    district,
    SUM(visitors) AS total_visits
FROM tourism_data
GROUP BY year, district
ORDER BY total_visits DESC
LIMIT 10;
#8 Year Over year Growth
WITH yearly AS (
    SELECT
        year,
        SUM(visitors) AS total_visits
    FROM tourism_data
    GROUP BY year
)
SELECT
    year,
    total_visits,
    LAG(total_visits) OVER (ORDER BY year) AS previous_year,
    ROUND(
        (total_visits - LAG(total_visits) OVER (ORDER BY year))
        / LAG(total_visits) OVER (ORDER BY year) * 100,
        2
    ) AS yoy_growth_percent
FROM yearly
ORDER BY year;
#9 Covid Comparison
SELECT
    year,
    SUM(visitors) AS total_visits
FROM tourism_data
WHERE year BETWEEN 2019 AND 2022
GROUP BY year
ORDER BY year;

SELECT 
    COUNT(DISTINCT district) AS number_of_districts
FROM tourism_data;
SELECT DISTINCT district
FROM tourism_data
ORDER BY district;

WITH district_year AS (
    SELECT
        year,
        district,
        SUM(visitors) AS total_visits
    FROM tourism_data
    GROUP BY year, district
),
ranked AS (
    SELECT
        year,
        district,
        total_visits,
        RANK() OVER (
            PARTITION BY year
            ORDER BY total_visits DESC
        ) AS ranking
    FROM district_year
)
SELECT
    year,
    district,
    total_visits
FROM ranked
WHERE ranking = 1
ORDER BY year;

SELECT
    district,
    COUNT(DISTINCT year) AS years_present,
    SUM(visitors) AS total_visits,
    AVG(visitors) AS avg_monthly_visits
FROM tourism_data
GROUP BY district
ORDER BY total_visits DESC;

# YEARLY TOURISM TREND
CREATE OR REPLACE VIEW yearly_tourism AS
SELECT
    year,
    SUM(visitors) AS total_visits
FROM tourism_data
GROUP BY year
ORDER BY year;
SELECT * FROM yearly_tourism;

# MONTHLY TOURISM TREND
CREATE OR REPLACE VIEW monthly_tourism AS
SELECT
    month_num,
    month,
    SUM(visitors) AS total_visits
FROM tourism_data
GROUP BY month_num, month
ORDER BY month_num;
SELECT * FROM monthly_tourism;

#District Performance
CREATE OR REPLACE VIEW district_tourism AS
SELECT
    district,
    COUNT(DISTINCT year) AS years_present,
    SUM(visitors) AS total_visits,
    AVG(visitors) AS avg_monthly_visits
FROM tourism_data
GROUP BY district;
SELECT * FROM district_tourism;

# YEAR OVER YEAR GROWTH
CREATE OR REPLACE VIEW yearly_growth AS
WITH yearly AS (
    SELECT
        year,
        SUM(visitors) AS total_visits
    FROM tourism_data
    GROUP BY year
)
SELECT
    year,
    total_visits,
    LAG(ttotal_visits) OVER (ORDER BY year) AS previous_year,
    ROUND(
        (
            total_visits -
            LAG(total_visits) OVER (ORDER BY year)
        )
        / LAG(total_visits) OVER (ORDER BY year) * 100,
        2
    ) AS yoy_growth_percent
FROM yearly;
SELECT * FROM yearly_growth;


# top 5 share of 2024 visits
WITH district_year AS (
    SELECT district, SUM(visitors) AS total_visits
    FROM tourism_data
    WHERE year = 2024
    GROUP BY district
),
ranked AS (
    SELECT district, total_visits,
           RANK() OVER (ORDER BY total_visits DESC) AS ranking,
           SUM(total_visits) OVER () AS total
    FROM district_year
)
SELECT ROUND(SUM(CASE WHEN ranking <= 5 THEN total_visits END) / MAX(total) * 100, 2)
       AS top5_share_pct
FROM ranked;

# possible reason for february peak
SELECT year, month, SUM(visitors) AS total_visits
FROM tourism_data
WHERE district = 'Mulugu'
GROUP BY year, month_num, month
ORDER BY total_visits DESC LIMIT 10;

# Missing data by year
select year, count(*) as rows_total, sum(visitors is null) as rows_missing,
round(sum(visitors is null) / count(*) * 100, 1) as pct_missing
from tourism_data
group by year
order by year;

# like for like covid comparison
select sum(a.visitors) as visits_2019, sum(b.visitors) as visits_2020,
round((sum(b.visitors) / sum(a.visitors) - 1) * 100, 2) as pct_change
from tourism_data a 
join tourism_data b
on a.district = b.district and a.month_num = b.month_num
where a.year = 2019 and b.year = 2020
and a.visitors is not null and b.visitors is not null;

