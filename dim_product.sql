{{ config(materialized='table') }}

SELECT DISTINCT
    FARM_FINGERPRINT(CONCAT(CAST(p.product_id AS STRING), COALESCE(s.option_label, ''), COALESCE(s.value_label, ''))) AS product_key,
    p.product_id,
    CAST(s.option_id AS STRING) AS category_id, 
    CAST(s.value_id AS STRING) AS collection_id,
    s.option_label AS option_name,
    s.value_label AS value_name
FROM {{ source('raw_data', 'summarysummary') }} r, 
     UNNEST(r.cart_products) p, 
     UNNEST(p.option) AS s