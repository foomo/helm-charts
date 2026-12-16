# external-secrets-crds

![Version: 1.0.0](https://img.shields.io/badge/Version-1.0.0-informational?style=flat-square) ![Type: application](https://img.shields.io/badge/Type-application-informational?style=flat-square) ![AppVersion: v2.9.0](https://img.shields.io/badge/AppVersion-v2.9.0-informational?style=flat-square)

External Secrets Operator Custom Resource Definitions

**Homepage:** <https://www.foomo.org>

## Source Code

* <https://github.com/foomo/helm-charts>

## Values

### CRDs

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| crds | object | `{"annotations":{"helm.sh/resource-policy":"keep"},"createClusterExternalSecret":true,"createClusterGenerator":true,"createClusterPushSecret":true,"createClusterSecretStore":true,"createPushSecret":true,"createSecretStore":true,"generators":{"ACRAccessToken":true,"BeyondtrustWorkloadCredentialsDynamicSecret":true,"CloudsmithAccessToken":true,"ECRAuthorizationToken":true,"Fake":true,"GCRAccessToken":true,"GithubAccessToken":true,"GitlabDeployToken":true,"Grafana":true,"MFA":true,"Password":true,"QuayAccessToken":true,"SSHKey":true,"STSSessionToken":true,"UUID":true,"VaultDynamicSecret":true,"Webhook":true}}` | CRD settings |
| crds.annotations | object | `{"helm.sh/resource-policy":"keep"}` | Annotations added to every CRD. The default keeps the CRDs, and with them all custom resources, when the release is uninstalled. |
| crds.annotations."helm.sh/resource-policy" | string | `"keep"` | Keep the CRDs on uninstall |
| crds.createClusterExternalSecret | bool | `true` | Install the ClusterExternalSecret CRD |
| crds.createClusterGenerator | bool | `true` | Install the ClusterGenerator CRD |
| crds.createClusterPushSecret | bool | `true` | Install the ClusterPushSecret CRD |
| crds.createClusterSecretStore | bool | `true` | Install the ClusterSecretStore CRD |
| crds.createPushSecret | bool | `true` | Install the PushSecret CRD |
| crds.createSecretStore | bool | `true` | Install the SecretStore CRD |
| crds.generators | object | `{"ACRAccessToken":true,"BeyondtrustWorkloadCredentialsDynamicSecret":true,"CloudsmithAccessToken":true,"ECRAuthorizationToken":true,"Fake":true,"GCRAccessToken":true,"GithubAccessToken":true,"GitlabDeployToken":true,"Grafana":true,"MFA":true,"Password":true,"QuayAccessToken":true,"SSHKey":true,"STSSessionToken":true,"UUID":true,"VaultDynamicSecret":true,"Webhook":true}` | Install the generator CRD per kind |
| crds.generators.ACRAccessToken | bool | `true` | Install the ACRAccessToken generator CRD |
| crds.generators.BeyondtrustWorkloadCredentialsDynamicSecret | bool | `true` | Install the BeyondtrustWorkloadCredentialsDynamicSecret generator CRD |
| crds.generators.CloudsmithAccessToken | bool | `true` | Install the CloudsmithAccessToken generator CRD |
| crds.generators.ECRAuthorizationToken | bool | `true` | Install the ECRAuthorizationToken generator CRD |
| crds.generators.Fake | bool | `true` | Install the Fake generator CRD |
| crds.generators.GCRAccessToken | bool | `true` | Install the GCRAccessToken generator CRD |
| crds.generators.GithubAccessToken | bool | `true` | Install the GithubAccessToken generator CRD |
| crds.generators.GitlabDeployToken | bool | `true` | Install the GitlabDeployToken generator CRD |
| crds.generators.Grafana | bool | `true` | Install the Grafana generator CRD |
| crds.generators.MFA | bool | `true` | Install the MFA generator CRD |
| crds.generators.Password | bool | `true` | Install the Password generator CRD |
| crds.generators.QuayAccessToken | bool | `true` | Install the QuayAccessToken generator CRD |
| crds.generators.SSHKey | bool | `true` | Install the SSHKey generator CRD |
| crds.generators.STSSessionToken | bool | `true` | Install the STSSessionToken generator CRD |
| crds.generators.UUID | bool | `true` | Install the UUID generator CRD |
| crds.generators.VaultDynamicSecret | bool | `true` | Install the VaultDynamicSecret generator CRD |
| crds.generators.Webhook | bool | `true` | Install the Webhook generator CRD |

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
