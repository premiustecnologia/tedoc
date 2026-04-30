-- ------------------------------------------------------    
--  Coluna indicativa de documentos compostos na tabela de especies e modelos
-- ------------------------------------------------------	          
ALTER TABLE siga.ex_forma_documento ADD COLUMN IS_COMPOSTO tinyint(4);
ALTER TABLE siga.ex_modelo ADD COLUMN IS_COMPOSTO tinyint(4);
