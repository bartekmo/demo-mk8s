This directory contains all the apps to be deployed and visible in ArgoCD.

### demo apps

Demo apps are the apps available in IDE and in GitLab.

#### wordpress

Wordpress is deployed but its image points to an empty space in local gitlab's image repository, so the deployment is stalled in failed state. It will complete after you trigger wordpress image build (by committing and pushing to gitlab).

Wordpress image code is added to the **code** server and available in IDE and its terminal with local gitlab set as the origin. Go to https://code.YOU.DOMAIN, open projects/wordpress, commit and push.

#### codeshell

This GitLab project builds and automatically deploys image used for Code server terminal shell. Initial build is triggered automatically after deployment.