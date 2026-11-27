# Docker 29.10.1 — ReadyStack release `29.10.1-CE-ubuntu24.04-r1`

Generated 2026-11-25 from this release's build records and strategy. Statements that come from a single record name it in brackets; the others come from this release's strategy and build log.

## Release

- **Image:** `readystack/docker:29.10.1-CE-ubuntu24.04-r1` (linux/amd64). Index digest `sha256:ff0a58dab83749f357fd65c819ff7532c81676885ff752017f97ad35bd16806f` [`docs/provenance/LOCKED_DIGEST.txt`].
- **Image manifest digest:** `sha256:4516d6fc96f9633dce7b307c959280a5b2bb898547baf68b359c8232c3b37c6c` [`TARGET_DIGEST.txt`].
- **Upstream:** Docker 29.10.1 built from source at `docker-v29.10.1` of https://github.com/moby/moby — upstream notes: https://github.com/moby/moby/releases/tag/docker-v29.10.1 [`docs/provenance/BUILD_RECIPE.json`].
- **Base image:** none (`FROM scratch`): a chiselled Ubuntu 24.04 runtime, the files Canonical's chisel cut from Ubuntu's own packages (`vendored/chisel/slices.txt`, `vendored/chisel/packages.tsv`); runtime user `rootless`.
- **Build:** `source-rebuild-go`, compiled offline with `--network=none`.
- **Supersedes:** ReadyStack release `29.10.0-CE-ubuntu24.04-r1`.

## What changed in this release

- Upstream version 29.10.0 → 29.10.1.
- Minimum dependency versions ReadyStack enforces on top of upstream (raised only where upstream's own version was lower); shipped versions from the SBOM [`docs/sbom/SBOM.json`]:
  - `golang.org/x/crypto` at least `v0.56.0`: not raised, upstream already pins `v0.58.0` (shipped: `v0.58.0`)
  - `golang.org/x/net` at least `v0.62.0`: not raised, upstream already pins `v0.62.0` (shipped: `v0.62.0`)
  - `google.golang.org/grpc` at least `v1.83.2`: not raised, upstream already pins `v1.85.0` (shipped: `v1.83.2`)
  - `github.com/klauspost/compress` raised from upstream's `v1.20.2` to at least `v1.20.3` (shipped: `v1.20.3`)
  - `github.com/go-jose/go-jose/v4` at least `v4.1.6` (shipped: `v4.1.6`)
  - `github.com/moby/sys/user` at least `v0.5.1`: not raised, upstream already pins `v0.5.1` (shipped: `v0.5.1`)
- This release moves Docker from 29.10.0 to 29.10.1, a newer release of upstream's 29.10.x line. Upstream's release notes list what changed: https://github.com/moby/moby/releases/tag/docker-v29.10.1. Upstream's 29.10.1 fixes CVE-2026-135124 (GHSA-vfmq-r373-x89f: a process in a running container could make a read-only bind mount writable while docker cp copied files into it) and CVE-2026-135844 (GHSA-ffh6-8jcg-cjmw: unbounded reads of user, group and ID-mapping files in github.com/moby/sys/user); this image also builds runc and containerd with moby/sys/user v0.5.1, which upstream's own 29.10.1 static binaries do not. The default AppArmor profile no longer stops processes in one container from signalling or tracing each other on hosts with kernel.apparmor_restrict_unprivileged_unconfined=1, and BuildKit moves to v0.35.1. The Docker Engine API version is still 1.57 (oldest accepted 1.40); containerd v2.4.2, runc v1.5.3, rootlesskit v3.3.0, tini 0.19.0 and Go 1.27.4 are unchanged. Settings, ports and data volumes are those of 29.10.0-CE-ubuntu24.04-r1: replace the container with this image on the same volumes.

## Security status at release (measured 2026-11-25)

- **Docker Scout:** 0 fixable critical/high vulnerabilities; runs as `rootless` (non-root); SBOM + provenance attestations present (SPDX SBOM + SLSA v1) [`docs/provenance/SCOUT_VERDICT.json`].
- **OSV cross-check:** no fixable critical/high vulnerability beyond Docker Scout's findings.
- **Signature:** cosign signature verified by ReadyStack's release gate before publishing; check it yourself with `cosign verify --key https://readystack.dev/keys/cosign.pub readystack/docker:29.10.1-CE-ubuntu24.04-r1` (signatures are recorded in the public Sigstore transparency log).
- **ReadyStack release check at release:** passed (ReadyStack's own test, not a Docker Scout grade). Vulnerabilities are disclosed every day and the image never changes, so it is re-checked daily, beside Docker Scout's own dated grade, at https://readystack.dev/queue.
- **Before exposing this service:** The container must run with --privileged (rootless Docker-in-Docker needs it, as docker:dind-rootless does): it can reach host devices and kernel interfaces. The daemon inside is rootless, so inner containers are not host root, but run only images and jobs you trust in it.
- **Before exposing this service:** Whoever holds the client certificate in /certs/client controls this daemon completely. Share it only with the CI jobs that need it, and keep port 2376 on a private network.

## Reproducibility

Rebuilds offline from this archive to the identical image digest `sha256:4516d6fc96f9633dce7b307c959280a5b2bb898547baf68b359c8232c3b37c6c`: run `./BUILD_OFFLINE.sh`, then `./VERIFY_OFFLINE.sh` (add `--online` to confirm the Docker Hub tag holds the same digest). Before publishing, ReadyStack rebuilt the kit with `./BUILD_OFFLINE.sh` and compared the result with the published digest [`docs/provenance/REPRO_VERIFICATION.json`], then ran `./BUILD_OFFLINE.sh` and `./VERIFY_OFFLINE.sh` from this archive (without `--online`).

## Validation

- 10 of 10 use cases passed (10 authored) against the running image [`docs/validation/test-results.json`].

## Known issues

- **low** (ReadyStack package): Security report: Incomplete shipped version. [`RSD-docker-5f821eed83`] (carried from `29.10.0-CE-ubuntu24.04-r1`, recorded there as `RSD-docker-7fa8a566ac`)
- **low** (ReadyStack package): Admin handbook: The copyable GitLab example puts `script:` at top level, outside any job. [`RSD-docker-32c50b5d79`] (carried from `29.10.0-CE-ubuntu24.04-r1`, recorded there as `RSD-docker-939e005ac9`)
- **low** (ReadyStack package): API guide: The GitLab services block uses unknown keys and sets name to `docker`, so GitLab would pull the Docker Official Image or reject the file instead of this image. [`RSD-docker-97ac417041`] (carried from `29.10.0-CE-ubuntu24.04-r1`, recorded there as `RSD-docker-2fedb23a26`)
- Open review finding about the release notes of `29.10.0-CE-ubuntu24.04-r1`, carried to this release because nothing shows it no longer applies: 'shipped' names only one of two shipped versions and reads as shipping below the upstream pin. [`RSD-docker-d67891d088`]

## Verify this archive

```
sha256sum -c CHECKSUMS.sha256
./BUILD_OFFLINE.sh && ./VERIFY_OFFLINE.sh --online
cosign verify --key https://readystack.dev/keys/cosign.pub readystack/docker:29.10.1-CE-ubuntu24.04-r1
```

ReadyStack records every signature in the public Sigstore transparency log (Rekor), so the command needs no extra flags.

