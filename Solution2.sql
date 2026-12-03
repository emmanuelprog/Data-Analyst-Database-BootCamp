-- Question 2
-- How does a country's per-capita emissions ranking differ from 
-- its absolute ranking and which countries look very different 
-- depending on which lens you use?


WITH latest_year AS (
    SELECT MAX(year) AS latest_year
    FROM co2_emissions
),

latest_data AS (
    SELECT
        country,
        co2::numeric,
        co2_per_capita::numeric
    FROM co2_emissions
    WHERE year = (SELECT latest_year FROM latest_year)
      AND iso_code NOT LIKE 'OWID_%'
      AND co2 IS NOT NULL
      AND co2_per_capita IS NOT NULL
),

rankings AS (
    SELECT
        country,
        co2,
        co2_per_capita,

        RANK() OVER (
            ORDER BY co2 DESC
        ) AS absolute_rank,

        RANK() OVER (
            ORDER BY co2_per_capita DESC
        ) AS per_capita_rank

    FROM latest_data
)

SELECT
    country,
    ROUND(co2,2) AS absolute_co2,
    ROUND(co2_per_capita,2) AS co2_per_capita,

    absolute_rank,
    per_capita_rank,

    absolute_rank - per_capita_rank AS rank_difference,

    CASE
        WHEN absolute_rank - per_capita_rank > 0
            THEN 'Higher per-capita than absolute'
        WHEN absolute_rank - per_capita_rank < 0
            THEN 'Higher absolute than per-capita'
        ELSE 'Similar'
    END AS interpretation

FROM rankings
ORDER BY ABS(absolute_rank - per_capita_rank) DESC;