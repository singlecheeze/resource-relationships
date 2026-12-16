# Resource Relationships — OpenShift console plugin

A React 18 / TypeScript / PatternFly 6 console plugin for **OpenShift 4.22 and 5.0**. Browse resources, inspect ownership and references, then right-click an object and choose **Open YAML** to view/edit it in a right-hand pane.

This is custom demo software, not a Red Hat supported product. The source, dependency lockfile, compiled plugin assets, deployment template, optional in-cluster build configuration, tests, and removal scripts are included. Cluster installation and real API behavior still require verification on your cluster; see `VALIDATION.md`.
<img width="2528" height="1277" alt="image" src="https://github.com/user-attachments/assets/15c0a7e2-21e0-432d-9028-7000231384f5" />

## What it does

- Adds **Home → Resource Relationships** to the Administrator navigation, at `/resource-relationships`.
- Loads one namespace at a time. Enter `ai-test`, `nemo`, or another namespace explicitly; this is independent of the console's global project selector.
- Discovers API types and allows choosing additional custom resource types.
- **All resources** groups inventory by kind. **Networking** groups by project or cluster scope, then purpose, then kind. Expand a kind, then use a resource's right-click or ⋮ menu.
- **Focus relationships** builds a tree from that object. Switch between outgoing and incoming relationships, and choose depth 1–4. Hover a relationship to see the field that establishes it.
- **Tabbed editors:** each resource opens in its own PatternFly tab, labeled by kind/namespace/name. Reopening the same UID selects the existing tab. A `*` marks unsaved changes. Each tab retains its YAML, validation result, permissions, and save/conflict state while inactive. The tab strip scrolls when it overflows. Tabs remain open even when the tree is refreshed or another namespace is loaded. Tabs are in-memory only; browser refresh closes them.
- **Open YAML** fetches the current object and opens the console SDK’s Monaco-based `CodeEditor` in a tab on the right. Use the same menu with a keyboard, or Shift+F10 while focused on a resource label.
- Checks update permission with `SelfSubjectAccessReview`. Users without permission get a read-only editor.
- Requires a successful server dry-run validation of the exact text before enabling Save. Save also requires an in-app confirmation.
- Retains resource UID and resourceVersion; stale updates return conflicts and preserve your text.
- Saves through the console's Kubernetes API proxy, with your logged-in permissions. There is no privileged backend or etcd connection.

## Resource descriptions and editor help (v0.5.11)

Each YAML tab now includes **About KIND**, a PatternFly expandable section with a chevron, directly above the editor. Expand it to see a plain-language overview, API version, and scope. The section remembers its expanded state independently in each mounted tab.

Built-in overviews cover the default workload, storage, networking, egress, node, AI-serving, and virtualization kinds. Lookups use API group plus kind so a same-named custom kind does not get an unrelated explanation. Other kinds use a root description from their OpenAPI/CRD schema when available; otherwise the UI explicitly provides only generic API metadata. Schema descriptions are rendered as text, not HTML.

A **circled question-mark button** next to the YAML heading has a hover/focus tooltip and opens a PatternFly help popover on click or keyboard activation. It contains the edit → validate → save workflow, schema shortcuts, suggestion preview behavior, empty-value rules, independent tabs, reload/conflict handling, permissions, and draft-loss reminders. The popover has a close button and scrolls on smaller screens. The native console editor's View Shortcuts control remains available.

## Networking view

Select **View → Networking**, enter your application namespace, enable **Include selected cluster-scoped types**, and click **Load / refresh**. Namespaces are needed to evaluate namespace selectors; access failures remain visible and do not grant extra permissions. Optional APIs appear only if discovered.

