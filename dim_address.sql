{{ config(materialized='table') }}


SELECT DISTINCT
    FARM_FINGERPRINT(CONCAT(ip, city, region)) AS address_key,
    ip AS ip_address,
    city AS city_name,
    region AS region_name,
    country_short AS country_short_code
FROM {{ source('raw_data', 'summarysummary') }} -- Bảng chứa dữ liệu từ user_ip.txt 
WHERE NOT EXISTS (
    SELECT 1 FROM `dec-k20.test.dim_address` t WHERE t.address_key = FARM_FINGERPRINT(CONCAT(ip, city, region))
);