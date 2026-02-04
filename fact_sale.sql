INSERT INTO `dec-k20.test.fact_sales_item` (
  sales_key, date_key, customer_key, product_key, address_key, 
  store_key, order_id, country_short_code, sales_qty, 
  original_price_amount, currency_code, exchange_rate_to_usd_amount, 
  sales_usd_amount, is_recommendation
)
WITH sales_prep AS (
  -- 1. Chuẩn bị dữ liệu từ bảng nguồn và giải phẳng giỏ hàng
  SELECT 
    s.time_stamp, s.user_id_db, s.order_id, s.store_id, s.ip, s.recommendation,
    p.product_id, p.amount, p.price, p.currency,
    o.option_label, o.value_label,
    UPPER(COALESCE(REGEXP_EXTRACT(s.current_url, r'\.([a-z]{2})(?:/|$)'), 'US')) AS country_code
  FROM `dec-k20.test.summarysummary` s, UNNEST(s.cart_products) AS p, unnest(p.option) o
  WHERE s.collection = 'checkout_success'
)
SELECT
  -- 1. sales_key
  FARM_FINGERPRINT(CONCAT(CAST(sp.time_stamp AS STRING), sp.user_id_db, CAST(sp.product_id AS STRING))) AS sales_key,
  
  -- 2. date_key
  CAST(FORMAT_TIMESTAMP('%Y%m%d', TIMESTAMP_SECONDS(sp.time_stamp)) AS INT64) AS date_key,
  
  -- 3. customer_key (Lấy từ bảng dc đã JOIN)
  dc.customer_key,
  
  -- 4. product_key
  FARM_FINGERPRINT(CONCAT(CAST(sp.product_id AS STRING), COALESCE(sp.option_label, ''), COALESCE(sp.value_label, ''))) AS product_key,
  
  -- 5. address_key (Lấy từ bảng da đã JOIN)
  da.address_key,
  
  -- 6. store_key
  FARM_FINGERPRINT(sp.store_id) AS store_key,
  
  -- 7. order_id
  sp.order_id,
  
  -- 8. country_short_code
  sp.country_code,
  
  -- 9. sales_qty
  sp.amount AS sales_qty,
  
  -- 10. original_price_amount
  CAST(sp.price AS NUMERIC) AS original_price_amount,
  
  -- 11. currency_code
  COALESCE(sp.currency, 'UNKNOWN') AS currency_code,
  
  -- 12. exchange_rate_to_usd_amount (Logic 0.5 cho NULL)
  CASE 
    WHEN sp.currency IS NULL THEN 0.5 
    ELSE COALESCE(er.exchange_rate_to_usd_amount, erg.exchange_rate_to_usd_amount, 1.0)
  END AS exchange_rate_to_usd_amount,
  
  -- 13. sales_usd_amount
  (CAST(sp.price AS NUMERIC) * sp.amount) * CASE 
      WHEN sp.currency IS NULL THEN 0.5 
      ELSE COALESCE(er.exchange_rate_to_usd_amount, erg.exchange_rate_to_usd_amount, 1.0)
    END AS sales_usd_amount,
    
  -- 14. is_recommendation
  sp.recommendation AS is_recommendation

FROM sales_prep sp
-- Join lấy Customer Key (Chỉ lấy bản ghi đang active)
LEFT JOIN `dec-k20.test.dim_customer` dc 
  ON sp.user_id_db = dc.customer_id AND dc.is_active = TRUE
-- Join lấy Address Key theo IP
LEFT JOIN `dec-k20.test.dim_address` da 
  ON sp.ip = da.ip_address
-- Join lấy Tỷ giá theo (Nước + Tiền tệ)
LEFT JOIN `dec-k20.test.dim_exchange_rate` er 
  ON sp.currency = er.currency_raw AND sp.country_code = er.country_short_code
-- Join lấy Tỷ giá theo (GLOBAL + Tiền tệ)
LEFT JOIN `dec-k20.test.dim_exchange_rate` erg 
  ON sp.currency = erg.currency_raw AND erg.country_short_code = 'GLOBAL'
-- Đảm bảo không bị nhân dòng nếu dim_address có nhiều dòng cùng IP (chọn 1)
QUALIFY ROW_NUMBER() OVER(PARTITION BY sales_key ORDER BY dc.customer_key) = 1;