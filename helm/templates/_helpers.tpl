{{/*
Expand the name of the chart.
*/}}
{{- define "python-script.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
If release name contains chart name it will be used as a full name.
*/}}
{{- define "python-script.fullname" -}}
{{- if .Values.fullnameOverride -}}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" -}}
{{- else -}}
{{- $name := default .Chart.Name .Values.nameOverride -}}
{{- if contains $name .Release.Name -}}
{{- .Release.Name | trunc 63 | trimSuffix "-" -}}
{{- else -}}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" -}}
{{- end -}}
{{- end -}}
{{- end -}}

{{/*
Create chart name and version as used by the chart label.
*/}}
{{- define "python-script.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{/*
Common labels
*/}}
{{- define "python-script.labels" -}}
helm.sh/chart: {{ include "python-script.chart" . }}
{{ include "python-script.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end -}}

{{/*
Selector labels
*/}}
{{- define "python-script.selectorLabels" -}}
app.kubernetes.io/name: {{ include "python-script.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end -}}

{{/*
Create the name of the service account to use
*/}}
{{- define "python-script.serviceAccountName" -}}
{{- if .Values.serviceAccount.create -}}
    {{ default (include "python-script.fullname" .) .Values.serviceAccount.name }}
{{- else -}}
    {{ default "default" .Values.serviceAccount.name }}
{{- end -}}
{{- end -}}

{{/*
Create the name of the config map to use
*/}}
{{- define "python-script.configMapName" -}}
{{- printf "%s-config" (include "python-script.fullname" .) -}}
{{- end -}}

{{/*
Generate mount path for the config file
*/}}
{{- define "python-script.configMountPath" -}}
{{- printf "/app/%s" .Values.files.fileName -}}
{{- end -}}

{{/*
Generate environment variables from config
*/}}
{{- define "python-script.envVars" -}}
{{- range $key, $value := .Values.env }}
- name: {{ $key | quote }}
  value: {{ $value | quote }}
{{- end }}
{{- end -}}

{{/*
Generate volume mounts for additional volumes
*/}}
{{- define "python-script.additionalVolumeMounts" -}}
{{- if .Values.volumeMounts }}
{{- toYaml .Values.volumeMounts }}
{{- end }}
{{- end -}}

{{/*
Generate additional volumes
*/}}
{{- define "python-script.additionalVolumes" -}}
{{- if .Values.volumes }}
{{- toYaml .Values.volumes }}
{{- end }}
{{- end -}}

{{/*
Generate resources configuration
*/}}
{{- define "python-script.resources" -}}
{{- if .Values.resources }}
{{- toYaml .Values.resources }}
{{- end }}
{{- end -}}

{{/*
Create image pull secrets
*/}}
{{- define "python-script.imagePullSecrets" -}}
{{- if .Values.image.pullSecrets }}
imagePullSecrets:
{{- range .Values.image.pullSecrets }}
  - name: {{ . }}
{{- end }}
{{- end }}
{{- end -}}

{{/*
Check if config file exists and get its content
*/}}
{{- define "python-script.configFileContent" -}}
{{- if .Files.Get "acp-charts.yml" }}
{{ .Files.Get "acp-charts.yml" | indent 4 }}
{{- else }}
{{- fail "File acp-charts.yml not found in chart directory" }}
{{- end }}
{{- end -}}

{{/*
Generate cronjob schedule with validation
*/}}
{{- define "python-script.cronSchedule" -}}
{{- if regexMatch "^(@(annually|yearly|monthly|weekly|daily|hourly|reboot))|(@every (\\d+(ns|us|µs|ms|s|m|h))+)|((((\\d+,)+\\d+|(\\d+(\\/|-)\\d+)|\\d+|\\*) ?){5,7})$" .Values.cronjob.schedule }}
{{ .Values.cronjob.schedule | quote }}
{{- else }}
{{- fail (printf "Invalid cron schedule: %s" .Values.cronjob.schedule) }}
{{- end }}
{{- end -}}

{{/*
Generate security context if defined
*/}}
{{- define "python-script.securityContext" -}}
{{- if .Values.securityContext }}
securityContext:
{{- toYaml .Values.securityContext | nindent 2 }}
{{- end }}
{{- end -}}

{{/*
Generate pod security context if defined
*/}}
{{- define "python-script.podSecurityContext" -}}
{{- if .Values.podSecurityContext }}
securityContext:
{{- toYaml .Values.podSecurityContext | nindent 2 }}
{{- end }}
{{- end -}}