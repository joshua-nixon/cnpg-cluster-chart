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

Install a published chart from GitHub Container Registry:

```sh
helm upgrade --install app oci://ghcr.io/joshua-nixon/cnpg-cluster \
  --version 0.1.0 \
  --namespace databases \
  --create-namespace \
  --values values.yaml
```

The chart creates a CNPG `Cluster` and an `ImageCatalog` by default, both named
with the generated chart fullname (for this example, `app-cnpg-cluster`). The
example uses the chart's default `initdb` bootstrap method. Review
[the chart's default values](chart/values.yaml) for additional
settings before using it in production.

For a private package, authenticate with `helm registry login ghcr.io` before
installing. The package visibility may need to be changed in GitHub Packages
before it can be installed without authentication.

## Publishing a release

Set `version` in [Chart.yaml](chart/Chart.yaml) to the desired chart version
and create a GitHub release with a matching tag, such as `v0.1.0` or `0.1.0`.
When the release is published, the release workflow packages the chart, pushes
it to `oci://ghcr.io/<repository-owner>/cnpg-cluster`, and attaches the `.tgz`
archive to the release. The repository owner in the OCI path is lowercase. The
workflow uses `GITHUB_TOKEN` with package and release write permissions.

## Validate and test

Render the chart locally to inspect the generated Kubernetes manifests:

```sh
helm template app ./chart \
  --namespace databases \
  --values values.yaml
```

Run all tests from the repository root. The test runner runs the Helm unittest
suites in `chart/tests`; Helm and the Helm unittest plugin are required:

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