| Group | Resources and relationship coverage |
|---|---|
| Application access | Route/Ingress → Service; Gateway ↔ route parent reference; HTTP/GRPC/TCP/TLS/UDP route → backend; Gateway → GatewayClass; Ingress → IngressClass. ReferenceGrants are listed for YAML inspection. Configured references are not a claim of acceptance or cross-namespace authorization. |
| Services & endpoints | Service selectors and EndpointSlices; slice endpoint UID, addresses/readiness, or unresolved external endpoint details. Legacy Endpoints are available for inspection/ownership only. |
| Network policies | NetworkPolicy subject Pods and ingress/egress peer selector matches, CIDR details; AdminNetworkPolicy/BaselineAdminNetworkPolicy subject matching. This is not a network policy simulator. Inspect ordered administrative rules/actions in YAML. |
| Secondary & user-defined networks | NADs; Pod Multus requested vs reported attachments, including cross-project names; UserDefinedNetwork/ClusterUserDefinedNetwork inventory, owner references and cluster network namespace selection. |
| Egress | EgressIP selected Pods and observed node assignments; EgressFirewall namespace Pods and rule destination details; EgressQoS selectors; EgressService Service, eligible nodes and assigned host; AdminPolicyBasedExternalRoute source namespaces and dynamic/static next hops. |
| Infrastructure | Nodes, namespaces, ingress controllers, GatewayClasses/IngressClasses, NMState policies/enactments/state, SR-IOV policies/state/networks; cluster Network and DNS configuration objects are available for YAML inspection and generic ownership. |

Node policies connect to nodes by selector. NMState enactments connect using `nmstate.io/node` and `nmstate.io/policy` labels; observed state resources use their documented node-name identity. Interface/bond/VLAN data remain inside NodeNetworkState/NNCP YAML, not fake Kubernetes objects. No relationship is inferred solely from a similar resource name unless that identity is part of the API contract.

The networking view can additionally load ingress controller and SR-IOV configuration from `openshift-ingress-operator` and `openshift-sriov-network-operator`. This checkbox affects the next refresh. For operator installations in another namespace, enter that namespace explicitly. Other cross-namespace targets remain unresolved until their namespace is loaded; the current version does not recursively fetch all referenced projects. Use the inventory search, then **Focus relationships** for incoming/outgoing connections. Expand relationship groups; right-click actual objects to open independent YAML tabs.

Reference/rule details include non-object CIDRs and external IPs as text. Policy selection, desired configuration, and reported assignments are labeled separately. The plugin does not test packet paths, compute the combined effect of policies, validate ReferenceGrants, or infer CNI configuration from JSON embedded in a NAD. Unknown/unloaded targets are not automatically broken references.

## Expandable configuration examples (v0.5.0)

Each YAML tab has a right-hand **Configuration examples** panel with 3–5 curated use cases for supported kinds. Expand a title to mount a read-only instance of the same console CodeEditor used by the editable draft. On narrow editor workspaces, examples stack below the editor. They inherit console typography and semantic theme colors.

NMState includes five NodeNetworkConfigurationPolicy manifests: VLAN 100, MTU 9000, an active-backup bond, a Linux bridge, and a static route. The catalog also covers workload, storage, application access, policy, egress, node infrastructure, virtualization, and AI-serving resources. See [EXAMPLES.md](EXAMPLES.md) for the complete inventory.

Each example identifies its target kind/API, describes prerequisites, and links to documentation. Most examples are explicitly labeled configuration fragments rather than complete manifests. Replace illustrative names, interfaces, addresses, and values, preserve unrelated fields, and validate against your installed API before saving. The catalog is bundled and does not fetch remote YAML.

Observed resources such as NodeNetworkState show examples for their configuration resource, with an explanation. Unknown custom API kinds show an unavailable notice instead of invented fields. Examples do not insert into drafts, trigger validation, or save to the cluster; users can select and copy text explicitly. Live-cluster admission of example configurations has not been tested.

## Native editor, themes, and schema suggestions

Production uses **`CodeEditor` exported by `@openshift-console/dynamic-plugin-sdk`**, supplied by the running console: the same Monaco-based editing component family used by the console. The surrounding tab workspace and explicit dry-run/save workflow are plugin-specific. No second Monaco bundle, theme, or language worker is installed. The plain textarea in `preview/sdk.ts` is a **test substitute only** and is not part of the production plugin.

