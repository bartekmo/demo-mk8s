# lacework-agent

FortiCNAPP (Lacework) agent on every node of the cluster, deployed by Argo CD.

- `deploy/lacework-agent/` - Helm chart (DaemonSet `lacework-agent`, ConfigMap
  `lacework-config` with the agent's `config.json`). Argo CD deploys every
  `deploy/<name>/` directory of this project as app `<name>` into namespace
  `<name>`; changes pushed here are rolled out automatically.
- Agent settings (tags, image, container runtime discovery) are in
  `deploy/lacework-agent/values.yaml`. A change of the configuration restarts
  the agents.
- Set by Terraform, not here: the server URL of your FortiCNAPP region and the
  cluster name (`lw_agent_server_url`, `prefix`), and the agent access token
  (`lw_agent_token`), which the node bootstrap stores in Secret
  `lacework-agent-token` of namespace `lacework-agent`. Without a token the app
  is not deployed.
- The nodes and their workloads can take up to an hour to show up in
  FortiCNAPP.
