# envoy-gateway-crds

![Version: 1.0.0](https://img.shields.io/badge/Version-1.0.0-informational?style=flat-square) ![Type: application](https://img.shields.io/badge/Type-application-informational?style=flat-square) ![AppVersion: v1.8.3](https://img.shields.io/badge/AppVersion-v1.8.3-informational?style=flat-square)

Envoy Gateway Custom Resource Definitions (gateway.envoyproxy.io only)

**Homepage:** <https://www.foomo.org>

## Source Code

* <https://github.com/foomo/helm-charts>

## Values

### CRDs

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| crds | object | `{"annotations":{"helm.sh/resource-policy":"keep"}}` | CRD settings |
| crds.annotations | object | `{"helm.sh/resource-policy":"keep"}` | Annotations added to every CRD. The default keeps the CRDs, and with them all custom resources, when the release is uninstalled. |
| crds.annotations."helm.sh/resource-policy" | string | `"keep"` | Keep the CRDs on uninstall |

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
