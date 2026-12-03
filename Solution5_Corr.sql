-- Question 5
-- Is there a statistical relationship between GDP per capita and 
-- emissions per capita? Where are the notable outliers?

-- Correlation 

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
        gdp / population AS gdp_per_capita,
        co2_per_capita
    FROM co2_emissions
    WHERE year = (SELECT year FROM analysis_year)
      AND iso_code NOT LIKE 'OWID_%'
      AND gdp IS NOT NULL
      AND population IS NOT NULL
      AND co2_per_capita IS NOT NULL

)

SELECT

    ROUND(
        CORR(gdp_per_capita, co2_per_capita)::numeric,
        3
    ) AS correlation

FROM latest_data;