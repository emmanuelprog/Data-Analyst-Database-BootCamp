-- View 1 - Analysis Year_for_question_with_population
CREATE OR REPLACE VIEW vw_q5_analysis_year AS

SELECT
    MAX(year) AS analysis_year
FROM co2_emissions
WHERE gdp IS NOT NULL
  AND population IS NOT NULL
  AND co2_per_capita IS NOT NULL;

-- View 1a - Analysis Year
CREATE OR REPLACE VIEW vw_analysis_year AS

SELECT
    MAX(year) AS analysis_year
FROM co2_emissions;


-- View 1b - Analysis Year for Question 6
CREATE OR REPLACE VIEW vw_q6_analysis_year AS

SELECT 
	MAX(year) AS year
FROM co2_emissions
WHERE population IS NOT NULL;

-- View 2 - Cumulative Emissions
CREATE OR REPLACE VIEW vw_cumulative_emissions AS

SELECT
    iso_code,
    country,
    SUM(co2::numeric) AS cumulative_co2
FROM co2_emissions
WHERE iso_code NOT LIKE 'OWID_%'
  AND co2 IS NOT NULL
GROUP BY
    iso_code,
    country;


-- View 3 - Question 1
CREATE OR REPLACE VIEW vw_q1_historical_emitters AS

WITH emissions_1950 AS (

    SELECT

        country,

        SUM(co2::numeric) AS total_co2_1950

    FROM co2_emissions

    WHERE year >= 1950
      AND iso_code NOT LIKE 'OWID_%'
      AND co2 IS NOT NULL

    GROUP BY country

),

rank_1950 AS (

    SELECT

        country,

        total_co2_1950,

        ROUND(
            total_co2_1950 * 100.0 /
            SUM(total_co2_1950) OVER (),
            2
        ) AS pct_emission_1950,

        RANK() OVER(
            ORDER BY total_co2_1950 DESC
        ) AS rank_1950

    FROM emissions_1950

),

emissions_1990 AS (

    SELECT

        country,

        SUM(co2::numeric) AS total_co2_1990

    FROM co2_emissions

    WHERE year >= 1990
      AND iso_code NOT LIKE 'OWID_%'
      AND co2 IS NOT NULL

    GROUP BY country

),

rank_1990 AS (

    SELECT

        country,

        total_co2_1990,

        ROUND(
            total_co2_1990 * 100.0 /
            SUM(total_co2_1990) OVER (),
            2
        ) AS pct_emission_1990,

        RANK() OVER(
            ORDER BY total_co2_1990 DESC
        ) AS rank_1990

    FROM emissions_1990

)

SELECT

    COALESCE(r1950.country,r1990.country) AS country,

    r1950.rank_1950,

    r1990.rank_1990,

    r1950.rank_1950-r1990.rank_1990 AS rank_change,

    CASE

        WHEN r1950.rank_1950-r1990.rank_1990 >0 THEN '▲ Up'

        WHEN r1950.rank_1950-r1990.rank_1990 <0 THEN '▼ Down'

        ELSE '▬ No Change'

    END AS movement,

    ROUND(r1950.total_co2_1950,2) AS total_co2_since_1950,

    r1950.pct_emission_1950,

    ROUND(r1990.total_co2_1990,2) AS total_co2_since_1990,

    r1990.pct_emission_1990

FROM rank_1950 r1950

FULL OUTER JOIN rank_1990 r1990

ON r1950.country=r1990.country

WHERE r1950.rank_1950<=10
   OR r1990.rank_1990<=10

ORDER BY rank_1950;


-- View 4 - Question 2

CREATE OR REPLACE VIEW vw_q2_absolute_vs_percapita AS

WITH latest_data AS (

SELECT

country,

co2::numeric,

co2_per_capita::numeric

FROM co2_emissions

WHERE year=(SELECT analysis_year FROM vw_analysis_year)

AND iso_code NOT LIKE 'OWID_%'

AND co2 IS NOT NULL

AND co2_per_capita IS NOT NULL

),

