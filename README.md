# Global CO2 Emissions and Population Analysis

This project uses PostgreSQL SQL queries to explore global CO2 emissions,
population trends, economic development, climate vulnerability, and emissions
fairness. The analysis compares cumulative and per-capita emissions, examines
historical trends, and identifies countries with high climate vulnerability
or unusually large emissions gaps.

## Analysis Questions

1. Which 10 countries are responsible for the largest share of cumulative CO2
   emissions since 1950 and 1990?
2. How do absolute and per-capita CO2 emissions rankings differ?
3. Which highly climate-vulnerable countries have contributed the least to
   cumulative emissions?
4. Are annual emissions trends accelerating, plateauing, or declining among
   the five largest historical emitters?
5. Is GDP per capita statistically related to CO2 emissions per capita, and
   where are the notable outliers?
6. Which countries have the largest gap between their share of cumulative
   emissions and their share of world population?

## Data

The SQL scripts are designed for a PostgreSQL database and use the following
main datasets:

- **CO2 emissions:** CO2 and economic indicators by country and year.
- **World population:** Annual population values for countries from 1960 to
  2025.
- **ND-GAIN vulnerability:** Country-level climate vulnerability scores.

The repository does not include a raw CO2 emissions CSV file. The
`co2_emissions` table must be created and populated from a compatible
CO2 emissions dataset before running the analysis queries. The ND-GAIN data is
represented in `vw_vulnerability` and is intended to be imported into a
PostgreSQL table named `vulnerability`.

## Requirements

- PostgreSQL
- A SQL client such as `psql`, pgAdmin, DBeaver, or a similar tool
- Permission to create tables and views in the target database

## Setup

1. Create a PostgreSQL database.
2. Open the SQL scripts in your SQL client and connect to the database.
3. Create and load the source tables:
   - Run `Create_co2_emission_table.sql` to create `co2_emissions`.
   - Import the compatible CO2 emissions CSV into `co2_emissions`.
   - Run `world_population.sql` to create the population table and views.
   - Import the ND-GAIN vulnerability CSV with columns `iso3`, `name`, `year`,
     and `vulnerability_score` into a table named `vulnerability`.

Example population import from `psql`:

```sql
\copy co2_emissions FROM 'path/to/co2_emissions.csv' WITH CSV HEADER;
\copy vulnerability FROM 'path/to/vulnerability.csv' WITH CSV HEADER;
```

Adjust the file paths and database import method for your environment.

## Running the Analysis

The standalone answer files can be run directly:

- `Solution1.sql`
- `Solution2.sql`
- `Solution3.sql`
- `Solution4.sql`
- `Solution5_Corr.sql`
- `Solution5_Outliers.sql`
- `Solution6.sql`

To create reusable views first, run `Creating_Views.sql`. It defines views for
the analysis year, cumulative emissions, and the six analysis questions.

The SQL assumes that country names and ISO codes are consistent between the
source datasets. Aggregated regions and OWID-specific entries are excluded
where the scripts join or rank countries.

## Project Files

| File | Purpose |
| --- | --- |
| `Create_co2_emission_table.sql` | Creates the wide `co2_emissions` table schema |
| `world_population.sql` | Creates the world population table and transformation views |
| `Creating_Views.sql` | Creates reusable PostgreSQL views for the analyses |
| `Solution1.sql` | Compares historical emitter rankings since 1950 and 1990 |
| `Solution2.sql` | Compares absolute and per-capita emissions rankings |
| `Solution3.sql` | Joins climate vulnerability with cumulative emissions |
| `Solution4.sql` | Measures recent growth trends for top historical emitters |
| `Solution5_Corr.sql` | Calculates GDP and emissions per-capita correlation |
| `Solution5_Outliers.sql` | Classifies unusual GDP/emissions country combinations |
| `Solution6.sql` | Calculates the emissions-versus-population fair-share gap |
| `vw_vulnerability` | Source-format ND-GAIN vulnerability data |
| `git_command.txt` | Git command reference notes |

## PostgreSQL Features Used

- Common table expressions (`WITH`)
- Window functions (`RANK`, `ROW_NUMBER`, and window sums)
- Aggregate functions
- Correlation with `CORR`
- Lateral expansion of wide population columns
- Views and conditional ranking

## Notes

- Results depend on the most recent year available in each source table.
- `iso_code NOT LIKE 'OWID_%'` excludes OWID aggregate regions in relevant
  queries.
- GDP per capita is calculated as GDP divided by population.
- The fair-share measure compares each country's cumulative emissions share
  with its latest population share.
