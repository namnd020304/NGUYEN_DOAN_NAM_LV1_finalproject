{{ config(materialized='incremental', unique_key='customer_key') }}

SELECT 
    FARM_FINGERPRINT(CONCAT(user_id_db, email_address)) AS customer_key,
    user_id_db AS customer_id,
    email_address,
    device_id,
    user_agent AS user_agent_name,
    TRUE AS is_active,
    CURRENT_TIMESTAMP() AS start_date
FROM {{ source('raw_data', 'summarysummary') }}
WHERE collection = 'checkout_success'
  AND user_id_db IS NOT NULL