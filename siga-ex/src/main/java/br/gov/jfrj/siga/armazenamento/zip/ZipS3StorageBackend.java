package br.gov.jfrj.siga.armazenamento.zip;

import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.nio.file.Path;
import java.nio.file.Paths;

import org.jboss.logging.Logger;

import com.amazonaws.ClientConfiguration;
import com.amazonaws.auth.AWSCredentialsProvider;
import com.amazonaws.auth.AWSStaticCredentialsProvider;
import com.amazonaws.auth.BasicAWSCredentials;
import com.amazonaws.auth.DefaultAWSCredentialsProviderChain;
import com.amazonaws.client.builder.AwsClientBuilder.EndpointConfiguration;
import com.amazonaws.services.s3.AmazonS3;
import com.amazonaws.services.s3.AmazonS3ClientBuilder;
import com.amazonaws.services.s3.model.AmazonS3Exception;
import com.amazonaws.services.s3.model.GetObjectRequest;
import com.amazonaws.services.s3.model.ObjectMetadata;
import com.amazonaws.services.s3.model.S3Object;

import br.gov.jfrj.siga.base.AplicacaoException;
import br.gov.jfrj.siga.ex.ExArquivoFilesystem;

final class ZipS3StorageBackend implements ZipStorageBackend {

	private static final Logger log = Logger.getLogger(ZipS3StorageBackend.class);
	private static final int CODIGO_ERRO_ZIP_SERVICO = 1050;
	private static final Path KEY_BASE = Paths.get("");

	private final String bucket;
	private final String keyPrefix;
	private final AmazonS3 s3Client;

	ZipS3StorageBackend() {
		this.bucket = ZipStorageConfig.bucket();
		if (this.bucket == null || this.bucket.trim().isEmpty()) {
			throw new AplicacaoException("STORAGE_BUCKET/sigaex.storage.bucket nao configurado para provider S3");
		}
		this.keyPrefix = ZipStorageConfig.keyPrefix();
		this.s3Client = buildClient();
	}

	@Override
	public byte[] read(ExArquivoFilesystem exArquivo) {
		String key = buildObjectKey(exArquivo);
		try {
			S3Object object = s3Client.getObject(new GetObjectRequest(bucket, key));
			try (S3Object s3Object = object; ByteArrayOutputStream baos = new ByteArrayOutputStream()) {
				byte[] buffer = new byte[8192];
				int bytesRead;
				while ((bytesRead = s3Object.getObjectContent().read(buffer)) != -1) {
					baos.write(buffer, 0, bytesRead);
				}
				return baos.toByteArray();
			}
		} catch (AmazonS3Exception e) {
			if (e.getStatusCode() == 404 || "NoSuchKey".equalsIgnoreCase(e.getErrorCode())) {
				return null;
			}
			throw new AplicacaoException("Nao foi possivel ler objeto S3 do documento " + exArquivo.getId(), CODIGO_ERRO_ZIP_SERVICO, e);
		} catch (Exception e) {
			throw new AplicacaoException("Nao foi possivel ler objeto S3 do documento " + exArquivo.getId(), CODIGO_ERRO_ZIP_SERVICO, e);
		}
	}

	@Override
	public void write(ExArquivoFilesystem exArquivo, byte[] zipBytes) {
		String key = buildObjectKey(exArquivo);
		if (zipBytes == null) {
			delete(exArquivo);
			return;
		}
		try {
			ObjectMetadata metadata = new ObjectMetadata();
			metadata.setContentType(ExArquivoFilesystem.ZIP_MIME_TYPE);
			metadata.setContentLength(zipBytes.length);
			s3Client.putObject(bucket, key, new ByteArrayInputStream(zipBytes), metadata);
		} catch (Exception e) {
			throw new AplicacaoException("Nao foi possivel gravar objeto S3 do documento " + exArquivo.getId(), CODIGO_ERRO_ZIP_SERVICO, e);
		}
	}

	@Override
	public void delete(ExArquivoFilesystem exArquivo) {
		String key = buildObjectKey(exArquivo);
		try {
			s3Client.deleteObject(bucket, key);
		} catch (Exception e) {
			throw new AplicacaoException("Nao foi possivel apagar objeto S3 do documento " + exArquivo.getId(), CODIGO_ERRO_ZIP_SERVICO, e);
		}
	}

	private String buildObjectKey(ExArquivoFilesystem exArquivo) {
		String relative = exArquivo.getPathConteudo(KEY_BASE).toString().replace('\\', '/');
		if (relative.startsWith("/")) {
			relative = relative.substring(1);
		}
		return keyPrefix + relative;
	}

	private AmazonS3 buildClient() {
		AmazonS3ClientBuilder builder = AmazonS3ClientBuilder.standard();
		builder.withPathStyleAccessEnabled(true);
		builder.withClientConfiguration(new ClientConfiguration());

		String endpoint = ZipStorageConfig.endpoint();
		String region = ZipStorageConfig.region();
		String accessKey = ZipStorageConfig.accessKey();
		String secretKey = ZipStorageConfig.secretKey();

		if (endpoint != null && !endpoint.trim().isEmpty()) {
			builder.withEndpointConfiguration(new EndpointConfiguration(endpoint, region));
			builder.withPathStyleAccessEnabled(true);
		} else {
			builder.withRegion(region);
		}

		AWSCredentialsProvider credentialsProvider;
		if (accessKey != null && !accessKey.isEmpty() && secretKey != null && !secretKey.isEmpty()) {
			credentialsProvider = new AWSStaticCredentialsProvider(
					new BasicAWSCredentials(accessKey, secretKey));
		} else {
			credentialsProvider = DefaultAWSCredentialsProviderChain.getInstance();
		}
		builder.withCredentials(credentialsProvider);

		AmazonS3 client = builder.build();
		log.infof("Zip storage configurado para S3. bucket=%s endpoint=%s region=%s prefix=%s",
				bucket,
				endpoint == null ? "aws-default" : endpoint,
				region,
				keyPrefix);
		return client;
	}
}
