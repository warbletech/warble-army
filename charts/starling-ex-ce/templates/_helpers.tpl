{{- define "starling-ex-ce.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{- define "starling-ex-ce.fullname" -}}
{{- if .Values.fullnameOverride }}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := default .Chart.Name .Values.nameOverride }}
{{- if contains $name .Release.Name }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}
{{- end }}

{{- define "starling-ex-ce.labels" -}}
helm.sh/chart: {{ printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" }}
app.kubernetes.io/name: {{ include "starling-ex-ce.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
app.kubernetes.io/part-of: warble-army
{{- end }}

{{- define "starling-ex-ce.selectorLabels" -}}
app.kubernetes.io/name: {{ include "starling-ex-ce.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{- define "starling-ex-ce.providerName" -}}
{{- if not (has .Values.provider (list "gcp" "azure")) -}}
{{- fail (printf "provider must be gcp (GKE) or azure (AKS), got %q" .Values.provider) -}}
{{- end -}}
{{- .Values.provider -}}
{{- end -}}

{{- define "starling-ex-ce.providerIdentity" -}}
warblecloud.com/provider: {{ include "starling-ex-ce.providerName" . | quote }}
warblecloud.com/platform: {{ (index .Values.providers (include "starling-ex-ce.providerName" .)).platform | quote }}
warblecloud.com/default-storage-class: {{ (index .Values.providers (include "starling-ex-ce.providerName" .)).storageClass | quote }}
{{- end -}}

{{- define "starling-ex-ce.serviceAccountName" -}}
{{- if .Values.serviceAccount.create }}
{{- default (include "starling-ex-ce.fullname" .) .Values.serviceAccount.name }}
{{- else }}
{{- default "default" .Values.serviceAccount.name }}
{{- end }}
{{- end }}
