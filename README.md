# "On-prem" kubernetes demo lab for FortiCNAPP

This repo hosts code to create a demo Kuberenetes cluster to be integrated with FortiCNAPP. The goal is to demonstrate all the integrations available for K8s running without leveraging any public cloud integrations.

## Demo components

This demo includes a kuberenetes cluster based on microk8s deployed in GCP. The cluster is hosting the following:
- argocd deploying and managing platform applications from [k8s-apps](k8s-apps) and demo applications from GitLab projects
- GitLab CE as example CI/CD engine, code and image repository
- code-server as IDE for editing code in GitLab
- authentik for SSO, pre-seeded with a **demo** user account
- sample repo building custom shell for code-server
- sample repo building and deplpoying a wordpress application
- sample repo deploying mariadb for wordpress
- sample repo deploying the FortiCNAPP agent (DaemonSet)

### Scenario

Your GitLab has these projects in the **demo-apps** group:
- codeshell - single-file repository with a Dockerfile. Pushing it will automatically rebuild your terminal shell. Initial build is automatically triggered during deployment so you get a set of cli tools useful in this lab
- wordpress - copy of wordpress repo. Initial state is with modified but **not committed** changes (Dockerfile, CI pipeline and the Helm chart in `deploy/wordpress`). Commit and push to trigger the first build and deployment - until then WordPress is not deployed at all.
- mariadb - Helm chart of the database server shared by the demo apps (`deploy/mariadb`), deployed from the start
- lacework-agent - Helm chart of the FortiCNAPP agent on every node (`deploy/lacework-agent`), deployed from the start when you provide an agent token (`lw_agent_token`)

Argo CD deploys every `deploy/<app>/` directory of the mariadb, lacework-agent and wordpress projects as app `<app>`, so all demo app code - application, image, pipeline and deployment - lives in GitLab.

## Scanners

The following controls are available when securing this demo setup:

- k8s agent
- image repository scanner
- IaC code security scanner
- workload source code security scanner against git repo
- workload source code scanner in CI/CD

See [integrations.md](integrations.md) for more details on using scanners.

## Deployment steps

### Before you deploy

All services are configured to get let's encrypt certificates and are dispatched from single public address based on hostname, so it is a good idea to get a publicly resolvable DNS domain.

Parts of the deployment will integrate your environment with FortiCNAPP. Your life will be easier if you get an API key and inline scanner token before deployment and pass them to terraform. API keys can be generated in **Settings >> API keys** and for inline scanner token go to **Settings >> Container registries >> Add new >> Inline scanner**. For the k8s agent create an agent access token in **Settings >> Agent tokens**

### Deploy

1. Provide your domain name and email as `dns_root` and `acme_email` variables
1. Provide your FortiCNAPP API key details in variables `lw_account`, `lw_subaccount` (optional), `lw_api_key`, `lw_api_secret` and your inline scanner authorization token in `lw_inline_token`.
1. To deploy the FortiCNAPP k8s agent, provide your agent access token in `lw_agent_token` and the agent server URL of your region in `lw_agent_server_url` (default `https://api.lacework.net`; EU: `https://api.fra.lacework.net`). The cluster shows up in FortiCNAPP under the name given in `prefix`.
1. Deploy terraform (note: terraform will try to pull GCP authentication from environment, if you want to provide a key instead you have to modify provider block in main.tf): `cd tf-infra; terraform init && terraform apply`
1. After deployment wait few minutes, you can monitor progress in instance serial log (you're good once all you see is 'apparmor="AUDIT"')
1. In the meantime set a wildcard DNS record for *.YOUR.DOMAIN pointing to the IP address of load balancer (`output.lb_ip`)
1. there's a *demo* user account created for you. Get its password with `terraform output -raw demo_password`. Admin accounts (needed for troubleshooting and advanced use-cases only): `terraform output -raw akadmin_password` (authentik) and `terraform output -raw gitlab_root_password` (GitLab user root)
1. go to https://auth.YOUR_DOMAIN and log in as user 'demo'. You'll get links to all lab components
1. go to ArgoCD to see if all the components deployed (all should be green)
1. go to code to start working

### Triggering wordpress deployment

1. go to https://code.YOUR.DOMAIN
1. log in via authentik as **demo**
1. open folder **projects/wordpress**
1. in source control on the left first **stage** all changes, then **commit** and **push** changes
1. switch to GitLab plugin in code by clicking its tanuki ("fox") icon on the left and observe the pipelines running (first run takes few minutes). You can also go straight to GitLab instance at https://gitlab.YOUR.DOMAIN