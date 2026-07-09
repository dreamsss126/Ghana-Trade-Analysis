USE imports                         -- select database to work with --

-- conduct row count on each year dataset --

SELECT COUNT(*) AS row_count FROM dbo.tradedata2021; -- 2021 --


SELECT COUNT(*) AS row_count FROM dbo.tradedata2022; -- 2022 --


SELECT COUNT(*) AS row_count FROM dbo.tradedata2023; -- 2023 --


SELECT COUNT(*) AS row_count FROM dbo.tradedata2024; -- 2024 --


SELECT COUNT(*) AS row_count FROM dbo.tradedata2025; -- 2025 --   --matches data from source --


-- check data types of columns in tradedata2021 table --

SELECT 
    c.name AS column_name,
    t.name AS data_type
FROM sys.columns c
JOIN sys.types t ON c.user_type_id = t.user_type_id
WHERE c.object_id = OBJECT_ID('dbo.tradedata2021');


-- check data types of columns in tradedata2022 table --

SELECT 
    c.name AS column_name,
    t.name AS data_type
FROM sys.columns c
JOIN sys.types t ON c.user_type_id = t.user_type_id
WHERE c.object_id = OBJECT_ID('dbo.tradedata2022');


-- check data types of columns in tradedata2023 table --

SELECT 
    c.name AS column_name,
    t.name AS data_type
FROM sys.columns c
JOIN sys.types t ON c.user_type_id = t.user_type_id
WHERE c.object_id = OBJECT_ID('dbo.tradedata2023');


-- check data types of columns in tradedata2024 table --

SELECT 
    c.name AS column_name,
    t.name AS data_type
FROM sys.columns c
JOIN sys.types t ON c.user_type_id = t.user_type_id
WHERE c.object_id = OBJECT_ID('dbo.tradedata2024');


-- check data types of columns in tradedata2025 table --

SELECT 
    c.name AS column_name,
    t.name AS data_type
FROM sys.columns c
JOIN sys.types t ON c.user_type_id = t.user_type_id
WHERE c.object_id = OBJECT_ID('dbo.tradedata2025');



-- All datatypes match --

-- Join the five year period datasets -- 

SELECT * INTO trade_data_combined
FROM (
    SELECT * FROM dbo.tradedata2021
    UNION ALL
    SELECT * FROM dbo.tradedata2022
    UNION ALL
    SELECT * FROM dbo.tradedata2023
    UNION ALL
    SELECT * FROM dbo.tradedata2024
    UNION ALL
    SELECT * FROM dbo.tradedata2025
) AS combined;


-- check actual numbers after union --

SELECT TOP 5 * FROM dbo.trade_data_combined;

SELECT refYear, COUNT(*) AS countries, SUM(primaryValue) AS total_import_value
FROM dbo.trade_data_combined
GROUP BY refYear
ORDER BY refYear;   



-- Determine all countries for regional lookup table --


SELECT DISTINCT reporterDesc
FROM dbo.trade_data_combined
ORDER BY reporterDesc;


-- create regional lookup table --


CREATE TABLE dbo.Region_Lookup (
    reporterDesc NVARCHAR(100) PRIMARY KEY,
    region NVARCHAR(50)
);

-- insert values to match regions by countries in newly created table --
 
