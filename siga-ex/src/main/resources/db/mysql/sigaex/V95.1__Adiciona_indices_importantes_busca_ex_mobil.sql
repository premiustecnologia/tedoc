SET @idx_exists := (
  SELECT COUNT(*)
  FROM information_schema.STATISTICS
  WHERE TABLE_SCHEMA = 'siga'
    AND TABLE_NAME = 'ex_mobil'
    AND INDEX_NAME = 'ex_mobil_id_doc'
);

SET @ddl_idx := IF(
  @idx_exists = 0,
  'CREATE INDEX ex_mobil_id_doc ON siga.ex_mobil (id_doc)',
  'SELECT 1'
);

PREPARE stmt FROM @ddl_idx;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;
