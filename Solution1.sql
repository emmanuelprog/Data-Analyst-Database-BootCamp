-- Question 1 
-- Which 10 countries are responsible for the largest share of cumulative CO2 
-- emissions since 1950, and how does that ranking change since 1990?


-- Emission for 1950
WITH emissions_1950 AS (
    SELECT
        country,
        SUM(co2::numeric) AS total_co2_1950
    FROM co2_emissions
    WHERE year >= 1950
      AND iso_code NOT LIKE 'OWID_%'
      AND co2 IS NOT NULL
    GROUP BY country
	-- ORDER BY total_co2_1950 DESC
),
-- ranking for 1950 emission
rank_1950 AS (
    SELECT
        country,
        total_co2_1950,
        ROUND((total_co2_1950 * 100.0 / SUM(total_co2_1950) OVER ()),
            2
        ) AS pct_emission_1950,
        RANK() OVER (
            ORDER BY total_co2_1950 DESC
        ) AS rank_1950
    FROM emissions_1950
),
-- emission for 1990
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
-- ranking for 1990 emission
rank_1990 AS (
    SELECT
        country,
        total_co2_1990,
        ROUND((
            total_co2_1990 * 100.0 /
            SUM(total_co2_1990) OVER ()),
            2
        ) AS pct_emission_1990,
        RANK() OVER (
            ORDER BY total_co2_1990 DESC
        ) AS rank_1990
    FROM emissions_1990
)
-- final statements
SELECT
    r1950.country,
	-- ranking and difference in rank btw 1950 and 1990
	r1950.rank_1950,
    r1990.rank_1990,
    (r1950.rank_1950 - r1990.rank_1990) AS rank_change,
	CASE
    WHEN (r1950.rank_1950 - r1990.rank_1990) > 0 THEN '▲ Up'
    WHEN (r1950.rank_1950 - r1990.rank_1990) < 0 THEN '▼ Down'
    ELSE '▬ No Change'
END AS movement,
	
	-- total emission and pct since 1950 
    ROUND(r1950.total_co2_1950, 2) AS total_co2_since_1950,	
    r1950.pct_emission_1950,
	-- total emission and pct since 1990 
    ROUND(r1990.total_co2_1990, 2) AS total_co2_since_1990,	
    r1990.pct_emission_1990

FROM rank_1950 r1950
JOIN rank_1990 r1990
    ON r1950.country = r1990.country
	
WHERE r1950.rank_1950 <= 10
   OR r1990.rank_1990 <= 10

ORDER BY r1950.rank_1950;