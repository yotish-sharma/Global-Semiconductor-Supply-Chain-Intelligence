SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT year) AS years,
    MIN(year) AS min_year,
    MAX(year) AS max_year,
    COUNT(DISTINCT reporter_iso) AS reporters,
    COUNT(DISTINCT hs_code) AS products
FROM supply_chain.fact_trade;


SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT trade_id) AS unique_trade_ids,
    COUNT(*) - COUNT(DISTINCT trade_id) AS duplicate_trade_ids
FROM supply_chain.fact_trade;


SELECT
    COUNT(*) AS unmatched_country_rows
FROM supply_chain.fact_trade f
LEFT JOIN supply_chain.dim_country c
    ON f.reporter_iso = c.country_code
WHERE c.country_code IS NULL;


SELECT
    COUNT(*) AS unmatched_product_rows
FROM supply_chain.fact_trade f
LEFT JOIN supply_chain.dim_product p
    ON f.hs_code = p.hs_code
WHERE p.hs_code IS NULL;


SELECT
    year,
    COUNT(*) AS trade_rows
FROM supply_chain.fact_trade
GROUP BY year
ORDER BY year;


SELECT
    reporter_iso,
    COUNT(*) AS trade_rows
FROM supply_chain.fact_trade
GROUP BY reporter_iso
ORDER BY reporter_iso;


SELECT
    flow_code,
    COUNT(*) AS trade_rows
FROM supply_chain.fact_trade
GROUP BY flow_code
ORDER BY flow_code;


SELECT
    COUNT(*) AS total_rows,
    COUNT(wb_high_tech_exports_usd) AS high_tech_export_rows,
    COUNT(wb_high_tech_exports_pct) AS high_tech_export_pct_rows,
    COUNT(wb_ict_goods_exports_pct) AS ict_export_pct_rows,
    COUNT(wb_ict_goods_imports_pct) AS ict_import_pct_rows
FROM supply_chain.fact_trade;



SELECT
    column_name,
    data_type
FROM information_schema.columns
WHERE table_schema = 'supply_chain'
  AND table_name = 'fact_trade'
  AND column_name LIKE 'wb_%'
ORDER BY ordinal_position;


SELECT
    COUNT(*) AS total_fact_rows,

    COUNT(f.wb_high_tech_exports_usd) AS fact_high_tech_usd,
    COUNT(f.wb_high_tech_exports_pct) AS fact_high_tech_pct,
    COUNT(f.wb_ict_goods_exports_pct) AS fact_ict_exports_pct,
    COUNT(f.wb_ict_goods_imports_pct) AS fact_ict_imports_pct,

    (
        SELECT COUNT(value)
        FROM supply_chain.stg_world_bank
        WHERE series_code = 'TX.VAL.TECH.CD'
    ) AS source_high_tech_usd,

    (
        SELECT COUNT(value)
        FROM supply_chain.stg_world_bank
        WHERE series_code = 'TX.VAL.TECH.MF.ZS'
    ) AS source_high_tech_pct,

    (
        SELECT COUNT(value)
        FROM supply_chain.stg_world_bank
        WHERE series_code = 'TX.VAL.ICTG.ZS.UN'
    ) AS source_ict_exports_pct,

    (
        SELECT COUNT(value)
        FROM supply_chain.stg_world_bank
        WHERE series_code = 'TM.VAL.ICTG.ZS.UN'
    ) AS source_ict_imports_pct

FROM supply_chain.fact_trade f;


SELECT
    COUNT(*) AS enriched_rows,
    COUNT(DISTINCT (reporter_iso, year)) AS enriched_country_years,
    COUNT(DISTINCT reporter_iso) AS enriched_reporters,
    COUNT(DISTINCT year) AS enriched_years
FROM supply_chain.fact_trade
WHERE wb_high_tech_exports_usd IS NOT NULL;


SELECT
    COUNT(*) AS source_nonnull_rows,
    COUNT(DISTINCT (country_code, year)) AS source_country_years,
    COUNT(DISTINCT country_code) AS source_countries,
    COUNT(DISTINCT year) AS source_years
FROM supply_chain.stg_world_bank
WHERE series_code = 'TX.VAL.TECH.CD'
  AND value IS NOT NULL;


  SELECT
    year,
    COUNT(*) AS source_rows,
    COUNT(DISTINCT country_code) AS countries
