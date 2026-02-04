INSERT INTO `dec-k20.test.dim_exchange_rate` (currency_raw, country_short_code, exchange_rate_to_usd_amount, exchange_date)
SELECT currency, country, CAST(rate AS NUMERIC), CURRENT_DATE()
FROM (
  -- Nhóm 1: Các ký hiệu tiền tệ chung (GLOBAL)
  SELECT '€' AS currency, 'GLOBAL' AS country, 1.18 AS rate UNION ALL
  SELECT '£', 'GLOBAL', 1.37 UNION ALL
  SELECT 'USD $', 'GLOBAL', 1.1 UNION ALL
  
  -- Nhóm 2: Các ký hiệu dùng chung nhưng tỷ giá theo quốc gia (Sử dụng code của Việt)
  SELECT '$', 'HK', 0.13 UNION ALL     -- 1/7.6
  SELECT '$', 'USD', 1.0 UNION ALL
  SELECT 'kr', 'NO', 0.1 UNION ALL     -- Na Uy
  SELECT 'kr', 'DK', 0.16 UNION ALL    -- Đan Mạch
  SELECT 'kr', 'SE', 0.11 UNION ALL    -- Thụy Điển
  
  -- Nhóm 3: Các loại tiền tệ đặc thù khác
  SELECT 'AU $', 'AU', 0.7 UNION ALL
  SELECT 'BOB Bs', 'BO', 0.15 UNION ALL
  SELECT 'CAD $', 'CA', 0.73 UNION ALL
  SELECT 'CHF', 'CH', 1.29 UNION ALL
  SELECT 'CLP', 'CL', 0.0012 UNION ALL
  SELECT 'COP $', 'CO', 0.00028 UNION ALL
  SELECT 'CRC ₡', 'CR', 0.002 UNION ALL
  SELECT 'DOP $', 'DO', 0.016 UNION ALL
  SELECT 'Ft', 'HU', 0.0031 UNION ALL
  SELECT 'GTQ Q', 'GT', 0.13 UNION ALL
  SELECT 'HKD $', 'HK', 0.13 UNION ALL
  SELECT 'Kč', 'CZ', 0.049 UNION ALL
  SELECT 'Lei', 'MD', 0.23 UNION ALL
  SELECT 'MXN $', 'MX', 0.12 UNION ALL
  SELECT 'NZD $', 'NZ', 0.2 UNION ALL
  SELECT 'PEN S/.', 'PE', 0.15 UNION ALL
  SELECT 'R$', 'BR', 0.8 UNION ALL
  SELECT 'SGD $', 'SG', 1.15 UNION ALL
  SELECT 'UYU', 'UY', 0.5 UNION ALL
  SELECT 'kn', 'HR', 0.15 UNION ALL
  SELECT 'лв.', 'BG', 0.6043 UNION ALL
  SELECT 'د.ك.‏', 'KW', 3.25 UNION ALL
  SELECT '₫', 'VN', 0.00004 UNION ALL
  SELECT '₱', 'PH', 0.017 UNION ALL
  SELECT '₲', 'PY', 0.00015 UNION ALL
  SELECT '₹', 'IN', 0.012 UNION ALL
  SELECT '₺', 'TR', 0.023 UNION ALL
  SELECT '￥', 'JP', 0.0063
);