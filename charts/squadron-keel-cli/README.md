# squadron-keel-cli

![Version: 0.1.0](https://img.shields.io/badge/Version-0.1.0-informational?style=flat-square) ![Type: application](https://img.shields.io/badge/Type-application-informational?style=flat-square) ![AppVersion: 0.1.0](https://img.shields.io/badge/AppVersion-0.1.0-informational?style=flat-square)

Squadron Keel CLI Chart, runs one keel.CLI image as deployments, statefulsets, cronjobs and helm hook jobs with shared config

**Homepage:** <https://www.foomo.org>

Replaces `squadron-keel-server` and `squadron-keel-cronjob`, see [MIGRATION.md](MIGRATION.md).

## Concept

The app builds one image with [`keel.CLI`](https://github.com/foomo/keel/tree/main/examples/cli). Every workload of a release runs this image, and the **entry key is the keel command**: `deployments.server` runs `args: [server]`, `cronJobs.reindex` runs `args: [reindex]`. Set `args` to change it, `args: []` to fall back to `KEEL_COMMAND` or the default command.

| Values | Renders |
|---|---|
| `deployments.<cmd>` | Deployment, plus `service`, `autoscaling`, `podDisruptionBudget`, `serviceMonitor` sub blocks |
| `statefulSets.<cmd>` | StatefulSet with `volumeClaimTemplates`, plus the same sub blocks |
| `cronJobs.<cmd>` | CronJob, `schedule` required |
| `jobs.<cmd>` | Helm hook Job, `hooks` required, e.g. `[pre-install, pre-upgrade]` |
| `configMaps`, `secrets`, `serviceAccounts`, `persistentVolumeClaims`, `networkPolicies`, `httpRoutes`, `ingresses` | One resource per key |
| `extraObjects` | Raw manifests |

Resources are named `<fullname>-<key>`; set `fullnameOverride` on an entry to change it. Strings in entries are rendered with `tpl`, so reference other resources by name, e.g. `'{{ include "keel.fullname" . }}-db'`. A literal `{{` in a value must be escaped, except in `data`, `stringData` and `binaryData` of `configMaps` and `secrets`, which are not rendered.

## Sharing config

Each workload entry is merged over `defaults.all` and `defaults.<kind>`, entry wins:

```yaml
defaults:
  all:                     # every workload
    env:
      DB_HOST: postgres
    envFrom:
      app: {secretRef: {name: app}}
  cronJobs:                # every cronjob
    resources: {requests: {cpu: 50m}}
deployments:
  server:
    ports: {http: 8080}
    service:
      ports: {http: 8080}
cronJobs:
  reindex:
    schedule: '0 3 * * *'
    env:
      LOG_LEVEL: debug     # overrides only this env var
```

- Maps merge deeply, lists replace. List-shaped fields are maps keyed by name: `env`, `envFrom`, `ports`, `volumes`, `volumeMounts`, `initContainers`, `sidecars`, `volumeClaimTemplates`, `service.ports`.
- Remove an inherited map entry with `enabled: false`, e.g. `env: {LOG_MODE: {enabled: false}}`. A `null` entry is skipped too.
- `env` values are strings, numbers or `{valueFrom: ...}`. `envFrom` values are an envFrom object or a Secret name. `volumeMounts` values are a mount path or a volumeMount object.
- `initContainers` and `sidecars` run the chart image with args `[<name>]` and inherit the workload's `env`, `envFrom`, `volumeMounts` and `securityContext`. They do not inherit the workload's `image`. Set `image` (and `inherit: false`) for a container from another image; it then gets no default args.
- Sidecars are native sidecars (Kubernetes 1.29+). They do not inherit `SERVICE_*` env vars, so keel does not start the main container's services on the same ports again. The sidecar code must move its healthz port off 9400, e.g. `service.DefaultHTTPHealthzAddr = ":9401"`.
- A workload with its own `image` also gets no default args.

## Overriding manifests

Anything the values do not cover is set per entry with `merge` (deep map merge) and `patch` (RFC 6902 JSON patch) on the rendered manifest. Sub blocks (`service`, `autoscaling`, `podDisruptionBudget`, `serviceMonitor`) have their own `merge` and `patch`.

```yaml
jobs:
  migrate:
    hooks: [pre-install, pre-upgrade]
    merge:
      spec:
        activeDeadlineSeconds: 600
    patch:
      - op: add
        path: /spec/template/spec/containers/0/env/-
        value: {name: MIGRATE_LOCK, value: "true"}
```

## Secrets and ConfigMaps in hook jobs

Helm runs `pre-*` hooks before it creates or updates regular resources: a `pre-install` job finds no chart-managed ConfigMap or Secret, a `pre-upgrade` job sees the previous values.

Prefer secrets managed outside the release (e.g. External Secrets) and reference them with `envFrom` or `volumes`. If the chart must manage them, set `hook: true` on the `configMaps` or `secrets` entry. It is then created as a `pre-install,pre-upgrade,pre-rollback` hook with weight `-10`, before the jobs. Note:

- Helm does not track hook resources: `helm uninstall` and removing the entry from values do not delete them.
- Set `hook` on new resources only. Toggling it on an existing resource moves it between release-managed and hook-managed, and Helm may delete it during that upgrade.

Pod templates carry a `checksum/config` annotation over all chart-managed configMaps and secrets, so workloads restart when they change.

## Labels

Workload pods are selected by `app.kubernetes.io/name: <resource name>` and `app.kubernetes.io/instance: <release>`. Override with `selectorLabels` on the entry, e.g. to keep the selector of an existing Deployment. Keys of `deployments` and `statefulSets` must not repeat in any other workload kind.

## Source Code

* <https://github.com/foomo/helm-charts>
* <https://github.com/foomo/keel>

## Values

### Config

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| configMaps | object | `{}` | ConfigMaps by key, named `<fullname>-<key>`; `hook: true` creates them as pre-install/pre-upgrade/pre-rollback hook |
| secrets | object | `{}` | Secrets by key, named `<fullname>-<key>`; prefer externally managed secrets; `hook: true` as for configMaps |

### Workloads

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| cronJobs | object | `{}` | CronJobs by keel command name, see README |
| deployments | object | `{}` | Deployments by keel command name, see README |
| jobs | object | `{}` | Helm hook Jobs by keel command name, see README |
| statefulSets | object | `{}` | StatefulSets by keel command name, see README |

### Defaults

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| defaults.all.automountServiceAccountToken | bool | `false` | Mount the service account token |
| defaults.all.env | object | `{"LOG_DISABLE_CALLER":"false","LOG_LEVEL":"info","LOG_MODE":"prod","OTEL_ENABLED":"false","OTEL_EXPORTER_OTLP_ENDPOINT":"http://alloy:4317","OTEL_EXPORTER_OTLP_INSECURE":"true","OTEL_GORM_ENABLED":"true","OTEL_GORM_SQL_PARAMETERS_ENABLED":"false","OTEL_GOTSRPC_ENABLED":"true","OTEL_GOTSRPC_PAYLOAD_ATTRIBUTE_DISABLED":"true","OTEL_MONGO_COMMAND_ATTRIBUTE_DISABLED":"true","OTEL_MONGO_ENABLED":"true","OTEL_PROFILE_BLOCK_ENABLED":"false","OTEL_PROFILE_MUTEX_ENABLED":"false","OTEL_SERVICE_NAME":"{{ .Release.Name }}","OTEL_SERVICE_NAMESPACE":"{{ .Release.Namespace }}","OTEL_TRACE_RATIO":"1","PYROSCOPE_ADHOC_SERVER_ADDRESS":"http://pyroscope:4040"}` | Env vars by name, value is a string or an object with `value` or `valueFrom` |
| defaults.all.envFrom | object | `{}` | envFrom sources by any key, e.g. `{app: {secretRef: {name: app}}}` |
| defaults.all.initContainers | object | `{}` | Init containers by name, running the chart image with args `[<name>]` and the workload's env, envFrom, volumeMounts and securityContext, e.g. `{init: {}}` |
| defaults.all.podSecurityContext | object | `{"fsGroup":1001,"runAsGroup":1001,"runAsNonRoot":true,"runAsUser":1001,"seccompProfile":{"type":"RuntimeDefault"}}` | Pod security context |
| defaults.all.securityContext | object | `{"allowPrivilegeEscalation":false,"capabilities":{"drop":["ALL"]},"readOnlyRootFilesystem":true}` | Container security context |
| defaults.all.sidecars | object | `{}` | Native sidecars (Kubernetes 1.29+) by name, like `initContainers` with `restartPolicy: Always`, e.g. `{sidecar: {}}` |
| defaults.all.volumeMounts | object | `{"tmp":"/tmp"}` | Volume mounts by key, value is the mount path or a volumeMount object (`name` defaults to the key) |
| defaults.all.volumes | object | `{"tmp":{"emptyDir":{}}}` | Pod volumes by name, value is the volume source |
| defaults.cronJobs | object | `{"backoffLimit":0,"concurrencyPolicy":"Forbid","failedJobsHistoryLimit":1,"restartPolicy":"Never","successfulJobsHistoryLimit":1,"timeZone":"Europe/Berlin"}` | Defaults for cronJobs |
| defaults.deployments | object | `{"env":{"SERVICE_HEALTHZ_ENABLED":"true","SERVICE_PPROF_ENABLED":"false","SERVICE_PROMETHEUS_ENABLED":"true","SERVICE_README_ENABLED":"false","SERVICE_VIPER_ENABLED":"true","SERVICE_ZAP_ENABLED":"true"},"livenessProbe":{"httpGet":{"path":"/healthz/liveness","port":"healthz"}},"ports":{"healthz":9400,"prometheus":9200,"viper":9300,"zap":9100},"readinessProbe":{"httpGet":{"path":"/healthz/readiness","port":"healthz"}},"replicas":1,"service":{"enabled":true,"ports":{"prometheus":9200},"type":"ClusterIP"},"startupProbe":{"httpGet":{"path":"/healthz/startup","port":"healthz"}}}` | Defaults for deployments |
| defaults.jobs | object | `{"backoffLimit":0,"deletePolicy":"before-hook-creation","restartPolicy":"Never","weight":0}` | Defaults for jobs |
| defaults.statefulSets | object | `{"env":{"SERVICE_HEALTHZ_ENABLED":"true","SERVICE_PPROF_ENABLED":"false","SERVICE_PROMETHEUS_ENABLED":"true","SERVICE_README_ENABLED":"false","SERVICE_VIPER_ENABLED":"true","SERVICE_ZAP_ENABLED":"true"},"livenessProbe":{"httpGet":{"path":"/healthz/liveness","port":"healthz"}},"ports":{"healthz":9400,"prometheus":9200,"viper":9300,"zap":9100},"readinessProbe":{"httpGet":{"path":"/healthz/readiness","port":"healthz"}},"replicas":1,"service":{"enabled":true,"ports":{"prometheus":9200},"type":"ClusterIP"},"startupProbe":{"httpGet":{"path":"/healthz/startup","port":"healthz"}}}` | Defaults for statefulSets |

### Resources

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| extraObjects | object | `{}` | Extra manifests by key, as object or string, rendered with `tpl` |
| httpRoutes | object | `{}` | HTTPRoutes by key, other fields are the route spec |
| ingresses | object | `{}` | Ingresses by key, other fields are the ingress spec |
| networkPolicies | object | `{}` | NetworkPolicies by key, other fields are the policy spec, `podSelector` defaults to all pods of the release |
| persistentVolumeClaims | object | `{}` | PersistentVolumeClaims by key, named `<fullname>-<key>`, other fields are the claim spec |
| serviceAccounts | object | `{}` | ServiceAccounts by key, named `<fullname>-<key>` |

### General

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| fullnameOverride | string | `""` | Overrides the full name, resource names are `<fullname>-<key>` |
| nameOverride | string | `""` | Overrides the chart name |
| namespaceOverride | string | `""` | Overrides the namespace |

### Global

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| global.foomo.squadron.fleet | string | `""` | Squadron fleet name |
| global.foomo.squadron.name | string | `""` | Squadron name |
| global.foomo.squadron.unit | string | `""` | Squadron unit name |

### Image

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| image.pullPolicy | string | `"IfNotPresent"` | Image pull policy |
| image.pullSecrets | list | `[]` | Image pull secrets, e.g. `[{name: registry}]` |
| image.repository | string | `""` | Image repository |
| image.tag | string | `""` | Image tag |
