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
- Helm 3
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

Create a `values.yaml` file. The chart requires a storage class and size, plus a
PostgreSQL major version with a matching image catalog entry. For example:

```yaml
cluster:
  instances: 3
  databaseName: app
  imageCatalogRef:
    major: 18

imageCatalog:
  images:
    - major: 18
      image: ghcr.io/cloudnative-pg/postgresql:18.6

storage:
  size: 10Gi
  storageClass: standard
```

Install the chart from this repository:

```sh
helm upgrade --install app ./charts/cnpg-cluster \
  --namespace databases \
  --create-namespace \
  --values values.yaml
```

The chart creates a CNPG `Cluster` and an `ImageCatalog` by default, both named
with the generated chart fullname (for this example, `app-cnpg-cluster`). The
example uses the chart's default `initdb` bootstrap method. Review
[the chart's default values](charts/cnpg-cluster/values.yaml) for additional
settings before using it in production.

## Validate and test

Render the chart locally to inspect the generated Kubernetes manifests:

```sh
helm template app ./charts/cnpg-cluster \
  --namespace databases \
  --values values.yaml
```

Run all tests from the repository root. The test runner executes `test.sh` in
each immediate subdirectory of `tests`; the tests require Helm and `yq`:

```sh
bash tests/run_all.sh
```

## Upgrade and uninstall

Apply updated chart values with the same Helm release:

```sh
helm upgrade app ./charts/cnpg-cluster \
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