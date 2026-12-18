{{/* 리소스 이름: fullnameOverride → 차트 이름 */}}
{{- define "todo-app.fullname" -}}
{{- default .Chart.Name .Values.fullnameOverride | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{/*
selector 라벨 — Deployment selector 는 생성 후 바꿀 수 없으므로(immutable) name 하나만 둔다.
*/}}
{{- define "todo-app.selectorLabels" -}}
app.kubernetes.io/name: {{ include "todo-app.fullname" . }}
{{- end -}}

{{/* 메타데이터 라벨 (selector 에는 넣지 않음). 모든 리소스와 Pod 템플릿에 student-id 가 붙는다 */}}
{{- define "todo-app.labels" -}}
{{ include "todo-app.selectorLabels" . }}
{{- with .Values.environment }}
app.kubernetes.io/environment: {{ . }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
helm.sh/chart: {{ printf "%s-%s" .Chart.Name .Chart.Version }}
student-id: {{ .Values.studentId | quote }}
{{- end -}}

{{/* 이미지: 태그가 비었거나 latest 면 렌더링 단계에서 실패시킨다 */}}
{{- define "todo-app.image" -}}
{{- $tag := required "image.tag 를 values-<env>.yaml 에 <태그>@sha256:<digest> 로 지정하세요" .Values.image.tag -}}
{{- if eq (toString $tag) "latest" -}}
{{- fail "image.tag 에 latest 는 쓸 수 없습니다" -}}
{{- end -}}
{{- printf "%s:%s" .Values.image.repository (toString $tag) -}}
{{- end -}}