Plugin styles use PatternFly semantic tokens for colors, headings, and focus states, and inherit the console font. They do not import a global PatternFly stylesheet, override host `.pf-*`/`.co-*` selectors, define their own theme, or load fonts. The standalone preview alone loads PatternFly CSS. Native inputs inherit typography and semantic colors. The SDK editor manages its own code typography/theme. Runtime light/dark and theme-switch verification on OpenShift is still required; static checks do not prove browser rendering.

Each editor requests the exact group/version/kind schema from the cluster OpenAPI v3 endpoint, falling back to the CRD's versioned `openAPIV3Schema`. Requests use your console session. No external schema service is contacted. If access fails or no schema is published, an inline notice appears and server validation still works.

- **Ctrl+Space** offers fields at the cursor's YAML position, with descriptions, types, required/optional markers, allowed values, and documented defaults. Enum/boolean values are offered after `key:`. Defaults are described, not silently inserted.
- Monaco suggestion preview is enabled: selecting a suggestion can show faded preview text. That preview is not part of the document and cannot be sent to the server. **Tab/Enter accepts** a suggestion; **Escape dismisses** it. Accepted keys have an editable value placeholder. Fill them before validating. Empty mapping placeholders are blocked locally; remove an unused field or explicitly enter `null` if intentional.
- This is cursor-based completion, **not an always-visible overlay of every possible field**. Accepting a suggestion does change your draft. Empty accepted values are blocked until filled, removed, or explicitly set to `null`; server validation remains authoritative.
- Providers are scoped to the individual editor model and disposed on close. They do not replace global Monaco YAML settings or affect another console editor.
- Basic mappings, arrays, local `$ref`, `allOf`, and additionalProperties schema traversal are supported. Arbitrary map key names, free-form preserved fields, complex YAML keys/flow syntax, external schema references, conditional `oneOf`/`anyOf` alternatives, and CEL/cross-field validation are not inferred. The server performs authoritative validation.

## Relationship coverage

| Source | Target | Evidence / relationship |
|---|---|---|
| Any loaded object | Dependent object | `metadata.ownerReferences.uid`: owns |
| Service | Pods in its namespace | Nonempty `spec.selector`: selects (label match, not readiness) |
| Pod | Node | `spec.nodeName`: runs on |
| Pod | ServiceAccount | `spec.serviceAccountName`: uses |
| Pod | PVC | `spec.volumes[].persistentVolumeClaim.claimName`: mounts |
| Pod | ConfigMap / Secret name | Volumes, projected sources, env, envFrom; includes init and ephemeral containers |
| Pod | Image pull Secret name | `spec.imagePullSecrets` |
| PVC | PV / StorageClass | `spec.volumeName` / `spec.storageClassName` |
| PV | Claim | `spec.claimRef.uid` |
| Route | Service | Primary and alternate backend references |
| Ingress | Service | Default backend and HTTP path backends |
| EndpointSlice | Service / endpoint object | Service-name label and endpoint target references |

Owner references work for loaded AI and virtualization CRs without custom rules. The defaults include InferenceService, LLMInferenceService, LeaderWorkerSet, VirtualMachine, VirtualMachineInstance, and DataVolume when discovered. **Their non-owner relationships are not inferred automatically**. For example, VM disk references and arbitrary CRD fields need explicit resolvers in `src/lib/graph.ts`.

Secrets are never listed or opened by this version. Their names appear under **References outside the loaded graph** when you select a referring object. A missing target may be outside the selected scope, forbidden, excluded, deleted, or not loaded; it is not proof of a broken reference.

## Install from the published image

Each version tag publishes the plugin image to GitHub Container Registry (see `.github/workflows/image.yml`): `ghcr.io/singlecheeze/resource-relationships:<version>-ocp4.22`, `:<version>-ocp5.0` (the same image) and `:<version>`. To deploy it without building anything:

```bash
export IMAGE=ghcr.io/singlecheeze/resource-relationships:0.5.13-ocp4.22   # or -ocp5.0 on OpenShift 5.0
bash scripts/deploy.sh
```

The image also carries a default HTTPS config on port 9443 (certificate at `/var/serving-cert`), so console-plugin catalogs such as OpenShift Community Tools can install it with their own manifests.

## Quick deployment: build inside OpenShift using included assets

Prerequisites: OpenShift 4.22 or 5.0, `oc`, Python 3, cluster-admin access for installing/enabling the plugin, a working internal image registry, and build-node access to the UBI nginx image. The build tools need no access to etcd. No Helm installation is required.

Extract this archive and enter its directory:

```bash
unzip resource-relationships-v0.5.13.zip
cd resource-relationships
oc login https://api.YOUR-CLUSTER:6443

oc create namespace resource-relationships --dry-run=client -o yaml | oc apply -f -
oc apply -n resource-relationships -f deploy/build.yaml

# Only submit the runtime Dockerfile and compiled assets, not node_modules.
build_context=$(mktemp -d)
cp Dockerfile.prebuilt nginx.conf "$build_context/"
cp -R dist "$build_context/"
oc start-build resource-relationships -n resource-relationships \
  --from-dir="$build_context" --follow --wait
rm -rf "$build_context"

export IMAGE=image-registry.openshift-image-registry.svc:5000/resource-relationships/resource-relationships:v0.5.13
bash scripts/deploy.sh
```

The image carries a default `nginx.conf`: HTTPS on 9443 with the serving certificate at `/var/serving-cert/tls.crt` and `tls.key`, as generic console-plugin installers mount it. `deploy/plugin-template.yaml` mounts its own config (certificate at `/var/cert`) over it, so this deployment is unchanged.

The Deployment and ImageStream use the same namespace, allowing the service account's normal same-project image pull authorization. If your cluster disables that default, grant only the needed image-pull access.

The script verifies the OpenShift minor version, creates/applies the objects, waits for the plugin rollout, and appends its name to the console configuration. It preserves other enabled plugins and guards concurrent edits with a resourceVersion test. It never enables a plugin whose Deployment has failed to become ready.

After the console reconciles, refresh the browser and open **Administrator → Home → Resource Relationships**. You may need a full browser refresh to load a newly enabled plugin. A direct URL is:

```text
https://YOUR-CONSOLE-HOST/resource-relationships
```

If the build fails, inspect `oc logs -n resource-relationships build/BUILD-NAME`. The built-in registry must be available for the BuildConfig's ImageStream output. Use the external registry workflow below if it is disabled.

## Alternative: build and push with Podman

This performs the full source build in a container. It needs network access to npm and the UBI registries.

```bash
export IMAGE=quay.io/YOUR-ORGANIZATION/resource-relationships:v0.5.13
podman build --platform linux/amd64 -t "$IMAGE" .
podman push "$IMAGE"
bash scripts/deploy.sh
```

Use a CPU architecture matching your cluster. For a private registry, create an image pull secret **before** the Deployment needs to pull the image:

```bash
oc create namespace resource-relationships --dry-run=client -o yaml | oc apply -f -
# Create/import your registry credentials through your normal process.
# Then add imagePullSecrets to spec.template.spec in deploy/plugin-template.yaml:
# imagePullSecrets:
#   - name: your-pull-secret
```

`PLUGIN_NAMESPACE` optionally changes the installation namespace. The plugin name and route remain `resource-relationships`. If using the internal registry in a different namespace, change the IMAGE path and apply `deploy/build.yaml` there as well.

For disconnected builds, mirror the UBI base images and change both Dockerfiles. `Dockerfile.prebuilt` uses the included `dist/` and needs no npm access; it still needs its runtime base image. No CDN, external JavaScript, or external fonts are fetched at runtime.

## Use the explorer and editor

