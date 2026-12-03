-- Question 4
-- For the top 5 historical emitters, has annual emissions growth accelerated, 
-- plateaued, or declined over the last two decades?


WITH historical_emitters AS (

    SELECT
        country,
        SUM(co2) AS cumulative_co2,
        RANK() OVER (ORDER BY SUM(co2) DESC) AS historical_rank

    FROM co2_emissions

    WHERE iso_code NOT LIKE 'OWID_%'
      AND co2 IS NOT NULL

    GROUP BY country

),

top5 AS (

    SELECT country

    FROM historical_emitters

    WHERE historical_rank <= 5

),

latest_year AS (

    SELECT MAX(year) AS latest_year

    FROM co2_emissions

),

growth_analysis AS (

    SELECT

        country,

		AVG(co2::numeric) AS avg_annual_emissions,

        AVG(co2_growth_prct::numeric) AS avg_growth_rate,

        MIN(co2_growth_prct::numeric) AS min_growth,

        MAX(co2_growth_prct::numeric) AS max_growth,

        STDDEV(co2_growth_prct::numeric) AS growth_volatility

    FROM co2_emissions

    WHERE country IN (SELECT country FROM top5)

      AND year >= (
            SELECT latest_year - 19
            FROM latest_year
      )

      AND co2_growth_prct IS NOT NULL

    GROUP BY country

)

SELECT

    country,

	ROUND(avg_annual_emissions,2) AS avg_annual_emissions,

    ROUND(min_growth,2) AS minimum_growth_pct,

    ROUND(max_growth,2) AS maximum_growth_pct,

    ROUND(growth_volatility,2) AS growth_volatility,

	ROUND(avg_growth_rate,2) AS average_annual_growth_pct,

    CASE

        WHEN avg_growth_rate >= 1
            THEN 'Accelerated'

        WHEN avg_growth_rate <= -1
            THEN 'Declined'

        ELSE 'Plateaued'

    END AS trend

FROM growth_analysis

ORDER BY average_annual_growth_pct DESC;