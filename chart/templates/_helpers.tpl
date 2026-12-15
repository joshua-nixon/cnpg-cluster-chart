{{/*
Expand the name of the chart.
*/}}
{{- define "cnpg-cluster.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
If release name contains chart name it will be used as a full name.
*/}}
{{- define "cnpg-cluster.fullname" -}}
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

{{/*
Create chart name and version as used by the chart label.
*/}}
{{- define "cnpg-cluster.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "cnpg-cluster.labels" -}}
helm.sh/chart: {{ include "cnpg-cluster.chart" . }}
app.kubernetes.io/name: {{ include "cnpg-cluster.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/*
Cluster selector labels
*/}}
{{- define "cnpg-cluster.clusterPodSelectorLabels" -}}
app.kubernetes.io/name: {{ include "cnpg-cluster.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
cnpg.io/cluster: {{ include "cnpg-cluster.fullname" . }}
cnpg.io/podRole: instance
{{- end }}

{{/*
Image catalog name
*/}}
{{- define "cnpg-cluster.imageCatalogName" -}}
{{ default (include "cnpg-cluster.fullname" .) .Values.imageCatalog.name }}
{{- end }}

{{- define "cnpg-cluster.imageCatalogKind" -}}
{{- if .Values.imageCatalog.namespaced }}
ImageCatalog
{{ else }}
ClusterImageCatalog
{{ end }}
{{- end }}

{{/* 
Database role resource name
*/}}
{{- define "cnpg-cluster.databaseRoleName" -}}
{{- printf "%s-%s" (include "cnpg-cluster.fullname" .root) (replace "_" "-" .name) | trunc 63 | trimSuffix "-" -}}
{{- end }}

{{/*
  Template for defining the cluster bootstrap configuration.
  Ensures that only one bootstrap method (recovery or initdb) is enabled.
*/}}
{{- define "cnpg-cluster.clusterBootstrapSection" -}}
{{- $recovery := .Values.bootstrap.recovery.enabled -}}
{{- $initdb   := .Values.bootstrap.initdb.enabled -}}
{{- if eq $recovery $initdb -}}
{{- fail "A single exclusive bootstrap method must be enabled" -}}
{{- end }}

{{- if $recovery -}}
recovery:
  source: recovery-external-cluster
  database: {{ .Values.cluster.databaseName }}
  owner: postgres
{{- else -}}
initdb:
  database: {{ .Values.cluster.databaseName }}
  owner: postgres
{{- end }}
{{- end }}