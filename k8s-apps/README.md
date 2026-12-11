This directory contains the platform apps deployed by ArgoCD (one app per directory).

### demo apps

Demo apps are not here: their code lives in GitLab projects (group **demo-apps**), available in the IDE and in GitLab. Argo CD deploys every `deploy/<app>/` directory of the GitLab projects listed in `gitlab_appset_repos` ([tf-infra/main.tf](../tf-infra/main.tf)). This repo only holds their initial content:

- [gitlab/seed/](gitlab/seed/) - committed by GitLab when a project is created (codeshell, mariadb, zabbix)
- [code-server/workspace/](code-server/workspace/) - uncommitted changes prepared in the IDE's clone (wordpress)

#### wordpress

Not deployed until the first push. The WordPress source is imported from upstream; the IDE's clone adds (uncommitted) the Dockerfile, the GitLab pipeline and the Helm chart in `deploy/wordpress`. Go to https://code.YOU.DOMAIN, open projects/wordpress, commit and push: Argo CD creates the app from the chart, the pipeline builds the image and writes its tag to `deploy/wordpress/image.yaml`.

#### mariadb

Database server shared by the demo apps, deployed from the start from GitLab project demo-apps/mariadb (`deploy/mariadb`).

#### zabbix

Intentionally vulnerable (PHP2Shell) Zabbix, public at https://zabbix.YOUR.DOMAIN. GitLab project demo-apps/zabbix holds the Dockerfile, the pipeline (scans only report, they never fail it) and the Helm chart in `deploy/zabbix`. It uses the shared mariadb: a job creates its database and user there before the deployment. It monitors the other services out of the box (`monitoring.services` in the chart's values). To take it offline, delete `deploy/zabbix` in the GitLab project.

#### codeshell

This GitLab project builds and automatically deploys image used for Code server terminal shell. Initial build is triggered automatically after deployment.
