# CNPG Cluster Helm Chart

A Helm chart for deploying a PostgreSQL cluster managed by
[CloudNativePG (CNPG)](https://cloudnative-pg.io/) on Kubernetes. The chart can
also create an image catalog, database roles, monitoring resources, and
optional backup and secret-management resources.

## Features

- CNPG `Cluster` with configurable PostgreSQL settings, storage, resources, and
  pod anti-affinity
- Namespaced `ImageCatalog` or cluster-scoped `ClusterImageCatalog`
- Optional `DatabaseRole` resources and credentials
- Optional Barman Cloud object storage and scheduled backups
- Optional `PodMonitor` and Azure Key Vault `SecretStore` resources

## Prerequisites

- Kubernetes cluster
- Helm 4
- [CloudNativePG operator](https://cloudnative-pg.io/documentation/current/installation_upgrade/)
  installed in the cluster
- A Kubernetes storage class for PostgreSQL data

Before enabling optional resources, install their corresponding integrations:

- `objectStore.enabled` or `scheduledBackup.enabled` requires the CNPG Barman
  Cloud plugin.
- `podMonitor.enabled` requires the Prometheus Operator CRDs.
- `externalSecretStore.enabled` requires External Secrets Operator. The Azure
  Key Vault provider also requires its workload identity prerequisites.

## Quick start

Create a `values.yaml` file. The chart requires a storage class and size, plus
a PostgreSQL image. By default, provide a direct image name:

```yaml
cluster:
  instances: 3
  databaseName: app
  imageName: ghcr.io/cloudnative-pg/postgresql:18.6

storage:
  size: 10Gi
  storageClass: standard
```

To use an ImageCatalog instead, set `imageCatalog.enabled: true`, configure
`cluster.imageCatalogRef.major`, and add the matching image to
`imageCatalog.images`.

Install a published chart from GitHub Container Registry:

```sh
helm upgrade --install app oci://ghcr.io/joshua-nixon/cnpg-cluster \
  --version 0.1.0 \
  --namespace databases \
  --create-namespace \
  --values values.yaml
```

## Validate and test

Run all tests from the repository root. The test runner runs the Helm unittest
suites in `chart/tests` and validates rendered manifests with kubeconform. Helm,
the Helm unittest plugin, and kubeconform are required:

```sh
bash run_tests.sh
```

Install the plugin if it is not already available:

```sh
helm plugin install https://github.com/helm-unittest/helm-unittest.git --verify=false
```

## Upgrade and uninstall

Apply updated chart values with the same Helm release:

```sh
helm upgrade app oci://ghcr.io/joshua-nixon/cnpg-cluster \
  --version 0.1.0 \
  --namespace databases \
  --values values.yaml
```

Remove the Helm release with:

```sh
helm uninstall app --namespace databases
```

Removing the release does not necessarily remove persistent volumes or
resources managed by the CNPG operator. Review your cluster's retention and
backup policies before uninstalling.