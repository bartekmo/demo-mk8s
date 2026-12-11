# zabbix

Zabbix 7.0.25 for the demo cluster, at `https://zabbix.<your domain>`.

**Intentionally vulnerable.** The web image is pinned to a release from before
the PHP2Shell fix (CVE-2026-109618, CVE-2026-109619: code execution without
login). Never reuse it outside the demo lab.

- `Dockerfile` - the web frontend image, built by this project's pipeline.
- `.gitlab-ci.yml` - source code scan, build, image scan, deploy. The scans only
  report: findings mark the job with a warning and never stop the build.
- `deploy/zabbix/` - Helm chart, deployed by Argo CD into namespace `zabbix`.
  The pipeline writes the tag of each new image to `deploy/zabbix/image.yaml`.

The Zabbix server runs the unmodified upstream image. The database is the shared
MariaDB (project demo-apps/mariadb): a job creates database and user `zabbix`
there before the first deployment.

Log in as `demo` through authentik (SAML): open the Zabbix tile in authentik, or
click "Sign in with Single Sign-On (SAML)" on the login page. The web pod's
`setup` container (`templates/setup.yaml`) configures this on every start,
before the frontend is reachable. If authentik's signing certificate changes,
restart the `zabbix-web` deployment.

If SSO doesn't work, log in as `Admin`. The password is in Secret `zabbix-admin`
(namespace `zabbix`) and replaces Zabbix's well-known default.

## Monitoring

Zabbix monitors the services of the cluster out of the box: one host per service
in group "Demo cluster" (Monitoring > Hosts), with an alert per check. The list
is `monitoring.services` in `deploy/zabbix/values.yaml`. Change it there and
push; changes made to these hosts in the UI are overwritten on the next start of
the web pod. Hosts you add yourself in the UI are left alone.

The checks only test that services answer over the network. Zabbix has no access
to the Kubernetes API, because whoever exploits it would get that access too.

## Fixing the vulnerability

To fix the vulnerability, change the tag in `Dockerfile` (and `image.tag` /
`server.image` in `deploy/zabbix/values.yaml`) to a current 7.0 release and push.
