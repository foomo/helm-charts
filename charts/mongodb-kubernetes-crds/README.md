# mongodb-kubernetes-crds

![Version: 1.0.0](https://img.shields.io/badge/Version-1.0.0-informational?style=flat-square) ![Type: application](https://img.shields.io/badge/Type-application-informational?style=flat-square) ![AppVersion: 1.10.0](https://img.shields.io/badge/AppVersion-1.10.0-informational?style=flat-square)

MongoDB Controllers for Kubernetes Custom Resource Definitions

**Homepage:** <https://www.foomo.org>

## Source Code

* <https://github.com/foomo/helm-charts>

## Values

### CRDs

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| crds | object | `{"annotations":{"helm.sh/resource-policy":"keep"},"createClusterMongoDBRole":true,"createMongoDB":true,"createMongoDBCommunity":true,"createMongoDBMultiCluster":true,"createMongoDBOpsManager":true,"createMongoDBSearch":true,"createMongoDBUser":true,"createVoyageAI":true}` | CRD settings |
| crds.annotations | object | `{"helm.sh/resource-policy":"keep"}` | Annotations added to every CRD. The default keeps the CRDs, and with them all custom resources, when the release is uninstalled. |
| crds.annotations."helm.sh/resource-policy" | string | `"keep"` | Keep the CRDs on uninstall |
| crds.createClusterMongoDBRole | bool | `true` | Install the ClusterMongoDBRole CRD. Disable only if the operator does not watch it (operator.watchedResources, operator.enableClusterMongoDBRoles, multiCluster) |
| crds.createMongoDB | bool | `true` | Install the MongoDB CRD. Disable only if the operator does not watch it (operator.watchedResources, operator.enableClusterMongoDBRoles, multiCluster) |
| crds.createMongoDBCommunity | bool | `true` | Install the MongoDBCommunity CRD. Disable only if the operator does not watch it (operator.watchedResources, operator.enableClusterMongoDBRoles, multiCluster) |
| crds.createMongoDBMultiCluster | bool | `true` | Install the MongoDBMultiCluster CRD. Disable only if the operator does not watch it (operator.watchedResources, operator.enableClusterMongoDBRoles, multiCluster) |
| crds.createMongoDBOpsManager | bool | `true` | Install the MongoDBOpsManager CRD. Disable only if the operator does not watch it (operator.watchedResources, operator.enableClusterMongoDBRoles, multiCluster) |
| crds.createMongoDBSearch | bool | `true` | Install the MongoDBSearch CRD. Disable only if the operator does not watch it (operator.watchedResources, operator.enableClusterMongoDBRoles, multiCluster) |
| crds.createMongoDBUser | bool | `true` | Install the MongoDBUser CRD. Disable only if the operator does not watch it (operator.watchedResources, operator.enableClusterMongoDBRoles, multiCluster) |
| crds.createVoyageAI | bool | `true` | Install the VoyageAI CRD. Disable only if the operator does not watch it (operator.watchedResources, operator.enableClusterMongoDBRoles, multiCluster) |

### General

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| extraObjects | object | `{}` | Extra k8s manifests to deploy |

### Overrides

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| fullnameOverride | string | `""` | Overrides the chart's computed fullname |
| nameOverride | string | `""` | Overrides the chart's name |

### RBAC

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| rbac | object | `{"aggregate":true}` | RBAC settings |
| rbac.aggregate | bool | `true` | Create view/edit ClusterRoles that aggregate into the default view, edit and admin roles |