1. Enter a namespace and choose types under **Resource types**.
2. Enable **Include selected cluster-scoped types** to load Nodes, PVs, and StorageClasses if permitted. This lists those selected types cluster-wide, not just objects related to your namespace.
3. Click **Load / refresh**. API failures appear explicitly; accessible kinds still load.
4. Expand a kind. Right-click a resource and choose **Focus relationships**.
5. Choose outgoing or incoming relationships. Objects can appear multiple times because the underlying relationships form a graph. Cycles stop at a repeated object.
6. Right-click any loaded object and choose **Open YAML**. It is fetched again to avoid editing the inventory snapshot.
7. Edit YAML, click **Validate on server**, review it, then **Save changes**.

Example demo: Deployment → owns ReplicaSet → owns Pod → mounts PVC → bound to PV. Start at a Pod and choose incoming to see its ReplicaSet and matching Services. Use an OpenShift Route as the root to follow Route → Service → Pods.

### Save semantics and conflicts

The editor uses HTTP PUT (replace), not server-side apply. Removing fields from YAML can clear them; Kubernetes defaulting/admission still applies. It does not create objects. It does not allow changing kind, apiVersion, name, namespace, UID, or resourceVersion. `status` and `metadata.managedFields` are hidden and retained from the fetched baseline, and no status-subresource writes occur.

Dry-run is sent with `dryRun=All` and `fieldValidation=Strict`. Validation may fail for immutable fields, unavailable admission webhooks, unknown fields, or missing permission. A successful dry-run does not guarantee a later save: permissions or server state can change between the requests.

A 409 conflict leaves your edits in the editor. Copy them somewhere safe, click **Reload YAML**, and reapply to the new version. There is deliberately no force-save or automatic merge. Successful saves update that object in the local graph; refresh to reload all other objects changed by controllers.

Switching tabs and refreshing the graph preserve all editor drafts. Closing a dirty tab or reloading its YAML prompts before discarding that draft. Tabs with requests in progress cannot be closed. Browser unload protection is also installed. **Other console SPA navigation is not intercepted**; save or copy your edits before changing console pages. Drafts are not persisted to browser storage.

## Architecture and permissions

- `src/components/RelationshipsPage.tsx`: inventory, PatternFly tree, context menu, right-hand pane.
- `src/components/YamlPane.tsx`: fetch, permission check, edit, dry-run, save.
- `src/lib/graph.ts`: explicit relationship rules, UID ownership, cycle/depth limits.
- `src/lib/api.ts`: preferred-version discovery, scoped list requests, console fetch wrapper.
- `src/lib/editor.ts`: YAML parser, unfilled-value protection, and identity/version guards.
- `src/lib/networking.ts`: networking inventory groups and explicit relationship resolvers.
- `src/components/ConsoleYamlEditor.tsx`: host editor and model-scoped completion provider.
- `src/lib/schema.ts` / `schema-api.ts`: YAML context and versioned OpenAPI/CRD schema retrieval.
- `deploy/plugin-template.yaml`: service account, HTTPS nginx, Deployment, Service, ConsolePlugin.
- `deploy/build.yaml`: optional binary BuildConfig and ImageStream.
- `scripts/plugin-state.py`: concurrency-safe console enable/disable.

The plugin pod only serves static files. Its service account has no resource-reading or writing role and no mounted token. API calls happen in the user's console session. Installation requires administrator rights; use afterward requires normal `get/list` access and `update` for edits, plus permission to create self-subject access reviews (normally available to authenticated users). Discovery visibility does not imply list access. A failed permission review makes the editor read-only; the API server remains authoritative.

HTTPS uses OpenShift service-serving certificates. No Route is needed for plugin assets; the console connects to the Service. If namespace NetworkPolicies restrict ingress, permit traffic from `openshift-console` to TCP 9443. Redeploy/restart the plugin when its serving certificate rotates so nginx loads the new certificate; this simple package does not include a certificate-reload controller.

## Source development

Use Node.js 22+ and npm. Dependencies are pinned in `package.json` and `package-lock.json` to the versions used for this build.

```bash
npm ci
npm run typecheck
npm test
npm run build
```

