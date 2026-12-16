# Maintainer checklist

Steps for a release. `VERSION` is the new version, for example 0.5.13.

1. Bump the version in `package.json` (`version` and `consolePlugin.version`), the root of `package-lock.json`, the output tag in `deploy/build.yaml`, the ZIP name in `deploy-resource-relationships.sh` and the quick start in `README.md`. Update `RELEASE-NOTES.md`.
2. Build on Node 22: `npm ci && npm run build`. The release ZIP is the repository tree under `resource-relationships/` plus `dist/`.
3. Regenerate `SHA256SUMS` over every file in the ZIP except `SHA256SUMS` itself and commit it with the version bump. From the extracted ZIP, `sha256sum -c SHA256SUMS` must pass.
4. Merge once the Image check passes. The merged tree must match the reviewed one; rebuild the ZIP if it doesn't.
5. Tag the merge commit `vVERSION`. Never move or reuse a tag. The tag run publishes one image as `ghcr.io/singlecheeze/resource-relationships:VERSION-ocpMINOR` for each minor in `OCP_MINORS`, plus `:VERSION`, and refuses to overwrite a tag that exists.
6. Check that all the tags have one digest, that the `org.opencontainers.image.revision` label is the tagged commit and that an anonymous pull works.
7. Create the GitHub release from the existing tag, use `RELEASE-NOTES.md` as the body and attach `resource-relationships-vVERSION.zip`.

The supported OpenShift minors live in two places that must agree: `consolePlugin.dependencies` in `package.json` and `OCP_MINORS` in `.github/workflows/image.yml`.
