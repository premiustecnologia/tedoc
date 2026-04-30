SET @col_exists := (
  SELECT COUNT(*)
  FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = 'corporativo'
    AND TABLE_NAME = 'dp_pessoa'
    AND COLUMN_NAME = 'VISIVEL_TRAMITACAO'
);

SET @ddl := IF(
  @col_exists = 0,
  'ALTER TABLE corporativo.dp_pessoa ADD COLUMN VISIVEL_TRAMITACAO BOOLEAN NOT NULL DEFAULT TRUE',
  'SELECT 1'
);

PREPARE stmt FROM @ddl;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;
