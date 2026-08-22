CREATE SCHEMA IF NOT EXISTS supply_chain;

SELECT schema_name
FROM information_schema.schemata
WHERE schema_name = 'supply_chain';


-- ============================================================
-- SEMICONDUCTOR SUPPLY CHAIN — DIMENSION TABLES
-- ============================================================

CREATE TABLE IF NOT EXISTS supply_chain.dim_country (
    country_code VARCHAR(10) PRIMARY KEY,
    country_name VARCHAR(150) NOT NULL
);

CREATE TABLE IF NOT EXISTS supply_chain.dim_product (
    hs_code VARCHAR(20) PRIMARY KEY,
    product_description TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS supply_chain.dim_year (
    year SMALLINT PRIMARY KEY,
    CONSTRAINT chk_year_range
        CHECK (year BETWEEN 2015 AND 2025)
);


SELECT table_schema, table_name
FROM information_schema.tables
WHERE table_schema = 'supply_chain'
ORDER BY table_name;


INSERT INTO supply_chain.dim_year (year)
SELECT generate_series(2015, 2025)
ON CONFLICT (year) DO NOTHING;


SELECT * 
FROM supply_chain.dim_year
ORDER BY year;


CREATE TABLE IF NOT EXISTS supply_chain.stg_integrated_trade (
    typeCode TEXT,
    freqCode TEXT,
    refPeriodId TEXT,
    refYear TEXT,
    refMonth TEXT,
    period TEXT,
    reporterCode TEXT,
    reporterISO TEXT,
    reporterDesc TEXT,
    flowCode TEXT,
    flowDesc TEXT,
    partnerCode TEXT,
    partnerISO TEXT,
    partnerDesc TEXT,
    partner2Code TEXT,
    partner2ISO TEXT,
    partner2Desc TEXT,
    classificationCode TEXT,
    classificationSearchCode TEXT,
    isOriginalClassification TEXT,
    cmdCode TEXT,
    cmdDesc TEXT,
    aggrLevel TEXT,
    isLeaf TEXT,
    customsCode TEXT,
    customsDesc TEXT,
    mosCode TEXT,
    motCode TEXT,
    motDesc TEXT,
    qtyUnitCode TEXT,
    qtyUnitAbbr TEXT,
    qty TEXT,
    isQtyEstimated TEXT,
    altQtyUnitCode TEXT,
    altQtyUnitAbbr TEXT,
    altQty TEXT,
    isAltQtyEstimated TEXT,
    netWgt TEXT,
    isNetWgtEstimated TEXT,
    grossWgt TEXT,
    isGrossWgtEstimated TEXT,
    cifvalue TEXT,
    fobvalue TEXT,
    primaryValue TEXT,
    legacyEstimationFlag TEXT,
    isReported TEXT,
    isAggregate TEXT,
    wb_high_tech_exports_usd TEXT,
    wb_high_tech_exports_pct TEXT,
    wb_ict_goods_exports_pct TEXT,
    wb_ict_goods_imports_pct TEXT
);


SELECT COUNT(*)
FROM supply_chain.stg_integrated_trade;


SELECT
    cmdCode,
    COUNT(DISTINCT cmdDesc) AS description_count
FROM supply_chain.stg_integrated_trade
WHERE cmdCode IS NOT NULL
  AND cmdCode <> ''
GROUP BY cmdCode
ORDER BY cmdCode;


INSERT INTO supply_chain.dim_product
    (hs_code, product_description)
SELECT
    cmdCode,
    MIN(cmdDesc) AS product_description
FROM supply_chain.stg_integrated_trade
WHERE cmdCode IS NOT NULL
  AND cmdCode <> ''
GROUP BY cmdCode
ON CONFLICT (hs_code)
DO UPDATE SET
    product_description = EXCLUDED.product_description;


	SELECT
    hs_code,
    product_description
FROM supply_chain.dim_product
ORDER BY hs_code;


SELECT
    COUNT(DISTINCT reporterISO) AS comtrade_countries,
    COUNT(DISTINCT reporterDesc) AS comtrade_names
FROM supply_chain.stg_integrated_trade
WHERE reporterISO IS NOT NULL
  AND reporterISO <> '';


  CREATE TABLE IF NOT EXISTS supply_chain.stg_world_bank (
    country_name TEXT,
    country_code TEXT,
    series_name TEXT,
    series_code TEXT,
    year SMALLINT,
    value NUMERIC
);


SELECT COUNT(*)
FROM supply_chain.stg_world_bank;