Local console development, in two terminals:

```bash
# Terminal 1
npm start

# Terminal 2: use the exact console image from your 4.22 cluster.
oc login https://api.YOUR-CLUSTER:6443
export CONSOLE_IMAGE=$(oc -n openshift-console get deployment console \
  -o jsonpath='{.spec.template.spec.containers[0].image}')
npm run start-console
```

Then open `http://localhost:9000/resource-relationships`. The template's local-console script disables authentication and uses your oc token; run it only on a trusted development host. The in-cluster deployment uses normal console authentication.

DOM interaction tests (no browser download or cluster required):

```bash
npm run test:dom
```

For mocked browser tests (no cluster needed):

```bash
npx playwright install chromium
npx webpack --config webpack.preview.cjs
npm run test:ui
```

`preview/` is only a test harness. It is not packaged into the production plugin. Tests mock the API; they do not substitute for real cluster acceptance.

## Limits and scope

- Snapshot loading, not live watch; click refresh to see controller updates.
- One application namespace at a time, with optional selected cluster-scoped resources and ingress/SR-IOV operator namespace reads.
- Maximum 2,000 objects per type with a warning when truncated; lists are paginated in 500-item chunks. API discovery/list concurrency is limited to five requests.
- Inventory renders at most 150 filtered objects; search narrows it. A focused tree is capped at 200 nodes and 1–4 levels. These limits are displayed in the UI.
- No inference from similarly named resources or arbitrary labels. Shared application labels alone are not proof of a dependency.
- Only discovered preferred API versions are offered. Custom APIs that cannot be discovered/listed are reported or absent.
- Uses the host console CodeEditor with YAML highlighting and scoped schema suggestions. No diff viewer.
- UI strings are English. Theme colors follow PatternFly tokens.
- OpenShift compatibility is declared as `>=4.22.0-0 <5.1.0-0`: OpenShift 4.22 and 5.0. The OpenShift 5.0 console (console 4.23) resolves the plugin API as the cluster version, for example 5.0.4; this build, made with the 4.22 SDK, was loaded and used on an OpenShift 5.0.4 console (tree, YAML editor, server validation, save, conflict handling). Rebuild and test against the matching console template/SDK before widening it further. Installing a plugin is not a guarantee of compatibility after a console upgrade.

## Troubleshooting and removal

```bash
oc get consoleplugin resource-relationships -o yaml
oc get console.operator.openshift.io cluster -o jsonpath='{.spec.plugins}'
oc -n resource-relationships get pods,svc,secrets
oc -n resource-relationships logs deployment/resource-relationships
oc -n openshift-console get pods
```

- Missing menu: verify enabled plugins, wait for console reconciliation, refresh the browser.
- Asset errors: inspect plugin logs, service certificate, port 9443, NetworkPolicies, browser console and network requests.
- Permission notices: run `oc auth can-i list pods -n YOUR-NAMESPACE` as the affected user; do not grant cluster-admin merely to make the tree complete.
- Disabled Save: update access is denied, YAML has not changed, a request is busy, or the exact edited text has not passed server validation.
- Broken console after enabling: disable this plugin using the CLI, or temporarily load the console with `?disable-plugins=resource-relationships`.

Disable only, retaining the deployment:

```bash
python3 scripts/plugin-state.py disable
```

Remove the runtime plugin objects:

```bash
bash scripts/undeploy.sh
```

The script retains the namespace and optional BuildConfig/ImageStream. To remove the optional build resources, explicitly run:

```bash
oc delete -n resource-relationships -f deploy/build.yaml
```

Use unique image tags for updates, rebuild, and run the deploy script with the new IMAGE. Existing revisions can be inspected with `oc rollout history deployment/resource-relationships -n resource-relationships`. The deploy script restarts the workload even when the image reference is unchanged, but prefer unique tags/digests for reproducibility.

## References

