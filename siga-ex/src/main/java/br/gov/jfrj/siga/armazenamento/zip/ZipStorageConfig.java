package br.gov.jfrj.siga.armazenamento.zip;

final class ZipStorageConfig {

	private ZipStorageConfig() {}

	static String bucket() {
		return value("STORAGE_BUCKET", "sigaex.storage.bucket", null);
	}

	static String region() {
		return value("AWS_REGION", "sigaex.storage.region", "us-east-1");
	}

	static String endpoint() {
		return value("STORAGE_ENDPOINT", "sigaex.storage.endpoint", null);
	}

	static String accessKey() {
		return value("STORAGE_ACCESS_KEY", "sigaex.storage.access_key", null);
	}

	static String secretKey() {
		return value("STORAGE_SECRET_KEY", "sigaex.storage.secret_key", null);
	}

	static String keyPrefix() {
		String prefix = value("STORAGE_PREFIX", "sigaex.storage.prefix", "");
		if (prefix == null) {
			return "";
		}
		prefix = prefix.trim();
		if (prefix.startsWith("/")) {
			prefix = prefix.substring(1);
		}
		if (!prefix.isEmpty() && !prefix.endsWith("/")) {
			prefix = prefix + "/";
		}
		return prefix;
	}

	private static String value(String envName, String syspropName, String defaultValue) {
		String sys = System.getProperty(syspropName);
		if (sys != null && !sys.trim().isEmpty()) {
			return sys.trim();
		}
		String env = System.getenv(envName);
		if (env != null && !env.trim().isEmpty()) {
			return env.trim();
		}
		return defaultValue;
	}
}
