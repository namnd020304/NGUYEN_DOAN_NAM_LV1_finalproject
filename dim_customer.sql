-- Bước 1: Tạo bảng tạm từ dữ liệu thô (Staging)
CREATE OR REPLACE TEMP TABLE staging_customer AS
SELECT 
    user_id_db, 
    email_address, 
    device_id, 
    user_agent AS user_agent_name
FROM `dec-k20.test.summarysummary`
where collection = 'checkout_success';

-- Bước 2: Sử dụng MERGE để xử lý SCD Type 2
-- Chúng ta cần đóng (expire) bản ghi cũ và thêm bản ghi mới nếu có thay đổi
BEGIN TRANSACTION;

  -- Đóng các bản ghi cũ nếu email thay đổi
  UPDATE `dec-k20.test.dim_customer` target
  SET end_date = CURRENT_TIMESTAMP(), is_active = FALSE
  FROM staging_customer source
  WHERE target.customer_id = source.user_id_db 
    AND target.is_active = TRUE 
    AND target.email_address != source.email_address;

  -- Chèn bản ghi mới (cho cả khách mới và khách vừa đổi email)
  INSERT INTO `dec-k20.test.dim_customer` (customer_key, customer_id, email_address, device_id, user_agent_name, is_active, start_date, end_date)
  SELECT 
    FARM_FINGERPRINT(CONCAT(s.user_id_db, s.email_address, CAST(CURRENT_TIMESTAMP() AS STRING))),
    s.user_id_db, s.email_address, s.device_id, s.user_agent_name, TRUE, CURRENT_TIMESTAMP(), NULL
  FROM staging_customer s
  WHERE NOT EXISTS (
    SELECT 1 FROM `dec-k20.test.dim_customer` t 
    WHERE t.customer_id = s.user_id_db AND t.is_active = TRUE AND t.email_address = s.email_address
  );

COMMIT TRANSACTION;