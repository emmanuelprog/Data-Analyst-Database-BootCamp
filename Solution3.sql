-- Question 3
-- Which countries with the highest ND-GAIN vulnerability scores 
-- have contributed the least to cumulative global emissions? Quantify the gap.


WITH cumulative_emissions AS (

    SELECT
        iso_code,
        country,
        SUM(co2) AS cumulative_co2

    FROM co2_emissions

    WHERE iso_code NOT LIKE 'OWID_%'
      AND co2 IS NOT NULL

    GROUP BY
        iso_code,
        country

),

vulnerability AS (

    SELECT
        iso3,
        name as country,
        "2024" AS vulnerability_score

    FROM vulnerability

    WHERE "2024" IS NOT NULL

),

combined AS (

    SELECT
        v.country,
        v.iso3,
        v.vulnerability_score::numeric,
        c.cumulative_co2::numeric
    FROM vulnerability v
    JOIN cumulative_emissions c
      ON v.iso3 = c.iso_code

)

SELECT

    country,
    ROUND(vulnerability_score,2) AS vulnerability_score,
    ROUND(cumulative_co2,2) AS cumulative_co2,
    RANK() OVER (
        ORDER BY vulnerability_score DESC
    ) AS vulnerability_rank,

    RANK() OVER (
        ORDER BY cumulative_co2 DESC
    ) AS emission_rank,

    (RANK() OVER (ORDER BY cumulative_co2 DESC)
        -
        RANK() OVER (ORDER BY vulnerability_score DESC)
    ) AS ranking_gap

FROM combined

ORDER BY
    vulnerability_rank,
    cumulative_co2

-- LIMIT 20
;