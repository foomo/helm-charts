{{/*
Chart name
*/}}
{{- define "keel.name" }}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Fully qualified app name, the prefix of every resource name
*/}}
{{- define "keel.fullname" }}
{{- if .Values.fullnameOverride }}
{{- tpl .Values.fullnameOverride . | trunc 63 | trimSuffix "-" }}
{{- else if and .Values.global.foomo.squadron.name .Values.global.foomo.squadron.unit }}
{{- printf "%s-%s" .Values.global.foomo.squadron.name .Values.global.foomo.squadron.unit | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := default .Chart.Name .Values.nameOverride }}
{{- if contains $name .Release.Name }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}
{{- end }}

{{/*
Chart label
*/}}
{{- define "keel.chart" }}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Namespace
*/}}
{{- define "keel.namespace" }}
{{- default .Release.Namespace .Values.namespaceOverride }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "keel.labels" }}
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- with .Values.image.tag }}
{{- $v := regexReplaceAll "[^-A-Za-z0-9_.]" (toString .) "_" | trunc 63 }}
app.kubernetes.io/version: {{ regexReplaceAll "^[^A-Za-z0-9]+|[^A-Za-z0-9]+$" $v "" | quote }}
{{- end }}
helm.sh/chart: {{ include "keel.chart" . }}
{{- end }}

