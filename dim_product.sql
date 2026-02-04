INSERT INTO `dec-k20.test.dim_product` (product_key, product_id, category_id, collection_id, option_name, value_name)
SELECT DISTINCT
    FARM_FINGERPRINT(CONCAT(CAST(s.option_id AS STRING), COALESCE(s.option_label, ''), COALESCE(s.value_label, ''))) AS product_key,
    p.product_id,
    -- Ép kiểu từ INT64 sang STRING để khớp với bảng dim_product
    CAST(s.option_id AS STRING) AS category_id, 
    CAST(s.value_id AS STRING) AS collection_id,
    s.option_label AS option_name,
    s.value_label AS value_name
FROM `dec-k20.test.summarysummary` r, unnest(r.cart_products) p, UNNEST(p.option) AS s
WHERE NOT EXISTS (
    SELECT 1 FROM `dec-k20.test.dim_product` t WHERE t.product_key = FARM_FINGERPRINT(CAST(p.product_id AS STRING))
);