- https://github.com/openshift/console-plugin-template/tree/release-4.22
- https://docs.redhat.com/en/documentation/openshift_container_platform/4.22/html/web_console/dynamic-plugins
- https://www.patternfly.org/components/tree-view/
- https://kubernetes.io/docs/concepts/overview/working-with-objects/owners-dependents/
- https://kubernetes.io/docs/reference/using-api/api-concepts/

Based on the Apache-2.0 OpenShift console plugin template; its LICENSE is retained.

## Upgrade from v0.1.0, v0.2.0, or v0.3.0

Rebuild the image from this package and deploy it with the new `v0.5.11` tag. For the in-cluster workflow, reapply `deploy/build.yaml` (its output tag is now v0.5.11), submit the new `dist/` and `Dockerfile.prebuilt`, and run `scripts/deploy.sh` with IMAGE ending in `:v0.5.11`. The ConsolePlugin name and route are unchanged. Save any open drafts before refreshing the console to load the new plugin.

## v0.5.1 serving-image permissions fix

Both Dockerfiles explicitly normalize static assets to mode 0644 and directories to 0755, and ensure the parent path is traversable by the arbitrary UID assigned by OpenShift. This avoids relying on permissions inherited from the base image, archive extraction, or binary build context. Permission changes run only during image construction; runtime remains non-root with a read-only root filesystem.

The nginx entrypoint uses `-e stderr` so startup logging does not attempt the compiled-in `/var/log/nginx/error.log` path before the mounted configuration is loaded. The configuration already sends runtime logs to stdout/stderr and puts temporary files and the PID in the writable `/tmp` volume.

If v0.5.0 returns 403 for `/plugin-manifest.json`, rebuild from this package and deploy the new v0.5.11 tag using the quick-deployment commands above. Restarting the old image cannot fix its filesystem permissions. Do not disable the read-only filesystem or grant an anyuid SCC for this fix.

After deployment, check `oc logs -n resource-relationships deployment/resource-relationships -c plugin --tail=50`. Readiness requests should return 200. For further diagnosis, run:

```bash
oc exec -n resource-relationships deployment/resource-relationships -c plugin -- sh -c 'id; ls -ld /usr /usr/share /usr/share/nginx /usr/share/nginx/html; ls -l /usr/share/nginx/html/plugin-manifest.json; test -r /usr/share/nginx/html/plugin-manifest.json && echo manifest-readable'
```

## v0.5.2 editor sizing fix

The editable CodeEditor now receives an explicit viewport-relative height, bounded between 320px and 800px, with `isFullHeight={false}`. Example viewers use an explicit 352px height with the same setting. This avoids the console editor’s default percentage-height mode inside an auto-height grid, which could leave a tall outer shell but a collapsed Monaco text area. Existing native themes, schema suggestions, drafts, and save behavior are unchanged.

Rebuild and deploy the v0.5.11 image using the instructions above, then refresh the console. Verify the visible text area, switching resource tabs, resizing the browser, and expanding examples. This release retains the v0.5.1 serving-image permission and logging fixes.

## Compact layout and help (v0.5.11)

Compact spacing is now the only layout. The checkbox, density state, and local-storage preference handling have been removed. Tree lists no longer inherit extra left padding; hierarchy is retained with a 16px nested indent. Both native YAML editors use a narrower three-character line-number gutter, no unused glyph margin, and an 8px decoration gutter while retaining folding and diagnostics.

Hover or focus the circled question mark to see shortcuts and their meanings, including suggestions, acceptance, dismissal, find, undo, and validated save. Click it for the full editing/save instructions. Editor heights and text size are unchanged.

Deploy with the standalone script: `bash deploy-resource-relationships.sh resource-relationships-v0.5.11.zip`.

## Tree expansion and icons (v0.5.11)

**Expand all** and **Collapse all** appear above the tree. Expand opens all branches in the currently loaded/filtered tree; existing inventory and relationship depth/node limits still apply. Collapse retains every visible path to resources with open YAML tabs (including inactive tabs), and keeps those resource nodes expanded. Unrelated branches collapse. Individual arrows remain usable afterward; bulk actions do not close tabs or reset drafts.