{{/*
Name of the entry's resource: `fullnameOverride` or `<fullname>-<key>`.
CronJob names are cut to 52 characters to leave room for the job suffix.
Context: entry context (see keel.render)
*/}}
{{- define "keel.resourceName" }}
{{- $max := ternary 52 63 (eq .kind "cronJobs") }}
{{- if .spec.fullnameOverride }}
{{- .spec.fullnameOverride | trunc $max | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" (include "keel.fullname" .) .key | trunc $max | trimSuffix "-" }}
{{- end }}
{{- end }}

{{/*
Selector labels of a workload: `selectorLabels` or name and instance
*/}}
{{- define "keel.selectorLabels" }}
{{- if .spec.selectorLabels }}
{{- toYaml .spec.selectorLabels }}
{{- else }}
app.kubernetes.io/name: {{ include "keel.resourceName" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}
{{- end }}

{{/*
Resource labels: entry labels, selector labels, common labels
*/}}
{{- define "keel.resourceLabels" }}
{{- toYaml (merge (deepCopy (.spec.labels | default dict)) (include "keel.selectorLabels" . | fromYaml) (include "keel.labels" . | fromYaml)) }}
{{- end }}

{{/*
Resource metadata: name, namespace, labels and annotations
Args (dict): ctx, annotations (optional map)
*/}}
{{- define "keel.metadata" }}
name: {{ include "keel.resourceName" .ctx }}
namespace: {{ include "keel.namespace" .ctx }}
labels: {{- include "keel.resourceLabels" .ctx | nindent 2 }}
{{- with .annotations }}
annotations: {{- toYaml . | nindent 2 }}
{{- end }}
{{- end }}

{{/*
Hook annotations for configMaps and secrets with `hook: true`, so helm hook jobs see the current values
*/}}
{{- define "keel.configAnnotations" }}
{{- $a := deepCopy (.spec.annotations | default dict) }}
{{- if .spec.hook }}
{{- $_ := set $a "helm.sh/hook" "pre-install,pre-upgrade,pre-rollback" }}
{{- $_ = set $a "helm.sh/hook-weight" "-10" }}
{{- $_ = set $a "helm.sh/hook-delete-policy" "before-hook-creation" }}
{{- end }}
{{- toYaml $a }}
{{- end }}

{{/*
"true" unless the value is a map with a falsy `enabled`
*/}}
{{- define "keel.enabled" }}
{{- if or (not (kindIs "map" .)) (not (hasKey . "enabled")) .enabled }}true{{ end }}
{{- end }}

{{/*
Value as string, whole numbers without exponent
*/}}
{{- define "keel.string" }}
{{- if and (kindIs "float64" .) (eq . (float64 (int64 .))) }}
{{- int64 . }}
{{- else }}
{{- toString . }}
{{- end }}
{{- end }}

{{/*
Keys of a map with set values (bools and numbers count as set), as YAML; empty output if none
Args (list): map, keys...
*/}}
{{- define "keel.pick" }}
{{- $out := dict }}
{{- $from := first . | default dict }}
{{- range rest . }}
{{- $v := index $from . }}
{{- if or (kindIs "bool" $v) (kindIs "float64" $v) (kindIs "int64" $v) (kindIs "int" $v) $v }}
{{- $_ := set $out . $v }}
{{- end }}
{{- end }}
{{- if $out }}
{{- toYaml $out }}
{{- end }}
{{- end }}

{{/*
Render a map keyed by name as a sorted list, skipping null values and `enabled: false`
Args (dict): items, mode (env, envFrom, port, servicePort, volume, volumeMount, claim)
A non-map envFrom value is a Secret name.
*/}}
{{- define "keel.list" }}
{{- $mode := .mode }}
{{- range $name, $v := .items }}
{{- if and (not (kindIs "invalid" $v)) (include "keel.enabled" $v) }}
{{- $item := dict }}
{{- if kindIs "map" $v }}
{{- $item = omit $v "enabled" }}
{{- end }}
{{- if eq $mode "env" }}
{{- if not (kindIs "map" $v) }}
{{- $item = dict "value" $v }}
{{- end }}
{{- if hasKey $item "value" }}
{{- $_ := set $item "value" (include "keel.string" $item.value) }}
{{- end }}
{{- $_ := set $item "name" $name }}
{{- else if eq $mode "envFrom" }}
{{- if not (kindIs "map" $v) }}
{{- $item = dict "secretRef" (dict "name" (toString $v)) }}
{{- end }}
{{- else if eq $mode "port" }}
{{- if not (kindIs "map" $v) }}
{{- $item = dict "containerPort" $v }}
{{- end }}
{{- $_ := set $item "name" $name }}
{{- else if eq $mode "servicePort" }}
{{- if not (kindIs "map" $v) }}
{{- $item = dict "port" $v }}
{{- end }}
{{- $item = merge $item (dict "name" $name "targetPort" $name) }}
{{- else if eq $mode "volume" }}
{{- $_ := set $item "name" $name }}
{{- else if eq $mode "volumeMount" }}
{{- if not (kindIs "map" $v) }}
{{- $item = dict "mountPath" $v }}
{{- end }}
{{- $item = merge $item (dict "name" $name) }}
{{- else if eq $mode "claim" }}
{{- $item = dict "metadata" (dict "name" $name) "spec" $item }}
{{- end }}
- {{ toYaml $item | indent 2 | trim }}
{{- end }}
{{- end }}
{{- end }}

{{/*
Squadron env vars as map
*/}}
{{- define "keel.env.squadron" }}
{{- with .Values.global.foomo.squadron }}
{{- with .fleet }}
FLEET: {{ . | quote }}
{{- end }}
{{- with .name }}
SQUADRON: {{ . | quote }}
{{- end }}
{{- with .unit }}
UNIT: {{ . | quote }}
{{- end }}
{{- end }}
{{- end }}

{{/*
Container; without `image` it runs the chart image with args `[<name>]` (the keel CLI command) and squadron env vars
Args (dict): ctx, name, c (container values), sidecar (bool)
*/}}
{{- define "keel.container" }}
{{- $ctx := .ctx }}
{{- $c := .c }}
{{- $args := $c.args }}
{{- $env := deepCopy ($c.env | default dict) }}
{{- if not $c.image }}
{{- if kindIs "invalid" $args }}
{{- $args = list .name }}
{{- end }}
{{- $env = merge $env (include "keel.env.squadron" $ctx | fromYaml) }}
{{- end }}
- name: {{ .name }}
  image: {{ $c.image | default (printf "%s:%s" $ctx.Values.image.repository $ctx.Values.image.tag) | quote }}
  imagePullPolicy: {{ $c.imagePullPolicy | default $ctx.Values.image.pullPolicy }}
  {{- with $c.command }}
  command: {{- toYaml . | nindent 4 }}
  {{- end }}
  {{- with $args }}
  args: {{- toYaml . | nindent 4 }}
  {{- end }}
  {{- if .sidecar }}
  restartPolicy: Always
  {{- end }}
  {{- with include "keel.list" (dict "items" $c.ports "mode" "port") }}
  ports: {{- . | nindent 4 }}
  {{- end }}
  {{- with include "keel.list" (dict "items" $env "mode" "env") }}
  env: {{- . | nindent 4 }}
  {{- end }}
  {{- with include "keel.list" (dict "items" $c.envFrom "mode" "envFrom") }}
  envFrom: {{- . | nindent 4 }}
  {{- end }}
  {{- with include "keel.list" (dict "items" $c.volumeMounts "mode" "volumeMount") }}
  volumeMounts: {{- . | nindent 4 }}
  {{- end }}
  {{- with include "keel.pick" (list $c "resources" "securityContext" "startupProbe" "readinessProbe" "livenessProbe" "lifecycle" "workingDir" "stdin" "tty") }}
  {{- . | nindent 2 }}
  {{- end }}
{{- end }}

{{/*
Pod template of a workload
Context: entry context (see keel.render)
*/}}
{{- define "keel.podTemplate" }}
{{- $spec := .spec }}
{{- $annotations := deepCopy ($spec.podAnnotations | default dict) }}
{{- if or .Values.configMaps .Values.secrets }}
{{- $_ := set $annotations "checksum/config" (toJson (list .Values.configMaps .Values.secrets) | sha256sum | trunc 16) }}
{{- end }}
{{- $inherit := pick $spec "imagePullPolicy" "env" "envFrom" "volumeMounts" "securityContext" "workingDir" }}
metadata:
  labels: {{- toYaml (merge (deepCopy ($spec.podLabels | default dict)) (include "keel.selectorLabels" . | fromYaml) (include "keel.labels" . | fromYaml)) | nindent 4 }}
  {{- with $annotations }}
  annotations: {{- toYaml . | nindent 4 }}
  {{- end }}
spec:
  {{- with include "keel.pick" (list $spec "restartPolicy" "serviceAccountName" "automountServiceAccountToken" "terminationGracePeriodSeconds" "priorityClassName" "nodeSelector" "affinity" "tolerations" "hostAliases" "dnsPolicy" "dnsConfig" "enableServiceLinks" "shareProcessNamespace" "runtimeClassName") }}
  {{- . | nindent 2 }}
  {{- end }}
  {{- with $spec.podSecurityContext }}
  securityContext: {{- toYaml . | nindent 4 }}
  {{- end }}
  {{- with .Values.image.pullSecrets }}
  imagePullSecrets: {{- toYaml . | nindent 4 }}
  {{- end }}
  {{- with $spec.topologySpreadConstraints }}
  topologySpreadConstraints:
    {{- range . }}
    - {{ toYaml (merge (deepCopy .) (dict "labelSelector" (dict "matchLabels" (include "keel.selectorLabels" $ | fromYaml)))) | indent 6 | trim }}
    {{- end }}
  {{- end }}
  {{- $init := "" }}
  {{- range $name, $v := $spec.initContainers }}
  {{- if and (not (kindIs "invalid" $v)) (include "keel.enabled" $v) }}
  {{- $v = ternary $v (dict) (kindIs "map" $v) }}
  {{- $base := ternary (dict) (deepCopy $inherit) (and (hasKey $v "inherit") (not $v.inherit)) }}
  {{- $init = print $init (include "keel.container" (dict "ctx" $ "name" $name "c" (mergeOverwrite $base (omit $v "enabled" "inherit")))) }}
  {{- end }}
  {{- end }}
  {{- range $name, $v := $spec.sidecars }}
  {{- if and (not (kindIs "invalid" $v)) (include "keel.enabled" $v) }}
  {{- $v = ternary $v (dict) (kindIs "map" $v) }}
  {{- $base := ternary (dict) (deepCopy $inherit) (and (hasKey $v "inherit") (not $v.inherit)) }}
  {{- /* keel turns its services on by SERVICE_*_ENABLED; inherited, the sidecar would bind the main container's ports */ -}}
  {{- range $k, $_ := ($base.env | default dict) }}
  {{- if hasPrefix "SERVICE_" $k }}
  {{- $_ := unset $base.env $k }}
  {{- end }}
  {{- end }}
  {{- $init = print $init (include "keel.container" (dict "ctx" $ "name" $name "sidecar" true "c" (mergeOverwrite $base (omit $v "enabled" "inherit")))) }}
  {{- end }}
  {{- end }}
  {{- with $init }}
  initContainers: {{- . | nindent 4 }}
  {{- end }}
  containers: {{- include "keel.container" (dict "ctx" . "name" .key "c" $spec) | nindent 4 }}
  {{- with include "keel.list" (dict "items" $spec.volumes "mode" "volume") }}
  volumes: {{- . | nindent 4 }}
  {{- end }}
{{- end }}

{{/*
Render every string in a value with tpl, recursively; keys in `skip` are kept as they are (top level only).
Output: JSON `{"v": <value>}`
Args (dict): ctx, v, skip (list)
*/}}
{{- define "keel.tplValue" }}
{{- $v := .v }}
{{- if and (kindIs "string" $v) (contains "{{" $v) }}
{{- $v = tpl $v .ctx }}
{{- else if kindIs "map" $v }}
{{- $out := dict }}
{{- range $k, $x := $v }}
{{- if has $k ($.skip | default list) }}
{{- $_ := set $out $k $x }}
{{- else }}
{{- $_ := set $out $k (get (include "keel.tplValue" (dict "ctx" $.ctx "v" $x) | fromJson) "v") }}
{{- end }}
{{- end }}
{{- $v = $out }}
{{- else if kindIs "slice" $v }}
{{- $out := list }}
{{- range $v }}
{{- $out = append $out (get (include "keel.tplValue" (dict "ctx" $.ctx "v" .) | fromJson) "v") }}
{{- end }}
{{- $v = $out }}
{{- end }}
{{- toJson (dict "v" $v) }}
{{- end }}

{{/*
Render one manifest per enabled entry of `.Values.<kind>`.
The entry is merged over `defaults.all` (workloads only) and `defaults.<kind>`, its strings rendered with tpl
(except configMap and secret data),
then loaded from files/<file> and overridden by the entry's (or sub block's) `merge` and `patch`.
Args (dict): ctx (root), kind, file, workload (bool), sub (optional key of a sub block that must be enabled, e.g. service)
*/}}
{{- define "keel.render" }}
{{- $root := .ctx }}
{{- $args := . }}
{{- $defaults := $root.Values.defaults | default dict }}
{{- range $key, $entry := (index $root.Values $args.kind | default dict) }}
{{- if and (not (kindIs "invalid" $entry)) (include "keel.enabled" $entry) }}
{{- $spec := dict }}
{{- if $args.workload }}
{{- $spec = mergeOverwrite $spec (deepCopy ($defaults.all | default dict)) }}
{{- end }}
{{- $spec = mergeOverwrite $spec (deepCopy (index $defaults $args.kind | default dict)) (deepCopy $entry) }}
{{- $ctx := merge (dict "key" $key "kind" $args.kind) (deepCopy $root) }}
{{- $skip := ternary (list "data" "stringData" "binaryData") (list) (has $args.kind (list "configMaps" "secrets")) }}
{{- $spec = get (include "keel.tplValue" (dict "ctx" $ctx "v" $spec "skip" $skip) | fromJson) "v" }}
{{- $_ := set $ctx "spec" $spec }}
{{- $target := $spec }}
{{- if $args.sub }}
{{- $target = index $spec $args.sub | default dict }}
{{- end }}
{{- if or (not $args.sub) $target.enabled }}
{{- $doc := include "keel.loadMergePatch" (dict "file" $args.file "ctx" $ctx "merge" $target.merge "patch" $target.patch) }}
{{- if ne (trim $doc) "{}" }}
---
{{ $doc }}
{{- end }}
{{- end }}
{{- end }}
{{- end }}
{{- end }}

{{/*
Load a base manifest from files/, render it through tpl with the supplied
context, then layer strategic merge (.merge) and RFC-6902 JSON Patch (.patch)
overrides.

Args (dict):
  file:  filename under files/
  ctx:   render context (typically a dict merged with $ that carries .key, .value)
  merge: optional strategic merge map
  patch: optional list of RFC-6902 patch operations
*/}}
{{- define "keel.loadMergePatch" -}}
{{- $doc := printf "%s\n" (tpl (.ctx.Files.Get (printf "files/%s" .file)) .ctx) | fromYaml | default dict -}}
{{- $doc = mergeOverwrite $doc (deepCopy (.merge | default dict)) -}}
{{- get (include "keel.jsonpatch" (dict "doc" $doc "patch" (.patch | default list)) | fromJson) "doc" | toYaml -}}
{{- end }}

{{- /*
keel.jsonpatch
input: map with 2 keys:
- doc: interface{} valid JSON document
- patch: []interface{} valid JSON Patch document
output: JSON encoded map with 1 key:
- doc: interface{} patched json result

Vendored from github.com/nats-io/k8s helm/charts/nats/templates/_jsonpatch.tpl.
*/}}
{{- define "keel.jsonpatch" -}}
  {{- $params := fromJson (toJson .) -}}
  {{- $patches := $params.patch -}}
  {{- $docContainer := pick $params "doc" -}}

  {{- range $patch := $patches -}}
    {{- if not (hasKey $patch "op") -}}
      {{- fail "patch is missing op key" -}}
    {{- end -}}
    {{- if and (ne $patch.op "add") (ne $patch.op "remove") (ne $patch.op "replace") (ne $patch.op "copy") (ne $patch.op "move") (ne $patch.op "test") -}}
      {{- fail (cat "patch has invalid op" $patch.op) -}}
    {{- end -}}
    {{- if not (hasKey $patch "path") -}}
      {{- fail "patch is missing path key" -}}
    {{- end -}}
    {{- if and (or (eq $patch.op "add") (eq $patch.op "replace") (eq $patch.op "test")) (not (hasKey $patch "value")) -}}
      {{- fail (cat "patch with op" $patch.op "is missing value key") -}}
    {{- end -}}
    {{- if and (or (eq $patch.op "copy") (eq $patch.op "move")) (not (hasKey $patch "from")) -}}
      {{- fail (cat "patch with op" $patch.op "is missing from key") -}}
    {{- end -}}

    {{- $opPathKeys := list "path" -}}
    {{- if or (eq $patch.op "copy") (eq $patch.op "move") -}}
      {{- $opPathKeys = append $opPathKeys "from" -}}
    {{- end -}}
    {{- $reSlice := list -}}

    {{- range $opPathKey := $opPathKeys -}}
      {{- $obj := $docContainer -}}
      {{- if and (eq $patch.op "copy") (eq $opPathKey "from") -}}
        {{- $obj = (fromJson (toJson $docContainer)) -}}
      {{- end -}}
      {{- $key := "doc" -}}
      {{- $lastMap := dict "root" $obj -}}
      {{- $lastKey := "root" -}}
      {{- $paths := (splitList "/" (get $patch $opPathKey)) -}}
      {{- $firstPath := index $paths 0 -}}
      {{- if ne (index $paths 0) "" -}}
        {{- fail (cat "invalid" $opPathKey (get $patch $opPathKey) "must be empty string or start with /") -}}
      {{- end -}}
      {{- $paths = slice $paths 1 -}}

      {{- range $path := $paths -}}
        {{- $path = replace "~1" "/" $path -}}
        {{- $path = replace "~0" "~" $path -}}

        {{- if kindIs "slice" $obj -}}
          {{- $mapObj := dict -}}
          {{- range $i, $v := $obj -}}
            {{- $_ := set $mapObj (toString $i) $v -}}
          {{- end -}}
          {{- $obj = $mapObj -}}
          {{- $_ := set $lastMap $lastKey $obj -}}
          {{- $reSlice = prepend $reSlice (dict "lastMap" $lastMap "lastKey" $lastKey "mapObj" $obj) -}}
        {{- end -}}

        {{- if kindIs "map" $obj -}}
          {{- if not (hasKey $obj $key) -}}
            {{- fail (cat "key" $key "does not exist") -}}
          {{- end -}}
          {{- $lastKey = $key -}}
          {{- $lastMap = $obj -}}
          {{- $obj = index $obj $key -}}
          {{- $key = $path -}}
        {{- else -}}
          {{- fail (cat "cannot iterate into path" $key "on type" (kindOf $obj)) -}}
        {{- end -}}
      {{- end -}}

      {{- $_ := set $patch (printf "%sKey" $opPathKey) $key -}}
      {{- $_ := set $patch (printf "%sLastKey" $opPathKey) $lastKey -}}
      {{- $_ = set $patch (printf "%sLastMap" $opPathKey) $lastMap -}}
    {{- end -}}

    {{- if eq $patch.op "move" }}
      {{- if and (ne $patch.path $patch.from) (hasPrefix (printf "%s/" $patch.path) (printf "%s/" $patch.from)) -}}
        {{- fail (cat "from" $patch.from "may not be a child of path" $patch.path) -}}
      {{- end -}}
    {{- end -}}

    {{- if or (eq $patch.op "move") (eq $patch.op "copy") (eq $patch.op "test") }}
      {{- $key := $patch.fromKey -}}
      {{- $lastMap := $patch.fromLastMap -}}
      {{- $lastKey := $patch.fromLastKey -}}
      {{- $setKey := "value" -}}
      {{- if eq $patch.op "test" }}
        {{- $key = $patch.pathKey -}}
        {{- $lastMap = $patch.pathLastMap -}}
        {{- $lastKey = $patch.pathLastKey -}}
        {{- $setKey = "testValue" -}}
      {{- end -}}
      {{- $obj := index $lastMap $lastKey -}}

      {{- if kindIs "map" $obj -}}
        {{- if not (hasKey $obj $key) -}}
          {{- fail (cat $key "does not exist") -}}
        {{- end -}}
        {{- $_ := set $patch $setKey (index $obj $key) -}}

      {{- else if kindIs "slice" $obj -}}
        {{- $i := atoi $key -}}
        {{- if ne $key (toString $i) -}}
          {{- fail (cat "cannot convert" $key "to int") -}}
        {{- end -}}
        {{- if lt $i 0 -}}
          {{- fail "slice index <0" -}}
        {{- else if lt $i (len $obj) -}}
          {{- $_ := set $patch $setKey (index $obj $i) -}}
        {{- else -}}
          {{- fail "slice index >= slice length" -}}
        {{- end -}}

      {{- else -}}
        {{- fail (cat "cannot" $patch.op $key "on type" (kindOf $obj)) -}}
      {{- end -}}
    {{- end -}}

    {{- if or (eq $patch.op "remove") (eq $patch.op "replace") (eq $patch.op "move") }}
      {{- $key := $patch.pathKey -}}
      {{- $lastMap := $patch.pathLastMap -}}
      {{- $lastKey := $patch.pathLastKey -}}
      {{- if eq $patch.op "move" }}
        {{- $key = $patch.fromKey -}}
        {{- $lastMap = $patch.fromLastMap -}}
        {{- $lastKey = $patch.fromLastKey -}}
      {{- end -}}
      {{- $obj := index $lastMap $lastKey -}}

      {{- if kindIs "map" $obj -}}
        {{- if not (hasKey $obj $key) -}}
          {{- fail (cat $key "does not exist") -}}
        {{- end -}}
        {{- $_ := unset $obj $key -}}

      {{- else if kindIs "slice" $obj -}}
        {{- $i := atoi $key -}}
        {{- if ne $key (toString $i) -}}
          {{- fail (cat "cannot convert" $key "to int") -}}
        {{- end -}}
        {{- if lt $i 0 -}}
          {{- fail "slice index <0" -}}
        {{- else if eq $i 0 -}}
          {{- $_ := set $lastMap $lastKey (slice $obj 1) -}}
        {{- else if lt $i (sub (len $obj) 1) -}}
          {{- $_ := set $lastMap $lastKey (concat (slice $obj 0 $i) (slice $obj (add $i 1) (len $obj))) -}}
        {{- else if eq $i (sub (len $obj) 1) -}}
          {{- $_ := set $lastMap $lastKey (slice $obj 0 (sub (len $obj) 1)) -}}
        {{- else -}}
          {{- fail "slice index >= slice length" -}}
        {{- end -}}

      {{- else -}}
        {{- fail (cat "cannot" $patch.op $key "on type" (kindOf $obj)) -}}
      {{- end -}}
    {{- end -}}

    {{- if or (eq $patch.op "add") (eq $patch.op "replace") (eq $patch.op "move") (eq $patch.op "copy") }}
      {{- $key := $patch.pathKey -}}
      {{- $lastMap := $patch.pathLastMap -}}
      {{- $lastKey := $patch.pathLastKey -}}
      {{- $value := $patch.value -}}
      {{- $obj := index $lastMap $lastKey -}}

      {{- if kindIs "map" $obj -}}
        {{- $_ := set $obj $key $value -}}

      {{- else if kindIs "slice" $obj -}}
        {{- $i := 0 -}}
        {{- if eq $key "-" -}}
          {{- $i = len $obj -}}
        {{- else -}}
          {{- $i = atoi $key -}}
          {{- if ne $key (toString $i) -}}
            {{- fail (cat "cannot convert" $key "to int") -}}
          {{- end -}}
        {{- end -}}
        {{- if lt $i 0 -}}
          {{- fail "slice index <0" -}}
        {{- else if eq $i 0 -}}
          {{- $_ := set $lastMap $lastKey (prepend $obj $value) -}}
        {{- else if lt $i (len $obj) -}}
          {{- $_ := set $lastMap $lastKey (concat (append (slice $obj 0 $i) $value) (slice $obj $i)) -}}
        {{- else if eq $i (len $obj) -}}
          {{- $_ := set $lastMap $lastKey (append $obj $value) -}}
        {{- else -}}
          {{- fail "slice index > slice length" -}}
        {{- end -}}

      {{- else -}}
        {{- fail (cat "cannot" $patch.op $key "on type" (kindOf $obj)) -}}
      {{- end -}}
    {{- end -}}

    {{- if eq $patch.op "test" }}
      {{- if not (deepEqual $patch.value $patch.testValue) }}
        {{- fail (cat "test failed, expected" (toJson $patch.value) "but got" (toJson $patch.testValue)) -}}
      {{- end -}}
    {{- end -}}

    {{- range $reSliceOp := $reSlice -}}
      {{- $sliceObj := list -}}
      {{- range $i := until (len $reSliceOp.mapObj) -}}
        {{- $sliceObj = append $sliceObj (index $reSliceOp.mapObj (toString $i)) -}}
      {{- end -}}
      {{- $_ := set $reSliceOp.lastMap $reSliceOp.lastKey $sliceObj -}}
    {{- end -}}

  {{- end -}}
  {{- toJson $docContainer -}}
{{- end -}}