FROM supply_chain.stg_world_bank
WHERE series_code = 'TX.VAL.TECH.CD'
  AND value IS NOT NULL
GROUP BY year
ORDER BY year;


SELECT
    COUNT(*) AS null_year_rows,
    COUNT(*) FILTER (WHERE reporter_iso IS NULL) AS null_reporter_rows,
    COUNT(*) FILTER (WHERE hs_code IS NULL) AS null_product_rows,
    COUNT(*) FILTER (WHERE flow_code IS NULL) AS null_flow_rows
FROM supply_chain.fact_trade;


SELECT
    COUNT(*) FILTER (WHERE year IS NULL) AS null_year_rows,
    COUNT(*) FILTER (WHERE reporter_iso IS NULL) AS null_reporter_rows,
    COUNT(*) FILTER (WHERE hs_code IS NULL) AS null_product_rows,
    COUNT(*) FILTER (WHERE flow_code IS NULL) AS null_flow_rows
FROM supply_chain.fact_trade;


SELECT
    year,
    flow_code,
    COUNT(*) AS trade_rows
FROM supply_chain.fact_trade
GROUP BY year, flow_code
ORDER BY year, flow_code;


SELECT
    year,
    COUNT(*) AS trade_rows,
    COUNT(DISTINCT reporter_iso) AS reporters,
    COUNT(DISTINCT hs_code) AS products
FROM supply_chain.fact_trade
GROUP BY year
ORDER BY year;


SELECT
    year,
    flow_code,
    COUNT(*) AS trade_rows,
    COUNT(DISTINCT reporter_iso) AS reporters,
    COUNT(DISTINCT hs_code) AS products
FROM supply_chain.fact_trade
GROUP BY year, flow_code
ORDER BY year, flow_code;


SELECT
    year,
    SUM(primary_value) AS total_trade_value
FROM supply_chain.fact_trade
GROUP BY year
ORDER BY year;


SELECT
    year,
    flow_code,
    SUM(primary_value) AS total_trade_value
FROM supply_chain.fact_trade
GROUP BY year, flow_code
ORDER BY year, flow_code;


SELECT
    hs_code,
    COUNT(*) AS trade_rows,
    COUNT(DISTINCT year) AS years,
    COUNT(DISTINCT reporter_iso) AS reporters,
    SUM(primary_value) AS total_trade_value
FROM supply_chain.fact_trade
GROUP BY hs_code


SELECT
    reporter_iso,
    COUNT(*) AS trade_rows,
    COUNT(DISTINCT year) AS years,
    COUNT(DISTINCT hs_code) AS products,
    SUM(primary_value) AS total_trade_value
FROM supply_chain.fact_trade
GROUP BY reporter_iso
ORDER BY reporter_iso;


SELECT
    year,
    hs_code,
    COUNT(*) AS trade_rows,
    COUNT(DISTINCT reporter_iso) AS reporters,
    SUM(primary_value) AS total_trade_value
FROM supply_chain.fact_trade
GROUP BY year, hs_code
ORDER BY year, hs_code;


SELECT
    year,
    flow_code,
    COUNT(*) AS trade_rows,
    COUNT(DISTINCT reporter_iso) AS reporters,
    COUNT(DISTINCT hs_code) AS products,
    SUM(primary_value) AS total_trade_value
FROM supply_chain.fact_trade
GROUP BY year, flow_code
ORDER BY year, flow_code;


SELECT
    hs_code,
    SUM(primary_value) AS total_trade_value,
    COUNT(*) AS trade_rows,
    COUNT(DISTINCT reporter_iso) AS reporters,
    COUNT(DISTINCT year) AS years
FROM supply_chain.fact_trade
GROUP BY hs_code
ORDER BY total_trade_value DESC;


SELECT
    year,
    SUM(primary_value) AS total_trade_value,
    COUNT(*) AS trade_rows,
    COUNT(DISTINCT reporter_iso) AS reporters,
    COUNT(DISTINCT hs_code) AS products
FROM supply_chain.fact_trade
GROUP BY year
ORDER BY year;


SELECT
    reporter_iso,
    SUM(primary_value) AS total_trade_value,
    COUNT(*) AS trade_rows,
    COUNT(DISTINCT year) AS years,
    COUNT(DISTINCT hs_code) AS products
