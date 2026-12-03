{{/*
Compute the maximum number of unavailable replicas for the PodDisruptionBudget.
This defaults to (n/2)-1 where n is the number of members of the server cluster.
Special case of replica equaling 3 and allowing a minor disruption of 1 otherwise
use the integer value
Add a special case for replicas=1, where it should default to 0 as well.
*/}}
{{- define "consul.pdb.maxUnavailable" -}}
{{- if eq (int .Values.server.replicas) 1 -}}
{{ 0 }}
{{- else if .Values.server.disruptionBudget.maxUnavailable -}}
{{ .Values.server.disruptionBudget.maxUnavailable -}}
{{- else -}}
{{- if eq (int .Values.server.replicas) 3 -}}
{{- 1 -}}
{{- else -}}
{{- sub (div (int .Values.server.replicas) 2) 1 -}}
{{- end -}}
{{- end -}}
{{- end -}}

{{/*
Define environment for gossipEncryption key if encryption is enabled
*/}}
{{- define "consul.gossipEncryption.env" -}}
{{- if .Values.global.gossipEncryption.CreateSecretWithKey -}}
- name: GOSSIP_KEY
  valueFrom:
    secretKeyRef:
      name: {{ .Release.Name }}-consul-gossip-key
      key: key
{{- end -}}
{{- end -}}

{{/*
Inject additional parameter to cmd if gossipEncryption is enabled
*/}}
{{ define "consul.gossipEncryption.cmd" }}
{{- if .Values.global.gossipEncryption.CreateSecretWithKey -}}
-encrypt="${GOSSIP_KEY}" \
{{ end }}
{{- end }}

{{/*
Resolve the Consul ACL bootstrap token as a valid UUID.
Accepts an explicit UUID directly; otherwise deterministically derives an
RFC 4122 UUIDv4 from the generated password so Consul's initial_management
UUID format requirement is always satisfied.
*/}}
{{- define "consul.acl.bootstrapToken" -}}
{{- $acls := default dict .Values.global.acls -}}
{{- $raw := required "global.acls.bootstrapToken must be set to bootstrap Consul ACLs" $acls.bootstrapToken | toString -}}
{{- if regexMatch "^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$" $raw -}}
{{- lower $raw -}}
{{- else -}}
{{- $h := sha256sum $raw -}}
{{- printf "%s-%s-4%s-8%s-%s" (substr 0 8 $h) (substr 8 12 $h) (substr 13 16 $h) (substr 17 20 $h) (substr 20 32 $h) -}}
{{- end -}}
{{- end -}}

{{/*
Define CONSUL_HTTP_TOKEN environment variable from the ACL Secret.
*/}}
{{- define "consul.acl.env" -}}
- name: CONSUL_HTTP_TOKEN
  valueFrom:
    secretKeyRef:
      name: {{ .Release.Name }}-consul-acl-token
      key: token
{{- end -}}
