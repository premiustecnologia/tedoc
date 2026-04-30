SET @col_exists := (
  SELECT COUNT(*)
  FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = 'corporativo'
    AND TABLE_NAME = 'dp_pessoa'
    AND COLUMN_NAME = 'TRAMITAR_OUTROS_ORGAOS'
);

SET @ddl := IF(
  @col_exists = 0,
  'ALTER TABLE corporativo.dp_pessoa ADD COLUMN TRAMITAR_OUTROS_ORGAOS BOOLEAN NOT NULL DEFAULT FALSE',
  'SELECT 1'
);

PREPARE stmt FROM @ddl;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;
