# Resource Relationships v0.5.13 for OpenShift 4.22 and 5.0

This release adds OpenShift 5.0. The plugin UI and resource handling are unchanged from v0.5.12.

- Declares the console plugin API as `>=4.22.0-0 <5.1.0-0`. The OpenShift 5.0 console resolves it as the cluster version (for example 5.0.4), which the previous `<4.23.0-0` range refused, so the plugin did not load there.
- Publishes the same image as `0.5.13-ocp4.22` and `0.5.13-ocp5.0`, plus `0.5.13`.
- The deployment scripts accept OpenShift 4.22 and 5.0 clusters.

Validated on OpenShift 5.0.4: the plugin loads, the tree loads, a resource opens in the console YAML editor, server validation and a confirmed save succeed, and an external change is reported as a conflict.

## Install from the published image

```bash
export IMAGE=ghcr.io/singlecheeze/resource-relationships:0.5.13-ocp4.22   # or -ocp5.0 on OpenShift 5.0
bash scripts/deploy.sh
```

## Build in OpenShift from the prebuilt ZIP

```bash
unzip -p resource-relationships-v0.5.13.zip resource-relationships/deploy-resource-relationships.sh > deploy-resource-relationships.sh
bash deploy-resource-relationships.sh resource-relationships-v0.5.13.zip
```

Save drafts before refreshing the console. After rollout, check Home → Resource Relationships and confirm a resource opens in the YAML editor.

[Changes since v0.5.12](https://github.com/singlecheeze/resource-relationships/compare/v0.5.12...v0.5.13)
