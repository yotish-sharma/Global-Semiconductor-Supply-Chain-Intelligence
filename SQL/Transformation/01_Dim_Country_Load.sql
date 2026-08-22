SELECT
    column_name,
    data_type,
    is_nullable
FROM information_schema.columns
WHERE table_schema = 'supply_chain'
  AND table_name = 'dim_country'
ORDER BY ordinal_position;


SELECT
    COUNT(DISTINCT country_code) AS wb_countries,
    COUNT(DISTINCT country_name) AS wb_country_names
FROM supply_chain.stg_world_bank
WHERE country_code IS NOT NULL
  AND country_code <> '';


  SELECT
    COUNT(DISTINCT t.reporterISO) AS comtrade_countries,
    COUNT(DISTINCT w.country_code) AS matched_countries
FROM supply_chain.stg_integrated_trade t
INNER JOIN supply_chain.stg_world_bank w
    ON t.reporterISO = w.country_code;


	SELECT
    t.reporterISO,
    MIN(t.reporterDesc) AS reporter_name,
    COUNT(*) AS trade_rows
FROM supply_chain.stg_integrated_trade t
LEFT JOIN supply_chain.stg_world_bank w
    ON t.reporterISO = w.country_code
WHERE w.country_code IS NULL
GROUP BY t.reporterISO
ORDER BY t.reporterISO;


INSERT INTO supply_chain.dim_country (country_code, country_name)
SELECT DISTINCT
    country_code,
    country_name
FROM supply_chain.stg_world_bank
WHERE country_code IS NOT NULL
  AND country_code <> ''
ON CONFLICT (country_code) DO NOTHING;


SELECT
    COUNT(*) AS country_count
FROM supply_chain.dim_country;


SELECT
    COUNT(*) AS product_count,
    COUNT(DISTINCT hs_code) AS unique_hs_codes
FROM supply_chain.dim_product;


SELECT
    COUNT(*) AS year_count,
    MIN(year) AS min_year,
    MAX(year) AS max_year
FROM supply_chain.dim_year;


SELECT
    ordinal_position,
    column_name,
    data_type
FROM information_schema.columns
WHERE table_schema = 'supply_chain'
  AND table_name = 'stg_integrated_trade'
ORDER BY ordinal_position;


SELECT
    table_name,
    ordinal_position,
    column_name,
    data_type
FROM information_schema.columns
WHERE table_schema = 'supply_chain'
  AND table_name IN ('dim_country', 'dim_product', 'dim_year')
ORDER BY
    table_name,
    ordinal_position;


	CREATE TABLE IF NOT EXISTS supply_chain.fact_trade (
    trade_id BIGSERIAL PRIMARY KEY,

    year SMALLINT NOT NULL,
    reporter_code TEXT,
    reporter_iso TEXT,
    reporter_name TEXT,

    partner_code TEXT,
    partner_iso TEXT,
    partner_name TEXT,

    hs_code VARCHAR(20),
    product_description TEXT,

    flow_code TEXT,
    flow_description TEXT,

    qty_unit_code TEXT,
    qty_unit_abbr TEXT,
    qty NUMERIC,

    alt_qty_unit_code TEXT,
    alt_qty_unit_abbr TEXT,
    alt_qty NUMERIC,

    net_wgt NUMERIC,
    gross_wgt NUMERIC,

    cif_value NUMERIC,
    fob_value NUMERIC,
    primary_value NUMERIC,

    is_reported TEXT,
    is_aggregate TEXT,

    wb_high_tech_exports_usd NUMERIC,
    wb_high_tech_exports_pct NUMERIC,
    wb_ict_goods_exports_pct NUMERIC,
    wb_ict_goods_imports_pct NUMERIC
);


INSERT INTO supply_chain.fact_trade (
    year,
    reporter_code,
    reporter_iso,
    reporter_name,
    partner_code,
    partner_iso,
    partner_name,
    hs_code,
    product_description,
    flow_code,
    flow_description,
    qty_unit_code,
    qty_unit_abbr,
    qty,
    alt_qty_unit_code,
    alt_qty_unit_abbr,
    alt_qty,
    net_wgt,
    gross_wgt,
    cif_value,
    fob_value,
    primary_value,
    is_reported,
    is_aggregate,
    wb_high_tech_exports_usd,
    wb_high_tech_exports_pct,
    wb_ict_goods_exports_pct,
    wb_ict_goods_imports_pct
)
SELECT
    NULLIF(refyear, '')::SMALLINT,
    NULLIF(reportercode, ''),
    NULLIF(reporteriso, ''),
    NULLIF(reporterdesc, ''),
    NULLIF(partnercode, ''),
    NULLIF(partneriso, ''),
    NULLIF(partnerdesc, ''),
    NULLIF(cmdcode, ''),
    NULLIF(cmdDesc, ''),
    NULLIF(flowcode, ''),
    NULLIF(flowdesc, ''),
    NULLIF(qtyunitcode, ''),
    NULLIF(qtyunitabbr, ''),
    NULLIF(qty, '')::NUMERIC,
    NULLIF(altqtyunitcode, ''),
    NULLIF(altqtyunitabbr, ''),
    NULLIF(altqty, '')::NUMERIC,
    NULLIF(netwgt, '')::NUMERIC,
    NULLIF(grosswgt, '')::NUMERIC,
    NULLIF(cifvalue, '')::NUMERIC,
    NULLIF(fobvalue, '')::NUMERIC,
    NULLIF(primaryvalue, '')::NUMERIC,
    NULLIF(isreported, ''),
    NULLIF(isaggregate, ''),
    NULLIF(wb_high_tech_exports_usd, '')::NUMERIC,
    NULLIF(wb_high_tech_exports_pct, '')::NUMERIC,
    NULLIF(wb_ict_goods_exports_pct, '')::NUMERIC,
    NULLIF(wb_ict_goods_imports_pct, '')::NUMERIC
FROM supply_chain.stg_integrated_trade;


SELECT
    COUNT(*) AS fact_rows,
    COUNT(DISTINCT year) AS years,
    COUNT(DISTINCT reporter_iso) AS reporters,
    COUNT(DISTINCT hs_code) AS products,
    COUNT(*) FILTER (WHERE primary_value IS NULL) AS missing_primary_value
FROM supply_chain.fact_trade;


SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT (year, reporter_iso, partner_iso, hs_code, flow_code)) AS unique_business_keys,
    COUNT(*) - COUNT(DISTINCT (year, reporter_iso, partner_iso, hs_code, flow_code)) AS duplicate_business_keys
FROM supply_chain.fact_trade;