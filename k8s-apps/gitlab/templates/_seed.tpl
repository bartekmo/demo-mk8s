{{/* Names of the seed/<project>/ directories, as a JSON list */}}
{{- define "gitlab.seedProjects" -}}
{{- $projects := list }}
{{- range $path, $_ := .Files.Glob "seed/*/**" }}
{{- $projects = append $projects (index (splitList "/" $path) 1) }}
{{- end }}
{{- $projects | uniq | sortAlpha | toJson }}
{{- end }}
