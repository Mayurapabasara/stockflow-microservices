# Kafka deployment assets

Kafka uses the official container defaults and the `stockflow` Kubernetes ConfigMap exposes its bootstrap address as `KAFKA_BOOTSTRAP_SERVERS`. Add broker-specific TLS or SASL configuration here when operating a self-managed production cluster. Do not commit broker passwords or certificates.
