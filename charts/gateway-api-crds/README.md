# gateway-api-crds

![Version: 1.0.0](https://img.shields.io/badge/Version-1.0.0-informational?style=flat-square) ![Type: application](https://img.shields.io/badge/Type-application-informational?style=flat-square) ![AppVersion: v1.5.1](https://img.shields.io/badge/AppVersion-v1.5.1-informational?style=flat-square)

Gateway API Custom Resource Definitions (standard channel)

**Homepage:** <https://www.foomo.org>

## Source Code

* <https://github.com/foomo/helm-charts>

## Values

### CRDs

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| crds | object | `{"annotations":{"helm.sh/resource-policy":"keep"},"createBackendTLSPolicy":true,"createGRPCRoute":true,"createListenerSet":true,"createReferenceGrant":true,"createTLSRoute":true}` | CRD settings |
| crds.annotations | object | `{"helm.sh/resource-policy":"keep"}` | Annotations added to every CRD. The default keeps the CRDs, and with them all custom resources, when the release is uninstalled. |
| crds.annotations."helm.sh/resource-policy" | string | `"keep"` | Keep the CRDs on uninstall |
| crds.createBackendTLSPolicy | bool | `true` | Install the BackendTLSPolicy CRD. Optional in the Gateway API spec; check that your controller tolerates its absence (Envoy Gateway requires it) |
| crds.createGRPCRoute | bool | `true` | Install the GRPCRoute CRD. Optional in the Gateway API spec; check that your controller tolerates its absence (Envoy Gateway requires it) |
| crds.createListenerSet | bool | `true` | Install the ListenerSet CRD. Optional in the Gateway API spec; check that your controller tolerates its absence (Envoy Gateway requires it) |
| crds.createReferenceGrant | bool | `true` | Install the ReferenceGrant CRD. Optional in the Gateway API spec; check that your controller tolerates its absence (Envoy Gateway requires it) |
| crds.createTLSRoute | bool | `true` | Install the TLSRoute CRD. Optional in the Gateway API spec; check that your controller tolerates its absence (Envoy Gateway requires it) |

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

### Safe Upgrades

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| safeUpgrades | object | `{"enabled":true}` | Gateway API safe upgrades |
| safeUpgrades.enabled | bool | `true` | Install the ValidatingAdmissionPolicy and binding that block experimental CRDs on top of standard ones and downgrades below v1.5.0 |
