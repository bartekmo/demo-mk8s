# FortiCNAPP integrations

This document describes FortiCNAPP integrations that can be used to secure this demo and similar on-prem clusters. Some integrations are not available in this particular setup but can be used in similar ones - there are thousands of combinations how to set this up. The order is from the developer to the user.

- Code Security - IDE
- Code Security - shell
- Code Security - SCM integration

## Code Security 

### IDE Extension

FortiCNAPP extension for VSCode enables scanning directly from the IDE.

To install it in the demo environment open IDE app > click the settings > Extensions > find FortiCNAPP Code Security extension or just run in IDE terminal:

```
code-server --install-extension lacework-security.lacework-code-security
```

Required FortiCNAPP values for extension configuration (you will get them all in the API Keys download):
- Account Name
- Access Key ID
- Secret Access Key
- Subaccount Name (optional - org admins only)

### Shell

Shell session of demo user is already preauthenticated using data from terraform and has the basic CLI installed. You might want to install additional modules using `lacework component` command. Onece ready you can run manually scan of the code, eg.:

```
lacework sca scan .
```

### CI Scanner

Inline scanner integrates all scans into a single job. Scanner is based on a docker image, which works well for CI setup. `.lacework/codesec.yaml` configuration file can enable/disable individual scanners, see [documentation](https://docs2.fortinet.com/document/forticnapp/latest/administration-guide/975371) for full syntax.

In the demo lab IaC scanner is running in pipeline for codeshell and fails the pipeline if IaC violations cross the threshold. To test it try disabling the 

```
USER coder
```

line at the end of projects/codeshell/Dockerfile and push the change to GitLab.

## Vulnerabilities

### Platform - public registry scanning

If your images are hosted on a public registry, you can configure FortiCNAPP to pull images for scanning from it. This method is not available in this demo as it's running a private GitLab.

### Proxy Scanner

### Inline - shell

Inline image scanner can be executed manually from shell either using `lacework vuln-scanner` component or a stand-alone `lw-scanner` binary. `lw-scanner` and `lacework` are already installed in the demo environment, you might want to add the vuln-scanner component by running `lacework component install vuln-scanner`.

*NOTE: both components do exactly the same, but might be available in different versions.*

See [documentation](https://docs.fortinet.com/document/forticnapp/latest/administration-guide/331572/local-scanning-quickstart) for more details.

#### Authentication

Authentication to your FortiCNAPP account in the demo lab is configured using environment variables **LW_ACCOUNT_NAME** and **LW_ACCESS_TOKEN** (provided they were configured in terraform variables during lab deployment). Otherwise, authenticate to your account using command-line.

For custom docker registry (as in this demo lab) it is required to provide registry authentication. Your GitLab token is already in the environemnt variables and you can re-use it.

#### Execution

To scan an image (eg. `codeshell`) in your demo repository locally in your terminal run the following command:

```
MY_DOMAIN=$(echo $GIT_CONFIG_VALUE_2 | cut -d "@" -f 2)
lw-scanner evaluate registry.$MY_DOMAIN/demo-apps/codeshell latest --docker-server registry.$MY_DOMAIN --docker-username demo --docker-password "$GITLAB_TOKEN"
```

adding `--save` to the command above will save the results in FortiCNAPP, otherwise this scan will only print results to the console. Note that it may take some time (~3hrs?) for the assessment (scan) to show up in results.

### Inline - CI Scanning

The same scanner can be embedded in te CI pipeline. If you have configured lw_inline_token variable during deployment you will see an example `scan` stage in the codeshell project of the demo lab GitLab. If oyu have not, you can add it to project variables (you need both LW_ACCOUNT_NAME and LW_ACCESS_TOKEN) and re-run the pipeline. The code is already provided in [projects/codeshell/.gitlab-ci.yml](k8s-apps/gitlab/seed/codeshell/.gitlab-ci.yml)

You can find example CI code for different systems in [documentation](https://docs.fortinet.com/document/forticnapp/latest/administration-guide/209175/integrate-the-forticnapp-inline-scanner-with-ci-pipelines#integrate-with-ci-systems)

### CD Scanning (Kubernetes Admission Controller)



## Agent

FortiCNAPP agent runs on every node and feeds the information about the workloads and their interactions to the CNAPP platform.