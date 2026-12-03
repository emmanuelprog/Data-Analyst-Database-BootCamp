-- Question 5
-- Is there a statistical relationship between GDP per capita and 
-- emissions per capita? Where are the notable outliers?

-- Outliers

WITH analysis_year AS (

    SELECT MAX(year) AS year
    FROM co2_emissions
    WHERE gdp IS NOT NULL
      AND population IS NOT NULL
      AND co2_per_capita IS NOT NULL

),

latest_data AS (

    SELECT
        country,
        (gdp / population)::numeric AS gdp_per_capita,
        co2_per_capita::numeric
    FROM co2_emissions
    WHERE year = (SELECT year FROM analysis_year)
      AND iso_code NOT LIKE 'OWID_%'
      AND gdp IS NOT NULL
      AND population IS NOT NULL
      AND co2_per_capita IS NOT NULL

),

averages AS (

    SELECT

        AVG(gdp_per_capita) AS avg_gdp,

        AVG(co2_per_capita) AS avg_co2

    FROM latest_data

)

SELECT

    l.country,

    ROUND(l.gdp_per_capita,2) AS gdp_per_capita,

    ROUND(l.co2_per_capita,2) AS co2_per_capita,

    CASE

        WHEN l.gdp_per_capita > a.avg_gdp
         AND l.co2_per_capita < a.avg_co2
        THEN 'High GDP, Low Emissions'

        WHEN l.gdp_per_capita < a.avg_gdp
         AND l.co2_per_capita > a.avg_co2
        THEN 'Low GDP, High Emissions'

        ELSE 'Typical'

    END AS classification

FROM latest_data l

CROSS JOIN averages a

ORDER BY
classification,
country;