SET @col_exists := (
  SELECT COUNT(*)
  FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = 'corporativo'
    AND TABLE_NAME = 'dp_lotacao'
    AND COLUMN_NAME = 'UNIDADE_RECEPTORA'
);

SET @ddl := IF(
  @col_exists = 0,
  'ALTER TABLE corporativo.dp_lotacao ADD COLUMN UNIDADE_RECEPTORA BOOLEAN NOT NULL DEFAULT FALSE',
  'SELECT 1'
);

PREPARE stmt FROM @ddl;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;
