UPDATE corporativo.cp_orgao_usuario
SET cod_orgao_usu = id_orgao_usu
WHERE cod_orgao_usu IS NULL;

ALTER TABLE corporativo.cp_orgao_usuario
MODIFY COLUMN cod_orgao_usu INT UNSIGNED NOT NULL;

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

SET @idx_exists := (
  SELECT COUNT(*)
  FROM information_schema.STATISTICS
  WHERE TABLE_SCHEMA = 'corporativo'
    AND TABLE_NAME = 'cp_orgao_usuario'
    AND INDEX_NAME = 'cp_orgao_usuario_cod_orgao_usu_his_ativo_uq'
);

SET @ddl_idx := IF(
  @idx_exists = 0,
  'CREATE UNIQUE INDEX cp_orgao_usuario_cod_orgao_usu_his_ativo_uq ON corporativo.cp_orgao_usuario (cod_orgao_usu, his_ativo)',
  'SELECT 1'
);

PREPARE stmt2 FROM @ddl_idx;
EXECUTE stmt2;
DEALLOCATE PREPARE stmt2;
