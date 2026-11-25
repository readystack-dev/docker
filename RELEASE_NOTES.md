# Docker 29.10.0 — ReadyStack release `29.10.0-CE-ubuntu24.04-r1`

Generated 2026-11-17 from this release's build records and strategy. Statements that come from a single record name it in brackets; the others come from this release's strategy and build log.

## Release

- **Image:** `readystack/docker:29.10.0-CE-ubuntu24.04-r1` (linux/amd64). Index digest `sha256:cd29030a344949519131881807c48b4a096a2f805e2e3bd251126a2ef80f14e8` [`docs/provenance/LOCKED_DIGEST.txt`].
- **Image manifest digest:** `sha256:f23435b6069babe28c33610b18a06ed38f4c7193883e57d56a5ad59fbcd7dfa5` [`TARGET_DIGEST.txt`].
- **Upstream:** Docker 29.10.0 built from source at `docker-v29.10.0` of https://github.com/moby/moby — upstream notes: https://github.com/moby/moby/releases/tag/docker-v29.10.0 [`docs/provenance/BUILD_RECIPE.json`].
- **Base image:** none (`FROM scratch`): a chiselled Ubuntu 24.04 runtime, the files Canonical's chisel cut from Ubuntu's own packages (`vendored/chisel/slices.txt`, `vendored/chisel/packages.tsv`); runtime user `rootless`.
- **Build:** `source-rebuild-go`, compiled offline with `--network=none`.
- **Supersedes:** ReadyStack release `29.9.3-CE-ubuntu24.04-r3`.

## What changed in this release

- Upstream version 29.9.3 → 29.10.0.
- Minimum dependency versions ReadyStack enforces on top of upstream (raised only where upstream's own version was lower); shipped versions from the SBOM [`docs/sbom/SBOM.json`]:
  - `golang.org/x/crypto` at least `v0.56.0`: not raised, upstream already pins `v0.58.0` (shipped: `v0.58.0`)
  - `golang.org/x/net` at least `v0.62.0`: not raised, upstream already pins `v0.62.0` (shipped: `v0.62.0`)
  - `google.golang.org/grpc` at least `v1.83.2`: not raised, upstream already pins `v1.85.0` (shipped: `v1.83.2`)
  - `github.com/klauspost/compress` raised from upstream's `v1.20.2` to at least `v1.20.3` (shipped: `v1.20.3`)
  - `github.com/go-jose/go-jose/v4` at least `v4.1.6` (shipped: `v4.1.6`)
  - `github.com/moby/sys/user` at least `v0.4.1`: not raised, upstream already pins `v0.5.0` (shipped: `v0.4.1`)
- This release moves Docker from 29.9.3 to 29.10.0, upstream's newest release (GitHub release docker-v29.10.0, published 2026-11-16). The Docker Engine API version moves from 1.56 to 1.57; the oldest API version the daemon accepts is still 1.40. runc moves from 1.5.2 to 1.5.3, the version upstream's own 29.10.0 static binaries ship; containerd v2.4.2, rootlesskit v3.3.0 and tini 0.19.0 are unchanged. Every Go program in the image is built with Go 1.27.4, the Go version upstream builds 29.10.0 with (Go 1.26 before). libc6 is 2.39-0ubuntu8.12 (USN-9065-1). One upstream change can affect an existing setup: when insecure-registries is set in daemon.json or with --insecure-registry, the daemon no longer treats loopback registries (127.0.0.0/8 and ::1) as insecure, so a local registry served over plain HTTP, such as localhost:5000, has to be added to that list. Settings, ports and data volumes are unchanged: replace the container with this image on the same volumes. Upstream's release notes list what changed: https://github.com/moby/moby/releases/tag/docker-v29.10.0

## Security status at release (measured 2026-11-17)

- **Docker Scout:** 0 fixable critical/high vulnerabilities; runs as `rootless` (non-root); SBOM + provenance attestations present (SPDX SBOM + SLSA v1) [`docs/provenance/SCOUT_VERDICT.json`].
- **OSV cross-check:** no fixable critical/high vulnerability beyond Docker Scout's findings.
- **Signature:** cosign signature verified by ReadyStack's release gate before publishing; check it yourself with `cosign verify --key https://readystack.dev/keys/cosign.pub readystack/docker:29.10.0-CE-ubuntu24.04-r1` (signatures are recorded in the public Sigstore transparency log).
- **ReadyStack release check at release:** passed (ReadyStack's own test, not a Docker Scout grade). Vulnerabilities are disclosed every day and the image never changes, so it is re-checked daily, beside Docker Scout's own dated grade, at https://readystack.dev/queue.
- **Before exposing this service:** The container must run with --privileged (rootless Docker-in-Docker needs it, as docker:dind-rootless does): it can reach host devices and kernel interfaces. The daemon inside is rootless, so inner containers are not host root, but run only images and jobs you trust in it.
- **Before exposing this service:** Whoever holds the client certificate in /certs/client controls this daemon completely. Share it only with the CI jobs that need it, and keep port 2376 on a private network.

## Reproducibility

Rebuilds offline from this archive to the identical image digest `sha256:f23435b6069babe28c33610b18a06ed38f4c7193883e57d56a5ad59fbcd7dfa5`: run `./BUILD_OFFLINE.sh`, then `./VERIFY_OFFLINE.sh` (add `--online` to confirm the Docker Hub tag holds the same digest). Before publishing, ReadyStack rebuilt the kit with `./BUILD_OFFLINE.sh` and compared the result with the published digest [`docs/provenance/REPRO_VERIFICATION.json`], then ran `./BUILD_OFFLINE.sh` and `./VERIFY_OFFLINE.sh` from this archive (without `--online`).

## Validation

- 10 of 10 use cases passed (10 authored) against the running image [`docs/validation/test-results.json`].

## Known issues

- **low** (ReadyStack package): Security report: Incomplete shipped version. [`RSD-docker-7fa8a566ac`]
- **low** (ReadyStack package): Security report: Incomplete shipped version. [`RSD-docker-cb66796d87`]
- Open review finding about these release notes (they are rendered from the defects ledger, and the next review checks them again): 'shipped' names only one of two shipped versions and reads as shipping below the upstream pin. [`RSD-docker-12c9c9983a`]
- Open review finding about these release notes (they are rendered from the defects ledger, and the next review checks them again): Same as the grpc line. [`RSD-docker-115c19b3c9`]

## Defects fixed

- 42 problems found before release and fixed before it shipped (42 by review); each is listed in `docs/defects/defects.json`.

## Verify this archive

```
sha256sum -c CHECKSUMS.sha256
./BUILD_OFFLINE.sh && ./VERIFY_OFFLINE.sh --online
cosign verify --key https://readystack.dev/keys/cosign.pub readystack/docker:29.10.0-CE-ubuntu24.04-r1
```

ReadyStack records every signature in the public Sigstore transparency log (Rekor), so the command needs no extra flags.

