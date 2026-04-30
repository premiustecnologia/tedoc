UPDATE corporativo.cp_marcador
SET grupo_marcador = 12
WHERE grupo_marcador IS NULL;

UPDATE corporativo.cp_marcador
SET his_ativo = 1
WHERE his_ativo IS NULL;