FROM supply_chain.fact_trade
GROUP BY reporter_iso
ORDER BY total_trade_value DESC;


SELECT
    year,
    reporter_iso,
    hs_code,
    flow_code,
    COUNT(*) AS duplicate_rows
FROM supply_chain.fact_trade
GROUP BY
    year,
    reporter_iso,
    hs_code,
    flow_code
HAVING COUNT(*) > 1
ORDER BY duplicate_rows DESC;


SELECT
    COUNT(*) AS duplicate_groups,
    SUM(duplicate_rows) AS rows_in_duplicate_groups,
    SUM(duplicate_rows - 1) AS excess_duplicate_rows,
    MAX(duplicate_rows) AS max_duplicate_count
FROM (
    SELECT
        year,
        reporter_iso,
        hs_code,
        flow_code,
        COUNT(*) AS duplicate_rows
    FROM supply_chain.fact_trade
    GROUP BY
        year,
        reporter_iso,
        hs_code,
        flow_code
    HAVING COUNT(*) > 1
) d;


SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT to_jsonb(ft)) AS distinct_rows,
    COUNT(*) - COUNT(DISTINCT to_jsonb(ft)) AS exact_duplicate_rows
FROM supply_chain.fact_trade ft;


SELECT
    COUNT(*) FILTER (WHERE primary_value < 0) AS negative_trade_values,
    COUNT(*) FILTER (WHERE primary_value = 0) AS zero_trade_values,
    COUNT(*) FILTER (WHERE primary_value > 0) AS positive_trade_values,
    MIN(primary_value) AS min_trade_value,
    MAX(primary_value) AS max_trade_value
FROM supply_chain.fact_trade;


SELECT
    COUNT(*) AS total_rows,
    COUNT(*) FILTER (WHERE primary_value IS NULL) AS null_primary_value,
    COUNT(*) FILTER (WHERE primary_value < 0) AS negative_primary_value,
    COUNT(*) FILTER (WHERE primary_value = 0) AS zero_primary_value,
    COUNT(*) FILTER (WHERE primary_value > 0) AS positive_primary_value,
    COUNT(*) FILTER (WHERE primary_value >= 10000000000) AS very_high_value_rows
FROM supply_chain.fact_trade;


SELECT
    MIN(year) AS min_year,
    MAX(year) AS max_year,
    COUNT(DISTINCT year) AS distinct_years,
    COUNT(*) FILTER (WHERE year IS NULL) AS null_years
FROM supply_chain.fact_trade;


SELECT
    COUNT(*) AS total_rows,

    COUNT(DISTINCT year) AS years,
    MIN(year) AS min_year,
    MAX(year) AS max_year,

    COUNT(DISTINCT reporter_iso) AS reporters,
    COUNT(DISTINCT hs_code) AS products,
    COUNT(DISTINCT flow_code) AS flows,

    COUNT(*) FILTER (WHERE year IS NULL) AS null_years,
    COUNT(*) FILTER (WHERE reporter_iso IS NULL) AS null_reporters,
    COUNT(*) FILTER (WHERE hs_code IS NULL) AS null_products,
    COUNT(*) FILTER (WHERE flow_code IS NULL) AS null_flows,
    COUNT(*) FILTER (WHERE primary_value IS NULL) AS null_trade_values,

    COUNT(*) FILTER (WHERE primary_value < 0) AS negative_trade_values,
    COUNT(*) FILTER (WHERE primary_value = 0) AS zero_trade_values,

    CASE
        WHEN COUNT(*) = 649082
         AND COUNT(*) FILTER (WHERE year IS NULL) = 0
         AND COUNT(*) FILTER (WHERE reporter_iso IS NULL) = 0
         AND COUNT(*) FILTER (WHERE hs_code IS NULL) = 0
         AND COUNT(*) FILTER (WHERE flow_code IS NULL) = 0
         AND COUNT(*) FILTER (WHERE primary_value IS NULL) = 0
         AND COUNT(*) FILTER (WHERE primary_value < 0) = 0
         AND MIN(year) = 2015
         AND MAX(year) = 2025
         AND COUNT(DISTINCT year) = 11
        THEN 'VALIDATION PASSED'
        ELSE 'REVIEW REQUIRED'
    END AS validation_status

FROM supply_chain.fact_trade;