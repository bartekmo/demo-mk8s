# mariadb

Shared MariaDB server for the demo apps, deployed by Argo CD.

- `deploy/mariadb/` - Helm chart (official `mariadb` image). Argo CD deploys
  every `deploy/<name>/` directory of this project as app `<name>` into
  namespace `<name>`; changes pushed here are rolled out automatically.
- In-cluster address: `mariadb.mariadb.svc.cluster.local:3306`.
- Passwords are not stored here: Secret `mariadb-bootstrap` (namespace
  `mariadb`) is generated in-cluster by the node bootstrap, and each app gets a
  copy of its own DB user's password in its namespace.
