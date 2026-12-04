# Migrating from squadron-keel-server / squadron-keel-cronjob

Instructions for agents and humans moving an app from `squadron-keel-server` and `squadron-keel-cronjob` to `squadron-keel-cli`. Follow the steps in order. Each step names what to change and how to check it.

Worked example: [examples/migration-old-server.yaml](examples/migration-old-server.yaml) and [examples/migration-old-cronjob.yaml](examples/migration-old-cronjob.yaml) translate to [examples/migration.yaml](examples/migration.yaml).

## 1. App: one binary, one command per workload

Requires `github.com/foomo/keel` with `keel.CLI` (keel PR #336).

1. Wrap `main` in `keel.NewCLI()`. Register the old server as `cli.AddServer(...)`.
2. Register each old cronjob as a named command: `cli.Add("reindex", "...", func(cmd *cobra.Command, args []string) error { ... })`. Use the cronjob's role as the name, lowercase, `[a-z0-9-]`.
3. Register helm hook work (migrations) as named commands too, e.g. `migrate`. Name commands after what they do, not after the hook.
4. Optional: `cli.AddInit(...)` for an init container, `cli.AddSidecar(...)` for a native sidecar. The sidecar must move its healthz port off 9400 (`service.DefaultHTTPHealthzAddr = ":9401"`).
5. Build one image. Check: `<binary> --help` lists every command; `<binary>` without args runs the server.
6. The chart passes the entry key as command: `deployments.<key>` runs `<binary> <key>`. Name the deployment entry after the server command, normally `server`. For another key, set `args: [server]` or `args: []` (no args runs the default command).

## 2. Squadron: merge units

One `squadron-keel-server` unit plus its `squadron-keel-cronjob` units become one `squadron-keel-cli` unit, named like the old server unit.

- `chart.name: squadron-keel-cli`, keep `chart.repository`.
- Old server values move to `deployments.server`, shared values to `defaults.all`.
- Each old cronjob unit becomes `cronJobs.<command>`.
- Delete the old cronjob units. Their CronJobs are removed when the old releases are uninstalled.

## 3. Map values

`<cmd>` is the entry key, i.e. the keel command (`server`, `reindex`). Put a value in `defaults.all` when every workload needs it, in `defaults.<kind>` for one kind, in the entry for one workload.

### Server chart

| Old (`squadron-keel-server`) | New (`squadron-keel-cli`) |
|---|---|
| `global.foomo.squadron.*` | same |
| `global.foomo.withDeprecatedSelectorLabels*`, `server.selectorLabelsOverride` | `deployments.<cmd>.selectorLabels` (map) |
| `nameOverride`, `fullnameOverride`, `namespaceOverride` | same; resources are named `<fullname>-<key>` |
| `image.repository`, `tag`, `pullPolicy`, `pullSecrets` | same |
| `image.recreate` | no equivalent; change a `podAnnotations` value |
| `replicas`, `revisionHistoryLimit` | `deployments.<cmd>.replicas`, `.revisionHistoryLimit` |
| `updateStrategy: X` | `deployments.<cmd>.strategy: {type: X}` |
| `ports: {name: port}` | `deployments.<cmd>.ports: {name: port}` and `deployments.<cmd>.service.ports: {name: port}` |
| `env: {K: V}` | `defaults.all.env: {K: V}` (still rendered with `tpl`) |
| `secretEnv: {K: V}` | `secrets.env.stringData: {K: V}` and `defaults.all.envFrom.env: {secretRef: {name: '{{ include "keel.fullname" . }}-env'}}` (same Secret name as before) |
| `secrets: {key: {data, stringData}}` | `secrets.key: {data, stringData}`, `volumes.key: {secret: {secretName: '{{ include "keel.fullname" . }}-key'}}`, `volumeMounts.key: {mountPath: /run/secrets/key, readOnly: true}` |
| `secretMounts: [name]` | `volumes.name: {secret: {secretName: name}}`, `volumeMounts.name: {mountPath: /run/secrets/name, readOnly: true}` |
| `configMap: {file: content}` | `configMaps.config.data: {file: content}`, `volumes.config: {configMap: {name: '{{ include "keel.fullname" . }}-config'}}`, `volumeMounts.config: {mountPath: /etc/server/config, readOnly: true}`; the ConfigMap name changes from `<fullname>` to `<fullname>-config` unless the entry sets `fullnameOverride` |
| `log.mode`, `log.level`, `log.disableCaller` | `defaults.all.env.LOG_MODE`, `LOG_LEVEL`, `LOG_DISABLE_CALLER`; for `mode: dev` also `LOG_DISABLE_STACKTRACE: 'true'` |
| `otel.enabled`, `otel.ratio`, `otel.otlp.*`, `otel.profile.*`, `otel.gorm.*`, `otel.mongo.*`, `otel.gotsrpc.*` | `defaults.all.env.OTEL_*` and `PYROSCOPE_ADHOC_SERVER_ADDRESS`, see `defaults.all.env` in values.yaml; note `otel.gorm.sqlParametersDisabled: X` is `OTEL_GORM_SQL_PARAMETERS_ENABLED: not X` |
| `keel.service.<name>.enabled` | `defaults.deployments.env.SERVICE_<NAME>_ENABLED` and `defaults.deployments.ports.<name>` (healthz 9400, prometheus 9200, viper 9300, zap 9100, pprof 6060, readme 9001) |
| `persistence.{enabled, mountPath, accessMode, size, storageClass}` | `persistentVolumeClaims.data: {accessModes: [..], resources: {requests: {storage: ..}}, storageClassName: ..}`, `volumes.data: {persistentVolumeClaim: {claimName: '{{ include "keel.fullname" . }}-data'}}`, `volumeMounts.data: <mountPath>` (same PVC name as before) |
| `securityContext` (pod) | `defaults.all.podSecurityContext` |
| `server.securityContext` | `defaults.all.securityContext`; the `tmp` emptyDir on `/tmp` is a default, remove with `volumes.tmp.enabled: false` and `volumeMounts.tmp.enabled: false` |
| `server.additionalLabels`, `annotations`, `podLabels`, `podAnnotations` | `deployments.<cmd>.labels`, `annotations`, `podLabels`, `podAnnotations` |
| `server.labelsOverride` | `deployments.<cmd>.labels` |
| `server.additionalEnv: [{name, valueFrom}]` | `env: {name: {valueFrom: ..}}` |
| `server.additionalEnvFrom: [..]` | `envFrom: {any-key: {..}}` |
| `server.additionalVolumes`, `additionalVolumeMounts`, `additionalPorts` | `volumes`, `volumeMounts`, `ports` maps keyed by name |
| `server.hostAliases`, `resources`, `startupProbe`, `readinessProbe`, `livenessProbe` | same names on the entry or in defaults |
| `server.initContainers: [..]` | `initContainers: {name: {image, command, args, inherit: false, ..}}`; without `image` the container runs the app image with args `[name]` |
| `server.sidecarContainers: [..]` (regular containers) | `patch: [{op: add, path: /spec/template/spec/containers/-, value: {..}}]`; for native sidecars use `sidecars: {name: {..}}` |
| `service.type`, `service.annotations` | `deployments.<cmd>.service.type`, `.annotations` |
| `service.additionalLabels` | `deployments.<cmd>.service.merge: {metadata: {labels: {..}}}` |
| `autoscaling.{enabled, minReplicas, maxReplicas, targetCPU, targetMemory, behavior}` | `deployments.<cmd>.autoscaling.*`, same names |
| `autoscaling.additionalMetrics` | `deployments.<cmd>.autoscaling.metrics` |
| `autoscaling.minAvailable`, `maxUnavailable` (PDB, rendered only with autoscaling) | `deployments.<cmd>.podDisruptionBudget: {enabled: true, minAvailable, maxUnavailable}` |
| `serviceAccount.{create: true, name, annotations, automount}` | `serviceAccounts.app: {annotations, automountServiceAccountToken}`, `defaults.all.serviceAccountName: '{{ include "keel.fullname" . }}-app'` (or `fullnameOverride` on the entry to keep the old name), `defaults.all.automountServiceAccountToken` |
| `serviceAccount.{create: false, name}` | `defaults.all.serviceAccountName: name` |
| `serviceMonitor.{enabled, interval, scrapeTimeout, targetLabels, relabelings, metricRelabelings}` | `deployments.<cmd>.serviceMonitor.*`, same names |
| `serviceMonitor.additionalLabels`, `annotations` | `deployments.<cmd>.serviceMonitor.merge: {metadata: {labels: ..}}`, `.annotations` |
| `networkPolicy.rules: [r]` | `podLabels: {networking/r: 'true'}` |
| `networkPolicy.ingress`, `egress` | `networkPolicies.<key>`: write the NetworkPolicy spec; `podSelector` defaults to all pods of the release |
| `ingress.{className, hosts, paths, tls}` | `ingresses.<key>`: write the Ingress spec, backend service `'{{ include "keel.fullname" . }}-<cmd>'` (or the old name if kept) |
| `routing.{hostnames, parentRefs, paths}` | `httpRoutes.<key>`: write the HTTPRoute spec (`parentRefs`, `hostnames`, `rules[].matches`, `rules[].backendRefs`) |
| `graceful.{enabled, delaySeconds, periodSeconds}` | `terminationGracePeriodSeconds: <periodSeconds>`, `lifecycle: {preStop: {exec: {command: [sh, -c, 'sleep <delaySeconds>']}}}` |
| `scheduling.{priorityClass, affinity, nodeSelector, tolerations, topologySpreadConstraints}` | `priorityClassName`, `affinity`, `nodeSelector`, `tolerations`, `topologySpreadConstraints`; the old `scheduling` defaults (control-plane affinity, hostname/zone spread) are not copied, add them if you used `scheduling.enabled: true` |
| `gateway.*` (foomo.org Gateway) | `extraObjects` |
| `rbac.enabled` | unused in the old chart, drop |
| `extraObjects` | same |

### CronJob chart

Everything not listed maps as in the server table, with `cronJobs.<cmd>` in place of `deployments.<cmd>`.

| Old (`squadron-keel-cronjob`) | New (`squadron-keel-cli`) |
|---|---|
| `schedule`, `timeZone` | `cronJobs.<cmd>.schedule`, `.timeZone` |
| `cronjob.restart` | `cronJobs.<cmd>.restartPolicy` |
| `cronjob.concurrency` | `cronJobs.<cmd>.concurrencyPolicy` |
| `cronjob.historyLimit` | `cronJobs.<cmd>.successfulJobsHistoryLimit` and `.failedJobsHistoryLimit` |
| `cronjob.backoffLimit` | `cronJobs.<cmd>.backoffLimit` |
| `cronjob.jobLabels`, `jobAnnotations` | `cronJobs.<cmd>.merge: {spec: {jobTemplate: {metadata: {labels: .., annotations: ..}}}}` |
| `cronjob.*` (env, volumes, probes, ...) | `cronJobs.<cmd>.*` as for `server.*` |
| `persistence.mountPath` default `/var/lib/cronjob/data` | set `volumeMounts.data` explicitly |

Values that were repeated in the server and every cronjob unit (image, env, secretEnv, otel, log, securityContext) go to `defaults.all` once.

## 4. Keep names and selectors where it matters

A Deployment's selector is immutable. To upgrade the old server release in place (same release name, no downtime):

```yaml
deployments:
  server:
    fullnameOverride: '{{ include "keel.fullname" . }}'          # Deployment and Service keep the old name
    selectorLabels:
      app.kubernetes.io/name: '{{ .Release.Name }}'                # old default selector
```

With `global.foomo.withDeprecatedSelectorLabels` the old selector was `app.kubernetes.io/name: <fullname>`, `app.kubernetes.io/component: foomo-keel-server`; with `withDeprecatedSelectorLabelsV2` it was `app.kubernetes.io/name: <chart name>`, `app.kubernetes.io/instance: <release>`. Copy whichever applied.

Old cronjob releases have their own release names; their CronJobs cannot be adopted. Uninstall them after the new release created the new CronJobs.

## 5. Hooks

Add work that must run before new pods start as a hook job:

```yaml
jobs:
  migrate:
    hooks: [pre-install, pre-upgrade]
```

A `pre-*` hook does not see chart-managed ConfigMaps or Secrets of the same release (see README). Prefer secrets managed outside the release; else set `hook: true` on the `secrets`/`configMaps` entry, only for resources that do not exist yet.

## 6. Verify

Render old and new with the real values and compare kind by kind. Expected differences: `app.kubernetes.io/instance` label, `args: [<cmd>]`, container name `<cmd>` (was `server`/`cronjob`), `checksum/config` annotation, volume names (now the map keys), cronjob names (`<fullname>-<cmd>`), `OTEL_SERVICE_NAME` and `UNIT` of former cronjob units (now the server unit's values; override per entry if needed). Kubernetes defaults (`revisionHistoryLimit: 10`, `strategy: RollingUpdate`, port `protocol: TCP`) may disappear from the output.

```sh
helm template <server-release> foomo/squadron-keel-server -f old-server.yaml > old.yaml
helm template <cron-release> foomo/squadron-keel-cronjob -f old-cronjob.yaml >> old.yaml
helm template <server-release> foomo/squadron-keel-cli -f new.yaml > new.yaml
diff <(grep -E '^(kind|  name):' old.yaml) <(grep -E '^(kind|  name):' new.yaml)   # resource set
```

Then compare each Deployment and CronJob pod spec: env vars, envFrom, volumes and mounts, resources, probes, securityContext, serviceAccountName must match. Finally `helm lint` with the new values and a `helm upgrade --dry-run=server` against the cluster.
