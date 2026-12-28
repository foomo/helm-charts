# envoy-gateway-crds

![Version: 0.2.0](https://img.shields.io/badge/Version-0.2.0-informational?style=flat-square) ![Type: application](https://img.shields.io/badge/Type-application-informational?style=flat-square) ![AppVersion: v1.10.1](https://img.shields.io/badge/AppVersion-v1.10.1-informational?style=flat-square)

Envoy Gateway core Custom Resource Definitions (Backend, EnvoyProxy, HTTPRouteFilter)

**Homepage:** <https://www.foomo.org>

## Source Code

* <https://github.com/foomo/helm-charts>

## Values

### CRDs

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| crds | object | `{"annotations":{"helm.sh/resource-policy":"keep"},"createBackend":true,"createEnvoyProxy":true,"createHTTPRouteFilter":true}` | CRD settings |
| crds.annotations | object | `{"helm.sh/resource-policy":"keep"}` | Annotations added to every CRD. The default keeps the CRDs, and with them all custom resources, when the release is uninstalled. |
| crds.annotations."helm.sh/resource-policy" | string | `"keep"` | Keep the CRDs on uninstall |
| crds.createBackend | bool | `true` | Install the Backend CRD. Envoy Gateway skips the matching watch when the CRD is missing |
| crds.createEnvoyProxy | bool | `true` | Install the EnvoyProxy CRD. Envoy Gateway skips the matching watch when the CRD is missing |
| crds.createHTTPRouteFilter | bool | `true` | Install the HTTPRouteFilter CRD. Envoy Gateway skips the matching watch when the CRD is missing |

### General

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| extraObjects | object | `{}` | Extra k8s manifests to deploy |

### Overrides

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| fullnameOverride | string | `""` | Overrides the chart's computed fullname |
| nameOverride | string | `""` | Overrides the chart's name |
