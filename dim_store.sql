INSERT INTO `dec-k20.test.dim_store` (store_key, store_id, store_name, is_active)
SELECT DISTINCT
    FARM_FINGERPRINT(store_id) AS store_key,
    store_id,
    CONCAT('Store ', store_id) AS store_name, -- Tạm thời đặt tên theo ID
    TRUE AS is_active
FROM `dec-k20.test.summarysummary`
WHERE store_id IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM `dec-k20.test.dim_store` t WHERE t.store_id = store_id
  );