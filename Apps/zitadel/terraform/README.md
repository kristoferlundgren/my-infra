# Zitadel Terraform job

This chart applies a Terraform configuration that creates a Headlamp project and
Web OIDC application in the default Zitadel organization. It then creates the
`zitadel-oidc` Secret in the `headlamp` namespace for the Headlamp chart to consume.

## Prerequisite

Provide the `zitadel-terraform-auth` Secret with an `access-token` key containing
an IAM owner PAT. The Zitadel chart creates an `iam-admin-pat` Secret during
initial setup; its `pat` file ends in a newline, which must be removed before
using it as the Terraform provider's access token. Keep the PAT out of Git.
Alternatively, create a machine user/PAT and use `Apps/zitadel/secrets/seal.sh`.
The job cannot complete until Zitadel is ready and the PAT Secret exists.

The job runs as an Argo CD Sync hook so it can bind the Terraform state PVC
when the storage class uses `WaitForFirstConsumer`.

## Redirect URL assumption

The configured callback is `http://headlamp.localhost/oidc-callback` and the
post-logout URL is `http://headlamp.localhost/`, matching the repo's current
`.localhost` development ingress setup. Change these values in `values.yaml` if
the Headlamp hostname or scheme differs. Zitadel's issuer URL is configured as
`http://zitadel.localhost`.

## Terraform state

The job keeps local Terraform state on the `zitadel-terraform-state` PVC so
subsequent syncs update the same project and application. Terraform state
contains the generated OIDC client secret. Protect the PVC and its backing
storage accordingly; use an encrypted remote backend if one is available.