rankings AS (

SELECT

country,

co2,

co2_per_capita,

RANK() OVER(ORDER BY co2 DESC) absolute_rank,

RANK() OVER(ORDER BY co2_per_capita DESC) per_capita_rank

FROM latest_data

)

SELECT

country,

ROUND(co2,2) absolute_co2,

ROUND(co2_per_capita,2) co2_per_capita,

absolute_rank,

per_capita_rank,

absolute_rank-per_capita_rank AS rank_difference,

CASE

WHEN absolute_rank-per_capita_rank>0 THEN 'Higher per-capita than absolute'

WHEN absolute_rank-per_capita_rank<0 THEN 'Higher absolute than per-capita'

ELSE 'Similar'

END AS interpretation

FROM rankings

ORDER BY ABS(absolute_rank-per_capita_rank ) DESC;



-- Transform vulneratbilty dataset
-- CREATE VIEW vw_vulnerability AS

-- SELECT
--     iso3,
--     name,
--     v.year,
--     v.vulnerability_score::numeric AS vulnerability_score
-- FROM vulnerability
-- CROSS JOIN LATERAL (
--     VALUES
--         (1995, "1995"),
--         (1996, "1996"),
--         (1997, "1997"),
--         (1998, "1998"),
--         (1999, "1999"),
--         (2000, "2000"),
--         (2001, "2001"),
--         (2002, "2002"),
--         (2003, "2003"),
--         (2004, "2004"),
--         (2005, "2005"),
--         (2006, "2006"),
--         (2007, "2007"),
--         (2008, "2008"),
--         (2009, "2009"),
--         (2010, "2010"),
--         (2011, "2011"),
--         (2012, "2012"),
--         (2013, "2013"),
--         (2014, "2014"),
--         (2015, "2015"),
--         (2016, "2016"),
--         (2017, "2017"),
--         (2018, "2018"),
--         (2019, "2019"),
--         (2020, "2020"),
--         (2021, "2021"),
--         (2022, "2022"),
--         (2023, "2023"),
--         (2024, "2024")
-- ) AS v(year, vulnerability_score);


-- select * from vw_vulnerability 

-- Question 3 View 5
CREATE OR REPLACE VIEW vw_q3_vulnerability_gap AS

SELECT
    --v.iso3,
    v.name AS country,
    v.year,
    ROUND(v.vulnerability_score, 2) AS vulnerability_score,
    ROUND(c.cumulative_co2, 2) AS cumulative_co2,
    RANK() OVER (
        ORDER BY v.vulnerability_score DESC
    ) AS vulnerability_rank,

    RANK() OVER (
        ORDER BY c.cumulative_co2 DESC
    ) AS emission_rank,

    RANK() OVER (
        ORDER BY c.cumulative_co2 DESC
    )
    -
    RANK() OVER (
        ORDER BY v.vulnerability_score DESC
    ) AS ranking_gap

FROM vw_vulnerability v

JOIN vw_cumulative_emissions c

    ON v.iso3 = c.iso_code

WHERE v.year = (
    SELECT analysis_year
    FROM vw_analysis_year
) 
AND v.vulnerability_score IS NOT NULL

ORDER BY
    vulnerability_rank,
    cumulative_co2;

-- select * from vw_q3_vulnerability_gap


-- View 6 - Question 4

CREATE OR REPLACE VIEW vw_q4_growth_trend AS

WITH historical_emitters AS (
SELECT
	country,
	cumulative_co2,
	RANK() OVER(ORDER BY cumulative_co2 DESC) historical_rank
FROM vw_cumulative_emissions

),

top5 AS (
SELECT country
FROM historical_emitters
WHERE historical_rank<=5

),

