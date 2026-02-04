{{ config(materialized='table') }}

WITH sales_prep AS (
  -- Giải phẳng dữ liệu giỏ hàng và xử lý country code từ URL
  SELECT 
    s.timestamp, s.user_id_db, s.order_id, s.store_id, s.ip, s.recommendation,
    p.product_id, p.amount, p.price, p.currency,
    o.option_label, o.value_label,
    UPPER(COALESCE(REGEXP_EXTRACT(s.current_url, r'\.([a-z]{2})(?:/|$)'), 'US')) AS country_code
  FROM {{ source('raw_data', 'summarysummary') }} s, 
       UNNEST(s.cart_products) AS p, 
       UNNEST(p.option) o
  WHERE s.collection = 'checkout_success'
),

final_fact AS (
  SELECT
    FARM_FINGERPRINT(CONCAT(CAST(sp.timestamp AS STRING), sp.user_id_db, CAST(sp.product_id AS STRING))) AS sales_key,
    CAST(FORMAT_TIMESTAMP('%Y%m%d', TIMESTAMP_SECONDS(sp.timestamp)) AS INT64) AS date_key,
    dc.customer_key,
    FARM_FINGERPRINT(CONCAT(CAST(sp.product_id AS STRING), COALESCE(sp.option_label, ''), COALESCE(sp.value_label, ''))) AS product_key,
    da.address_key,
    FARM_FINGERPRINT(sp.store_id) AS store_key,
    sp.order_id,
    sp.country_code AS country_short_code,
    sp.amount AS sales_qty,
    CAST(sp.price AS NUMERIC) AS original_price_amount,
    COALESCE(sp.currency, 'UNKNOWN') AS currency_code,
    
    -- Logic lấy tỷ giá
    CASE 
      WHEN sp.currency IS NULL THEN 0.5 
      ELSE COALESCE(er.exchange_rate_to_usd_amount, erg.exchange_rate_to_usd_amount, 1.0)
    END AS exchange_rate_to_usd_amount,
    
    sp.recommendation AS is_recommendation
  FROM sales_prep sp
  LEFT JOIN {{ ref('dim_customer') }} dc ON sp.user_id_db = dc.customer_id AND dc.is_active = TRUE
  LEFT JOIN {{ ref('dim_address') }} da ON sp.ip = da.ip_address
  LEFT JOIN {{ ref('dim_exchange_rate') }} er ON sp.currency = er.currency_raw AND sp.country_code = er.country_short_code
  LEFT JOIN {{ ref('dim_exchange_rate') }} erg ON sp.currency = erg.currency_raw AND erg.country_short_code = 'GLOBAL'
  QUALIFY ROW_NUMBER() OVER(PARTITION BY sales_key ORDER BY dc.customer_key) = 1
)

SELECT 
    *,
    (original_price_amount * sales_qty) * exchange_rate_to_usd_amount AS sales_usd_amount
FROM final_fact