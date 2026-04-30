SET @col_exists := (
  SELECT COUNT(*)
  FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = 'corporativo'
    AND TABLE_NAME = 'cp_orgao_usuario'
    AND COLUMN_NAME = 'HIS_ID_INI'
);

SET @ddl := IF(
  @col_exists = 0,
  'ALTER TABLE corporativo.cp_orgao_usuario ADD COLUMN HIS_ID_INI BIGINT',
  'SELECT 1'
);

PREPARE stmt FROM @ddl;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

UPDATE corporativo.cp_orgao_usuario
SET HIS_ID_INI = ID_ORGAO_USU
WHERE HIS_ID_INI IS NULL;
