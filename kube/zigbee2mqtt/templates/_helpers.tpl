{{- define "zigbee2mqtt.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{- define "zigbee2mqtt.labels" -}}
helm.sh/chart: {{ include "zigbee2mqtt.chart" . }}
{{ include "zigbee2mqtt.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{- define "zigbee2mqtt.selectorLabels" -}}
app.kubernetes.io/name: {{ .Values.zigbee2mqtt.name }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{- define "mosquitto.labels" -}}
helm.sh/chart: {{ include "zigbee2mqtt.chart" . }}
{{ include "mosquitto.selectorLabels" . }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{- define "mosquitto.selectorLabels" -}}
app.kubernetes.io/name: {{ .Values.mosquitto.name }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}
