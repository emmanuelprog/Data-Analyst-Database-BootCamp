CREATE TABLE world_population (
    country_name VARCHAR(100),
    country_code VARCHAR(10),
    indicator_name VARCHAR(255),
    indicator_code VARCHAR(50),
    "1960" BIGINT,
    "1961" BIGINT,
    "1962" BIGINT,
    "1963" BIGINT,
    "1964" BIGINT,
    "1965" BIGINT,
    "1966" BIGINT,
    "1967" BIGINT,
    "1968" BIGINT,
    "1969" BIGINT,
    "1970" BIGINT,
    "1971" BIGINT,
    "1972" BIGINT,
    "1973" BIGINT,
    "1974" BIGINT,
    "1975" BIGINT,
    "1976" BIGINT,
    "1977" BIGINT,
    "1978" BIGINT,
    "1979" BIGINT,
    "1980" BIGINT,
    "1981" BIGINT,
    "1982" BIGINT,
    "1983" BIGINT,
    "1984" BIGINT,
    "1985" BIGINT,
    "1986" BIGINT,
    "1987" BIGINT,
    "1988" BIGINT,
    "1989" BIGINT,
    "1990" BIGINT,
    "1991" BIGINT,
    "1992" BIGINT,
    "1993" BIGINT,
    "1994" BIGINT,
    "1995" BIGINT,
    "1996" BIGINT,
    "1997" BIGINT,
    "1998" BIGINT,
    "1999" BIGINT,
    "2000" BIGINT,
    "2001" BIGINT,
    "2002" BIGINT,
    "2003" BIGINT,
    "2004" BIGINT,
    "2005" BIGINT,
    "2006" BIGINT,
    "2007" BIGINT,
    "2008" BIGINT,
    "2009" BIGINT,
    "2010" BIGINT,
    "2011" BIGINT,
    "2012" BIGINT,
    "2013" BIGINT,
    "2014" BIGINT,
    "2015" BIGINT,
    "2016" BIGINT,
    "2017" BIGINT,
    "2018" BIGINT,
    "2019" BIGINT,
    "2020" BIGINT,
    "2021" BIGINT,
    "2022" BIGINT,
    "2023" BIGINT,
    "2024" BIGINT,
    "2025" BIGINT
);



select * from world_population



CREATE OR REPLACE VIEW vw_world_population AS
SELECT
    wp.country_name,
    wp.country_code,
    years.year::INT AS year,
    years.population::BIGINT AS population

FROM world_population wp

CROSS JOIN LATERAL (
    SELECT
        key AS year,
        value AS population
    FROM jsonb_each_text(
        to_jsonb(wp)
        - 'country_name'
        - 'country_code'
        - 'indicator_name'
        - 'indicator_code'
    )
) AS years;



-- Filtering world population
CREATE OR REPLACE VIEW vw_world_population_filtered AS
select * from vw_world_population
WHERE country_name NOT IN (
    'Africa Eastern and Southern',
    'Africa Western and Central',
    'Arab World',
    'Caribbean small states',
    'Central Europe and the Baltics',
    'Early-demographic dividend',
    'East Asia & Pacific',
    'East Asia & Pacific (excluding high income)',
    'East Asia & Pacific (IDA & IBRD countries)',
    'Europe & Central Asia',
    'Europe & Central Asia (excluding high income)',
    'Europe & Central Asia (IDA & IBRD countries)',
    'Euro area',
    'European Union',
    'Heavily indebted poor countries (HIPC)',
    'High income',
    'IBRD only',
    'IDA & IBRD total',
    'IDA blend',
    'IDA only',
    'IDA total',
    'Late-demographic dividend',
    'Latin America & Caribbean',
    'Latin America & Caribbean (excluding high income)',
    'Latin America & the Caribbean (IDA & IBRD countries)',
    'Least developed countries: UN classification',
    'Low & middle income',
    'Low income',
    'Lower middle income',
    'Middle East, North Africa, Afghanistan & Pakistan',
    'Middle East, North Africa, Afghanistan & Pakistan (excluding high income)',
    'Middle East, North Africa, Afghanistan & Pakistan (IDA & IBRD)',
    'Middle income',
    'North America',
    'Not classified',
    'OECD members',
    'Other small states',
    'Pacific island small states',
    'Post-demographic dividend',
    'Pre-demographic dividend',
    'Small states',
    'South Asia',
    'South Asia (IDA & IBRD)',
    'Sub-Saharan Africa',
    'Sub-Saharan Africa (excluding high income)',
    'Sub-Saharan Africa (IDA & IBRD countries)',
    'Upper middle income'
)
order by country_name;



select * from vw_world_population_filtered


-- Population Growth by Country, 2015–2025
CREATE OR REPLACE VIEW vw_population_growth AS
SELECT
    country_name,
    country_code,
    MAX(CASE WHEN year = 2015 THEN population END) AS population_2015,
    MAX(CASE WHEN year = 2025 THEN population END) AS population_2025,
    MAX(CASE WHEN year = 2025 THEN population END)
      - MAX(CASE WHEN year = 2015 THEN population END) AS population_growth
FROM vw_world_population_filtered
WHERE country_name <> 'World'
GROUP BY
    country_name,
    country_code
order by country_name;

	

select * from vw_population_growth
