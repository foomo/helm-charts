# envoy-gateway-crds

![Version: 0.1.0](https://img.shields.io/badge/Version-0.1.0-informational?style=flat-square) ![Type: application](https://img.shields.io/badge/Type-application-informational?style=flat-square) ![AppVersion: v1.8.3](https://img.shields.io/badge/AppVersion-v1.8.3-informational?style=flat-square)

Envoy Gateway Custom Resource Definitions (gateway.envoyproxy.io only)

**Homepage:** <https://www.foomo.org>

## Source Code

* <https://github.com/foomo/helm-charts>

## Values

### CRDs

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| crds | object | `{"annotations":{"helm.sh/resource-policy":"keep"},"createBackend":true,"createBackendTrafficPolicy":true,"createClientTrafficPolicy":true,"createEnvoyExtensionPolicy":true,"createEnvoyPatchPolicy":true,"createEnvoyProxy":true,"createHTTPRouteFilter":true,"createSecurityPolicy":true}` | CRD settings |
| crds.annotations | object | `{"helm.sh/resource-policy":"keep"}` | Annotations added to every CRD. The default keeps the CRDs, and with them all custom resources, when the release is uninstalled. |
| crds.annotations."helm.sh/resource-policy" | string | `"keep"` | Keep the CRDs on uninstall |
| crds.createBackend | bool | `true` | Install the Backend CRD. Envoy Gateway skips the matching watch when the CRD is missing |
| crds.createBackendTrafficPolicy | bool | `true` | Install the BackendTrafficPolicy CRD. Envoy Gateway skips the matching watch when the CRD is missing |
| crds.createClientTrafficPolicy | bool | `true` | Install the ClientTrafficPolicy CRD. Envoy Gateway skips the matching watch when the CRD is missing |
| crds.createEnvoyExtensionPolicy | bool | `true` | Install the EnvoyExtensionPolicy CRD. Envoy Gateway skips the matching watch when the CRD is missing |
| crds.createEnvoyPatchPolicy | bool | `true` | Install the EnvoyPatchPolicy CRD. Envoy Gateway skips the matching watch when the CRD is missing |
| crds.createEnvoyProxy | bool | `true` | Install the EnvoyProxy CRD. Envoy Gateway skips the matching watch when the CRD is missing |
| crds.createHTTPRouteFilter | bool | `true` | Install the HTTPRouteFilter CRD. Envoy Gateway skips the matching watch when the CRD is missing |
| crds.createSecurityPolicy | bool | `true` | Install the SecurityPolicy CRD. Envoy Gateway skips the matching watch when the CRD is missing |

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