INSERT INTO dbo.Region_Lookup (reporterDesc, region) VALUES
    ('Albania', 'Europe'),
    ('Algeria', 'Africa'),
    ('Andorra', 'Europe'),
    ('Angola', 'Africa'),
    ('Antigua and Barbuda', 'Americas'),
    ('Argentina', 'Americas'),
    ('Armenia', 'Asia'),
    ('Australia', 'Oceania'),
    ('Austria', 'Europe'),
    ('Azerbaijan', 'Asia'),
    ('Bahamas', 'Americas'),
    ('Bahrain', 'Asia'),
    ('Barbados', 'Americas'),
    ('Belarus', 'Europe'),
    ('Belgium', 'Europe'),
    ('Belize', 'Americas'),
    ('Benin', 'Africa'),
    ('Bermuda', 'Americas'),
    ('Bolivia (Plurinational State of)', 'Americas'),
    ('Bosnia Herzegovina', 'Europe'),
    ('Botswana', 'Africa'),
    ('Brazil', 'Americas'),
    ('Brunei Darussalam', 'Asia'),
    ('Bulgaria', 'Europe'),
    ('Burkina Faso', 'Africa'),
    ('Burundi', 'Africa'),
    ('Cabo Verde', 'Africa'),
    ('Cambodia', 'Asia'),
    ('Cameroon', 'Africa'),
    ('Canada', 'Americas'),
    ('Cayman Isds', 'Americas'),
    ('Central African Rep.', 'Africa'),
    ('Chile', 'Americas'),
    ('China', 'Asia'),
    ('China, Hong Kong SAR', 'Asia'),
    ('China, Macao SAR', 'Asia'),
    ('Colombia', 'Americas'),
    ('Comoros', 'Africa'),
    ('Congo', 'Africa'),
    ('Costa Rica', 'Americas'),
    ('Côte d''Ivoire', 'Africa'),
    ('Croatia', 'Europe'),
    ('Cuba', 'Americas'),
    ('Cyprus', 'Europe'),
    ('Czechia', 'Europe'),
    ('Dem. Rep. of the Congo', 'Africa'),
    ('Denmark', 'Europe'),
    ('Djibouti', 'Africa'),
    ('Dominica', 'Americas'),
    ('Dominican Rep.', 'Americas'),
    ('Ecuador', 'Americas'),
    ('Egypt', 'Africa'),
    ('El Salvador', 'Americas'),
    ('Estonia', 'Europe'),
    ('Eswatini', 'Africa'),
    ('Ethiopia', 'Africa'),
    ('Faroe Isds', 'Europe'),
    ('Fiji', 'Oceania'),
    ('Finland', 'Europe'),
    ('France', 'Europe'),
    ('French Polynesia', 'Oceania'),
    ('Gabon', 'Africa'),
    ('Gambia', 'Africa'),
    ('Georgia', 'Asia'),
    ('Germany', 'Europe'),
    ('Greece', 'Europe'),
    ('Grenada', 'Americas'),
    ('Guatemala', 'Americas'),
    ('Guyana', 'Americas'),
    ('Honduras', 'Americas'),
    ('Hungary', 'Europe'),
    ('Iceland', 'Europe'),
    ('India', 'Asia'),
    ('Indonesia', 'Asia'),
    ('Iran', 'Asia'),
    ('Ireland', 'Europe'),
    ('Israel', 'Asia'),
    ('Italy', 'Europe'),
    ('Jamaica', 'Americas'),
    ('Japan', 'Asia'),
    ('Jordan', 'Asia'),
    ('Kazakhstan', 'Asia'),
    ('Kenya', 'Africa'),
    ('Kuwait', 'Asia'),
    ('Kyrgyzstan', 'Asia'),
    ('Lao People''s Dem. Rep.', 'Asia'),
    ('Latvia', 'Europe'),
    ('Lebanon', 'Asia'),
    ('Lesotho', 'Africa'),
    ('Liberia', 'Africa'),
    ('Lithuania', 'Europe'),
    ('Luxembourg', 'Europe'),
    ('Madagascar', 'Africa'),
    ('Malawi', 'Africa'),
    ('Malaysia', 'Asia'),
    ('Maldives', 'Asia'),
    ('Mali', 'Africa'),
    ('Malta', 'Europe'),
    ('Mauritania', 'Africa'),
    ('Mauritius', 'Africa'),
    ('Mexico', 'Americas'),
    ('Mongolia', 'Asia'),
    ('Montenegro', 'Europe'),
    ('Morocco', 'Africa'),
    ('Mozambique', 'Africa'),
    ('Namibia', 'Africa'),
    ('Nepal', 'Asia'),
    ('Netherlands', 'Europe'),
    ('New Zealand', 'Oceania'),
    ('Nicaragua', 'Americas'),
    ('Niger', 'Africa'),
    ('Nigeria', 'Africa'),
    ('North Macedonia', 'Europe'),
    ('Norway', 'Europe'),
    ('Oman', 'Asia'),
    ('Other Asia, nes', 'Asia'),
    ('Pakistan', 'Asia'),
    ('Panama', 'Americas'),
    ('Papua New Guinea', 'Oceania'),
    ('Paraguay', 'Americas'),
    ('Peru', 'Americas'),
    ('Philippines', 'Asia'),
    ('Poland', 'Europe'),
    ('Portugal', 'Europe'),
    ('Qatar', 'Asia'),
    ('Rep. of Korea', 'Asia'),
    ('Rep. of Moldova', 'Europe'),
    ('Romania', 'Europe'),
    ('Russian Federation', 'Europe'),
    ('Rwanda', 'Africa'),
    ('Saint Vincent and the Grenadines', 'Americas'),
    ('Sao Tome and Principe', 'Africa'),
    ('Saudi Arabia', 'Asia'),
    ('Senegal', 'Africa'),
    ('Serbia', 'Europe'),
    ('Seychelles', 'Africa'),
    ('Singapore', 'Asia'),
    ('Slovakia', 'Europe'),
    ('Slovenia', 'Europe'),
    ('South Africa', 'Africa'),
    ('South Sudan', 'Africa'),
    ('Spain', 'Europe'),
    ('Sri Lanka', 'Asia'),
    ('State of Palestine', 'Asia'),
    ('Suriname', 'Americas'),
    ('Sweden', 'Europe'),
    ('Switzerland', 'Europe'),
    ('Thailand', 'Asia'),
    ('Timor-Leste', 'Asia'),
    ('Togo', 'Africa'),
    ('Trinidad and Tobago', 'Americas'),
    ('Tunisia', 'Africa'),
    ('Türkiye', 'Asia'),
    ('Uganda', 'Africa'),
    ('Ukraine', 'Europe'),
    ('United Arab Emirates', 'Asia'),
    ('United Kingdom', 'Europe'),
    ('United Rep. of Tanzania', 'Africa'),
    ('Uruguay', 'Americas'),
    ('USA', 'Americas'),
    ('Uzbekistan', 'Asia'),
    ('Viet Nam', 'Asia'),
    ('Yemen', 'Asia'),
    ('Zambia', 'Africa'),
    ('Zimbabwe', 'Africa');