growth_analysis AS (

SELECT
	country,
	AVG(co2::numeric) avg_annual_emissions,
	AVG(co2_growth_prct::numeric) avg_growth_rate,
	MIN(co2_growth_prct::numeric) minimum_growth,
	MAX(co2_growth_prct::numeric) maximum_growth,
	STDDEV(co2_growth_prct::numeric) growth_volatility
FROM co2_emissions
WHERE country IN (SELECT country FROM top5)
AND year>=(
SELECT analysis_year-19
FROM vw_analysis_year
)
AND co2_growth_prct IS NOT NULL

GROUP BY country
)

SELECT
country,
ROUND(avg_annual_emissions,2) avg_annual_emissions,
ROUND(minimum_growth,2) minimum_growth_pct,
ROUND(maximum_growth,2) maximum_growth_pct,
ROUND(avg_growth_rate,2) average_growth_pct,
ROUND(growth_volatility,2) growth_volatility,
CASE
	WHEN avg_growth_rate>=1 THEN 'Accelerated'
	WHEN avg_growth_rate<=-1 THEN 'Declined'
	ELSE 'Plateaued'
END trend
FROM growth_analysis
ORDER BY average_growth_pct DESC;



-- view 7 - Question 5 (Outlier)

CREATE OR REPLACE VIEW vw_q5_outliers AS

WITH latest_data AS (

SELECT
	country,
	(gdp/population)::numeric gdp_per_capita,
	co2_per_capita::numeric
FROM co2_emissions
WHERE year=(SELECT analysis_year FROM vw_q5_analysis_year)
AND iso_code NOT LIKE 'OWID_%'
AND gdp IS NOT NULL
AND population IS NOT NULL
AND co2_per_capita IS NOT NULL
),
averages AS (
SELECT
	AVG(gdp_per_capita) avg_gdp,
	AVG(co2_per_capita) avg_co2
FROM latest_data

)
SELECT
l.country,
ROUND(l.gdp_per_capita,2) gdp_per_capita,
ROUND(l.co2_per_capita,2) co2_per_capita,
CASE
	WHEN l.gdp_per_capita>a.avg_gdp
	AND l.co2_per_capita<a.avg_co2
	THEN 'High GDP, Low Emissions'
	
	WHEN l.gdp_per_capita<a.avg_gdp
	AND l.co2_per_capita>a.avg_co2
	THEN 'Low GDP, High Emissions'
	
	ELSE 'Typical'
END classification

FROM latest_data l

CROSS JOIN averages a
ORDER BY
classification,
country;



-- View 8 - Question 5 (Correlation Card)

CREATE OR REPLACE VIEW vw_q5_correlation AS

SELECT
	ROUND(
	CORR(gdp/population,co2_per_capita)::numeric,3	
	) correlation

FROM co2_emissions
WHERE year=(SELECT analysis_year FROM vw_q5_analysis_year)
AND iso_code NOT LIKE 'OWID_%'
AND gdp IS NOT NULL
AND population IS NOT NULL
AND co2_per_capita IS NOT NULL;



-- View 9 - Question 6

CREATE OR REPLACE VIEW vw_q6_fair_share AS


WITH latest_population_data AS (
SELECT
iso_code,
country,
population::numeric
FROM co2_emissions
WHERE year=(SELECT year FROM vw_q6_analysis_year)
      AND iso_code NOT LIKE 'OWID_%'
      AND population IS NOT NULL
),
fair_share AS (

    SELECT
        e.country,
        e.cumulative_co2,
        p.population,
        e.cumulative_co2
            / SUM(e.cumulative_co2) OVER () * 100
            AS emission_share,

        p.population
            / SUM(p.population) OVER () * 100
            AS population_share

    FROM vw_cumulative_emissions e

    JOIN latest_population_data p

      ON e.iso_code = p.iso_code

)

SELECT

    country,
    ROUND(emission_share,2) AS emission_share_pct,
    ROUND(population_share,2) AS population_share_pct,
    ROUND(emission_share - population_share,2
    ) AS emissions_debt

FROM fair_share

ORDER BY emissions_debt DESC;


