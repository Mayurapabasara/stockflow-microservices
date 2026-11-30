# StockFlow on Azure

This deployment creates Azure Container Registry, Azure Kubernetes Service, Azure Database for MySQL Flexible Server, all eight StockFlow databases, and an RBAC-enabled Key Vault. It also grants the AKS kubelet identity `AcrPull` access to the registry.

Kafka, an NGINX Ingress Controller, DNS, and TLS certificates are operational dependencies and are intentionally installed separately so managed services can be selected per environment.

## Prerequisites

- Azure CLI with the Bicep command available
- `kubectl`
- An Azure subscription where you may create role assignments
- An SSH public key

Never commit a populated parameter file or Kubernetes secret. Copy the examples and keep real credentials outside source control.

## Provision Azure resources

```bash
az login
az group create --name stockflow-prod --location southeastasia
cp parameters.example.json parameters.json
az deployment group what-if --resource-group stockflow-prod --template-file main.bicep --parameters @parameters.json
az deployment group create --resource-group stockflow-prod --template-file main.bicep --parameters @parameters.json
```

Read the outputs and connect `kubectl`:

```bash
az deployment group show --resource-group stockflow-prod --name main --query properties.outputs
az aks get-credentials --resource-group stockflow-prod --name <aksClusterName>
```

## Build images

Use the `acrLoginServer` output as the image prefix. Build the frontend with a relative API base so browser requests use the Ingress host:

```bash
az acr build --registry <acrName> --image stockflow/frontend:latest --build-arg VITE_API_BASE_URL=/ frontend
az acr build --registry <acrName> --image stockflow/api-gateway:latest infrastructure/api-gateway
az acr build --registry <acrName> --image stockflow/discovery-service:latest infrastructure/discovery-service
az acr build --registry <acrName> --image stockflow/auth-service:latest services/auth-service
```

Repeat the final build for product, inventory, supplier, purchase, sales, notification, and reporting services.

The Kubernetes manifests use `stockflow/<service>:latest` as a local-development image prefix. Before an AKS deployment, replace it with `<acrLoginServer>/stockflow/<service>:latest`, or apply the manifests and use `kubectl set image` for each Deployment.

## Configure Kubernetes

1. Update `deployment/kubernetes/configmap.yml` with the `mysqlHost` output, Kafka bootstrap address, public hostname, and SMTP host.
2. Copy `secret.example.yml` to an ignored file and set the MySQL credentials, PKCS#8 JWT key pair, and mail credentials.
3. Install Kafka or configure a managed Kafka endpoint.
4. Install an NGINX Ingress Controller and configure DNS/TLS.
5. Apply namespace, configuration, secrets, workloads, services, and ingress in that order.

```bash
kubectl apply -f ../kubernetes/namespace.yml
kubectl apply -f ../kubernetes/configmap.yml
kubectl apply -f ../kubernetes/secret.yml
kubectl apply -f ../kubernetes/infrastructure/
kubectl apply -f ../kubernetes/services/ --recursive
kubectl apply -f ../kubernetes/frontend/
kubectl apply -f ../kubernetes/ingress.yml
kubectl rollout status deployment --all --namespace stockflow --timeout=10m
```

Azure MySQL requires TLS. The Kubernetes JDBC URLs use `sslMode=REQUIRED`; local defaults use non-TLS MySQL on `localhost:3306`.

## Production hardening

The example permits connections to MySQL from Azure services using the special `0.0.0.0` firewall rule. For a locked-down production environment, replace public connectivity with delegated subnets and private DNS, use the Secrets Store CSI Driver for Key Vault, pin immutable image digests, enable TLS on the Ingress, and send AKS/MySQL diagnostics to a monitored Log Analytics workspace.
