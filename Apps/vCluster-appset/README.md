# OIDC-enabled vClusters

This Helm chart creates an Argo CD `AppProject` and the `infra.vclusters` `ApplicationSet`. The ApplicationSet deploys `vclusters.count` vClusters named `vcluster-1` through `vcluster-N` using the shared OIDC settings in `values.yaml`.

The group ID from `entraID.groupID` is resolved by Helm and embedded in the raw ClusterRoleBinding manifest applied inside each vCluster using vCluster's experimental [`manifests`](https://www.vcluster.com/docs/vcluster/configure/vcluster-yaml/experimental/deploy) feature.