Parent labels use native PatternFly icons: network connections, storage databases, policy shields, infrastructure servers, workload stacks, scheduled-job clocks, AI robots, configuration gears, and project folders. Relationship groups and unknown kinds also receive suitable fallback icons. Icons are decorative; text labels remain accessible.

## Project selector and inventory layout (v0.5.11)

The plugin uses the console SDK's native NamespaceBar and active namespace state, matching the host project selector rather than maintaining a separate textbox. Select a project, then Load / refresh. All projects uses all-namespace list requests with the same RBAC and pagination handling; optional operator namespaces are not fetched twice. Existing YAML tabs keep their own namespaces and drafts when changing projects. The Snapshot label identifies the scope actually loaded.

New trees start collapsed. Refresh collapses unrelated branches while retaining paths to open tabs; Expand all and Collapse all remain available. The kind/name filter fills the tree pane width. Resource types are a scrollable, single-column checklist of all discovered list/get-capable resource types, with kind, API resource/group and scope. Existing exclusions (Secrets and subresources) remain in effect.

Deploy: `bash deploy-resource-relationships.sh resource-relationships-v0.5.11.zip`.

## Hideable full-height tree (v0.5.11)

The visible page title and introduction are removed. Project selection, inventory controls, resource types, notices, search, expansion and relationship controls now occupy the right-hand pane above the YAML workspace. The left pane begins at the top of the page and measures the remaining viewport height, with its own scroll area.

Use **Hide tree** to give the YAML workspace the full width, and **Show tree** to restore it. The tree stays mounted, retaining expansion and selection; editor tabs and drafts also remain mounted. On narrow screens the controls/editor appear first and the visible tree is capped at 40% of viewport height to keep both areas usable. Height adapts on window resize; native Monaco automatic layout adapts to the width change.

Deploy: `bash deploy-resource-relationships.sh resource-relationships-v0.5.11.zip`.

## Explorer controls and divider toggle (v0.5.11)

The left pane now contains Project and Load / refresh on the first row, View on the next, the cluster-scope checkbox below, followed by Resource types. Search and Expand all / Collapse all share a final toolbar row, wrapping on narrow panes. Network-specific controls and notices remain with the explorer. Tree items scroll separately below these controls.

An icon-only PatternFly button on the pane divider collapses or restores the entire explorer. Its arrow changes direction and its accessible label identifies the action. The divider remains available when collapsed. It provides pane toggling, not drag resizing; no Kendo or jQuery dependency is added. YAML tabs and the empty editor prompt remain on the right. Hiding the explorer preserves tree state and drafts.

Deploy: `bash deploy-resource-relationships.sh resource-relationships-v0.5.11.zip`.

## Project width and divider alignment (v0.5.11)

The native project selector and its inner toggle fill the remaining row width up to Load / refresh. Scoped rules remove the host control’s width constraint without changing other console project selectors. The pane divider is reduced from a 28px track plus gaps to 20px with no adjacent gaps. Its arrow button uses explicit flex centering and a 32px height; the narrow-screen divider height follows the tree’s viewport cap. Outer top padding is reduced to 4px.

Deploy: `bash deploy-resource-relationships.sh resource-relationships-v0.5.11.zip`.

## Object labels (v0.5.11)

Tree object labels now show the resource name without a repeated kind prefix. Parent kind groups, editor tabs, action accessibility labels, and kind-based filtering retain kind information. Namespace suffixes remain when needed to distinguish objects across projects; relationship labels and cycle markers are unchanged.

Deploy: `bash deploy-resource-relationships.sh resource-relationships-v0.5.11.zip`.

## v0.5.11 editor layout

Configuration examples can be hidden or shown with their divider chevron without resetting drafts or expanded use cases. Guidance lives in question-circle tooltips beside Configuration examples and YAML Editors. Removed the duplicate editor Close button, YAML heading prefix, namespace/editability line, and successful schema-source line. Tab close controls and schema failure notices remain.
