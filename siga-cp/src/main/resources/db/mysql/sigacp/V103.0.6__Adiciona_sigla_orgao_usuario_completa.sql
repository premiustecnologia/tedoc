SET @col_exists := (
  SELECT COUNT(*)
  FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = 'corporativo'
    AND TABLE_NAME = 'cp_orgao_usuario'
    AND COLUMN_NAME = 'SIGLA_ORGAO_USU_COMPLETA'
);

SET @ddl := IF(
  @col_exists = 0,
  'ALTER TABLE corporativo.cp_orgao_usuario ADD COLUMN SIGLA_ORGAO_USU_COMPLETA VARCHAR(32)',
  'SELECT 1'
);

PREPARE stmt FROM @ddl;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

UPDATE corporativo.cp_orgao_usuario
SET SIGLA_ORGAO_USU_COMPLETA = 'ZZZ'
WHERE ID_ORGAO_USU = 999999999
  AND (SIGLA_ORGAO_USU_COMPLETA IS NULL OR SIGLA_ORGAO_USU_COMPLETA = '');
