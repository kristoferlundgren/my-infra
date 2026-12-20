#!/usr/bin/env bash
set -euo pipefail

# Exports kubeconfig for all vClusters in the current management context
# and sets up OIDC contexts for each vCluster.
# Usage:
#   MANAGEMENT_CONTEXT=<context> ./kubeconfig-export.sh
#   or rely on the current kubectl context if MANAGEMENT_CONTEXT is not set.
# Output kubeconfig will be written to $HOME/.kube/vclusters.kubeconfig

management_context=${MANAGEMENT_CONTEXT:-$(kubectl config current-context)}
output="$HOME/.kube/vclusters.kubeconfig"

mkdir -p "$HOME/.kube"
workdir=$(mktemp -d "$HOME/.kube/vclusters.XXXXXX")
tmp="$workdir/combined"
part="$workdir/part"
merged="$workdir/merged"
trap 'rm -rf "$workdir"' EXIT

clusters=$(vcluster --context "$management_context" --output json list)
count=$(jq 'length' <<<"$clusters")
if [ "$count" -eq 0 ]; then
  echo "No vClusters found for context $management_context" >&2
  exit 1
fi

while IFS=$'\t' read -r name namespace; do
  [ -n "$name" ] || continue
  vcluster --context "$management_context" connect "$name" -n "$namespace" --print > "$part"
  if [ ! -s "$part" ]; then
    echo "vcluster connect produced no kubeconfig for $name" >&2
    exit 1
  fi
  context=$(kubectl --kubeconfig "$part" config get-contexts -o name)
  if [ -z "$context" ]; then
    echo "No context found in generated kubeconfig for $name" >&2
    exit 1
  fi
  kubectl --kubeconfig "$part" config rename-context "$context" "$name"
  if [ -s "$tmp" ]; then
    KUBECONFIG="$tmp:$part" kubectl config view --raw --flatten > "$merged"
    mv "$merged" "$tmp"
  else
    mv "$part" "$tmp"
  fi
done < <(jq -r '.[] | [.Name, .Namespace] | @tsv' <<<"$clusters")

contexts=$(kubectl --kubeconfig "$tmp" config get-contexts -o name)
if [ -z "$contexts" ]; then
  echo "No vCluster kubeconfig contexts were generated" >&2
  exit 1
fi

while IFS= read -r name; do
  cluster=$(kubectl --kubeconfig "$tmp" config view -o json |
    jq -r --arg name "$name" '.contexts[] | select(.name == $name) | .context.cluster')
  kubectl --kubeconfig "$tmp" config set-context "$name-oidc" \
    --cluster="$cluster" --user=entra-id
done <<< "$contexts"

mv "$tmp" "$output"
rm -rf "$workdir"
trap - EXIT
printf 'Wrote %s\n' "$output"
kubectl --kubeconfig "$output" config get-contexts
