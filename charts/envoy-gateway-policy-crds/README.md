# envoy-gateway-policy-crds

![Version: 0.2.0](https://img.shields.io/badge/Version-0.2.0-informational?style=flat-square) ![Type: application](https://img.shields.io/badge/Type-application-informational?style=flat-square) ![AppVersion: v1.10.1](https://img.shields.io/badge/AppVersion-v1.10.1-informational?style=flat-square)

Envoy Gateway policy Custom Resource Definitions (BackendTrafficPolicy, ClientTrafficPolicy, EnvoyExtensionPolicy, EnvoyPatchPolicy, SecurityPolicy)

**Homepage:** <https://www.foomo.org>

## Source Code

* <https://github.com/foomo/helm-charts>

## Values

### CRDs

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| crds | object | `{"annotations":{"helm.sh/resource-policy":"keep"},"createBackendTrafficPolicy":true,"createClientTrafficPolicy":true,"createEnvoyExtensionPolicy":true,"createEnvoyPatchPolicy":true,"createSecurityPolicy":true}` | CRD settings |
| crds.annotations | object | `{"helm.sh/resource-policy":"keep"}` | Annotations added to every CRD. The default keeps the CRDs, and with them all custom resources, when the release is uninstalled. |
| crds.annotations."helm.sh/resource-policy" | string | `"keep"` | Keep the CRDs on uninstall |
| crds.createBackendTrafficPolicy | bool | `true` | Install the BackendTrafficPolicy CRD. Envoy Gateway skips the matching watch when the CRD is missing |
| crds.createClientTrafficPolicy | bool | `true` | Install the ClientTrafficPolicy CRD. Envoy Gateway skips the matching watch when the CRD is missing |
| crds.createEnvoyExtensionPolicy | bool | `true` | Install the EnvoyExtensionPolicy CRD. Envoy Gateway skips the matching watch when the CRD is missing |
| crds.createEnvoyPatchPolicy | bool | `true` | Install the EnvoyPatchPolicy CRD. Envoy Gateway skips the matching watch when the CRD is missing |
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
