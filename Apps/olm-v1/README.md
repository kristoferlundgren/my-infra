# OLM v1

## Purpose

OLM v1 manages the installation and lifecycle of Kubernetes Operators and extensions using ClusterCatalog and ClusterExtension resources. Use it for extensions packaged for OLM v1. Its `olm.operatorframework.io` APIs are separate from those of [OLM Classic](../olm-classic/README.md).

This app runs the controllers in `olmv1-system`, configures the cluster-scoped upstream OperatorHub catalog, and uses the existing cert-manager installation. It pins [operator-controller v1.12.0](https://github.com/operator-framework/operator-controller/releases/tag/v1.12.0).

## Documentation

- [OLM v1 documentation](https://operator-framework.github.io/operator-controller/)
- [operator-controller project](https://github.com/operator-framework/operator-controller)
