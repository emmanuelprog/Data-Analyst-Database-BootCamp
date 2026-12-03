-- Question 6 
-- Build a simple “fair share” measure: cumulative emissions vs. cumulative share 
-- of world population. Which countries owe the largest emissions “debt”?


WITH cumulative_emissions AS (

    SELECT
        iso_code,
        country,
        SUM(co2::numeric) AS cumulative_co2
    FROM co2_emissions
    WHERE iso_code NOT LIKE 'OWID_%'
      AND co2 IS NOT NULL
    GROUP BY
        iso_code,
        country

),

latest_population_year AS (

    SELECT MAX(year) AS year
    FROM co2_emissions
    WHERE population IS NOT NULL

),

population_data AS (

    SELECT
        iso_code,
        country,
        population::numeric
    FROM co2_emissions
    WHERE year = (SELECT year FROM latest_population_year)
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

    FROM cumulative_emissions e

    JOIN population_data p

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