# Zarf Package `fluxcd`

Package for deploying fluxcd with zarf

### Flux sources

The optional `fluxcd-sources` component creates one Flux source object per entry in the `sources` package value (`GitRepository`, `OCIRepository`, `Bucket`, `HelmRepository`, ...).

```yaml
# my-values.yaml
sources:
  - kind: GitRepository
    metadata:
      name: podinfo
    spec:
      interval: 5m
      url: https://github.com/stefanprodan/podinfo
      ref:
        branch: master
  - kind: OCIRepository
    metadata:
      name: manifests
      namespace: apps # optional, defaults to flux-system
      labels: # optional
        zarf.dev/agent: ignore
      annotations: # optional
        example.com/owner: platform
    spec:
      interval: 10m
      url: oci://ghcr.io/stefanprodan/manifests/podinfo
      ref:
        tag: latest
```

```bash
zarf package deploy <package> --components fluxcd-sources --values my-values.yaml
```

Entries are shaped like the Kubernetes object. `spec` is passed through as-is; `apiVersion` defaults to `source.toolkit.fluxcd.io/v1` and can be set per entry.

### Flux kustomizations

The optional `fluxcd-kustomizations` component does the same for the `kustomizations` package value, creating Flux `Kustomization` objects (`apiVersion` defaults to `kustomize.toolkit.fluxcd.io/v1`).

```yaml
# my-values.yaml
kustomizations:
  - kind: Kustomization
    metadata:
      name: podinfo
    spec:
      interval: 10m
      path: ./kustomize
      prune: true
      sourceRef:
        kind: GitRepository
        name: podinfo
```

```bash
zarf package deploy <package> --components fluxcd-sources,fluxcd-kustomizations --values my-values.yaml
```

### Flux helm releases

The optional `fluxcd-helmreleases` component does the same for the `helmreleases` package value, creating Flux `HelmRelease` objects (`apiVersion` defaults to `helm.toolkit.fluxcd.io/v2`).

```yaml
# my-values.yaml
helmreleases:
  - kind: HelmRelease
    metadata:
      name: podinfo
    spec:
      interval: 10m
      chartRef:
        kind: OCIRepository
        name: podinfo-chart
      values:
        replicaCount: 2
```

```bash
zarf package deploy <package> --components fluxcd-sources,fluxcd-helmreleases --values my-values.yaml
```