-- inspect that the join worked cleanly --

SELECT tc.reporterDesc, rl.region
FROM dbo.trade_data_combined tc
LEFT JOIN dbo.Region_Lookup rl ON tc.reporterDesc = rl.reporterDesc
WHERE rl.region IS NULL;                                               -- join worked cleanly, no nulls returned, all countries matched to regions --


-- view the top 20 rows of the combined trade data with regions --

SELECT TOP 20 tc.refYear, tc.reporterDesc, rl.region, tc.primaryValue
FROM dbo.trade_data_combined tc
LEFT JOIN dbo.Region_Lookup rl ON tc.reporterDesc = rl.reporterDesc
ORDER BY tc.refYear, tc.primaryValue DESC;



-- ANALYSIS --

--1. Ghana's top 10 Trading partners for each year --

SELECT refYear, reporterDesc, primaryValue, partner_rank
FROM (
    SELECT 
        refYear,
        reporterDesc,
        primaryValue,
        RANK() OVER (PARTITION BY refYear ORDER BY primaryValue DESC) AS partner_rank
    FROM dbo.trade_data_combined
) ranked
WHERE partner_rank <= 10
ORDER BY refYear, partner_rank;



--2. year over year growth of Ghana's trade with its top 10 partners --

WITH TopPartners AS (
    SELECT DISTINCT reporterDesc
    FROM (
        SELECT reporterDesc, RANK() OVER (PARTITION BY refYear ORDER BY primaryValue DESC) AS partner_rank
        FROM dbo.trade_data_combined
    ) r
    WHERE partner_rank <= 10
)
SELECT
    tc.refYear,
    tc.reporterDesc,
    tc.primaryValue,
    LAG(tc.primaryValue) OVER (PARTITION BY tc.reporterDesc ORDER BY tc.refYear) AS prev_year_value,
    CASE 
        WHEN LAG(tc.primaryValue) OVER (PARTITION BY tc.reporterDesc ORDER BY tc.refYear) IS NULL THEN NULL
        WHEN LAG(tc.primaryValue) OVER (PARTITION BY tc.reporterDesc ORDER BY tc.refYear) = 0 THEN NULL
        ELSE ROUND(
            (tc.primaryValue - LAG(tc.primaryValue) OVER (PARTITION BY tc.reporterDesc ORDER BY tc.refYear)) 
            / LAG(tc.primaryValue) OVER (PARTITION BY tc.reporterDesc ORDER BY tc.refYear) * 100, 2)
    END AS yoy_pct_change
