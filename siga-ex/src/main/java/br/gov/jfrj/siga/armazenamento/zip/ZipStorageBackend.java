package br.gov.jfrj.siga.armazenamento.zip;

import br.gov.jfrj.siga.ex.ExArquivoFilesystem;

interface ZipStorageBackend {
	byte[] read(ExArquivoFilesystem exArquivo);
	void write(ExArquivoFilesystem exArquivo, byte[] zipBytes);
	void delete(ExArquivoFilesystem exArquivo);
}