FROM dbo.trade_data_combined tc
JOIN TopPartners tp ON tc.reporterDesc = tp.reporterDesc
ORDER BY tc.reporterDesc, tc.refYear;


--3. Concentration of trade by region for each year --

WITH YearlyTotals AS (
    SELECT refYear, SUM(primaryValue) AS year_total
    FROM dbo.trade_data_combined
    GROUP BY refYear
),
RankedPartners AS (
    SELECT
        refYear,
        reporterDesc,
        primaryValue,
        RANK() OVER (PARTITION BY refYear ORDER BY primaryValue DESC) AS partner_rank
    FROM dbo.trade_data_combined
)
SELECT
    rp.refYear,
    rp.reporterDesc,
    rp.partner_rank,
    rp.primaryValue,
    yt.year_total,
    SUM(rp.primaryValue) OVER (PARTITION BY rp.refYear ORDER BY rp.partner_rank 
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS running_total,
    ROUND(
        SUM(rp.primaryValue) OVER (PARTITION BY rp.refYear ORDER BY rp.partner_rank 
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) / yt.year_total * 100, 2
    ) AS cumulative_pct_of_total
FROM RankedPartners rp
JOIN YearlyTotals yt ON rp.refYear = yt.refYear
WHERE rp.partner_rank <= 15
ORDER BY rp.refYear, rp.partner_rank;



--4. Regional rollup of trade values for each year --

SELECT
    tc.refYear,
    rl.region,
    SUM(tc.primaryValue) AS region_total,
    ROUND(SUM(tc.primaryValue) * 100.0 / SUM(SUM(tc.primaryValue)) OVER (PARTITION BY tc.refYear), 2) AS pct_of_year_total
FROM dbo.trade_data_combined tc
LEFT JOIN dbo.Region_Lookup rl ON tc.reporterDesc = rl.reporterDesc
GROUP BY tc.refYear, rl.region
ORDER BY tc.refYear, region_total DESC;


-- 5. Rank shifts of top 10 trading partners for each year --

WITH RankedPartners AS (
    SELECT
        refYear,
        reporterDesc,
        primaryValue,
        RANK() OVER (PARTITION BY refYear ORDER BY primaryValue DESC) AS partner_rank
    FROM dbo.trade_data_combined
)
SELECT
    curr.refYear,
    curr.reporterDesc,
    curr.partner_rank AS current_rank,
    prev.partner_rank AS previous_rank,
    (prev.partner_rank - curr.partner_rank) AS rank_change
FROM RankedPartners curr
LEFT JOIN RankedPartners prev 
    ON curr.reporterDesc = prev.reporterDesc 
    AND curr.refYear = prev.refYear + 1
WHERE curr.partner_rank <= 15
ORDER BY curr.refYear, curr.partner_rank;

-- 6. Data quality checks for missing values in critical columns --

SELECT
    refYear,
    SUM(CASE WHEN isReported = 'TRUE' THEN 1 ELSE 0 END) AS reported_count,
    SUM(CASE WHEN isReported = 'FALSE' THEN 1 ELSE 0 END) AS estimated_count,
    COUNT(*) AS total_count,
    ROUND(SUM(CASE WHEN isReported = 'TRUE' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS pct_directly_reported
FROM dbo.trade_data_combined
GROUP BY refYear
ORDER BY refYear;