# Docker 29.10.1 — ReadyStack release `29.10.1-CE-ubuntu24.04-r7`

Generated 2026-12-17 from this release's build records and strategy. Statements that come from a single record name it in brackets; the others come from this release's strategy and build log.

## Release

- **Image:** `readystack/docker:29.10.1-CE-ubuntu24.04-r7` (linux/amd64). Index digest `sha256:fe9f7b88bfd0b25c890c4dd6dada9bf24701d2f29765eabecd441863e33cd839` [`docs/provenance/LOCKED_DIGEST.txt`].
- **Image manifest digest:** `sha256:b06fa46953347958e005b9f01d9902e002ea95ea482699bd59c57fd7012d1da8` [`TARGET_DIGEST.txt`].
- **Upstream:** Docker 29.10.1 built from source at `docker-v29.10.1` of https://github.com/moby/moby — upstream notes: https://github.com/moby/moby/releases/tag/docker-v29.10.1 [`docs/provenance/BUILD_RECIPE.json`].
- **Base image:** none (`FROM scratch`): a chiselled Ubuntu 24.04 runtime, the files Canonical's chisel cut from Ubuntu's own packages (`vendored/chisel/slices.txt`, `vendored/chisel/packages.tsv`); runtime user `rootless`.
- **Build:** `source-rebuild-go`, compiled offline with `--network=none`.
- **Supersedes:** ReadyStack release `29.10.1-CE-ubuntu24.04-r6`.

## What changed in this release

- Upstream version unchanged (29.10.1); ReadyStack rebuild.
- Minimum dependency versions ReadyStack enforces on top of upstream (raised only where upstream's own version was lower); shipped versions from the SBOM [`docs/sbom/SBOM.json`]:
  - `golang.org/x/crypto` at least `v0.56.0`: not raised, upstream already pins `v0.58.0` (shipped: `v0.60.0`)
  - `golang.org/x/net` at least `v0.62.0`: not raised, upstream already pins `v0.62.0` (shipped: `v0.64.0`)
  - `google.golang.org/grpc` at least `v1.83.2`: not raised, upstream already pins `v1.85.0` (shipped: `v1.83.2`)
  - `github.com/klauspost/compress` raised from upstream's `v1.20.2` to at least `v1.20.3` (shipped: `v1.20.3`)
  - `github.com/go-jose/go-jose/v4` at least `v4.1.6` (shipped: `v4.1.6`)
  - `github.com/moby/sys/user` at least `v0.5.1`: not raised, upstream already pins `v0.5.1` (shipped: `v0.5.1`)
- Docker 29.10.1 is unchanged from the release this supersedes (29.10.1-CE-ubuntu24.04-r6); this release rebuilds it. Changes: libsubid4 moves from 1:4.13+dfsg1-4ubuntu3.2 to 1:4.13+dfsg1-4ubuntu3.4 (USN-9867-1); uidmap moves from 1:4.13+dfsg1-4ubuntu3.2 to 1:4.13+dfsg1-4ubuntu3.4 (USN-9867-1). Settings, ports and data volumes are those of 29.10.1-CE-ubuntu24.04-r6: replace the container with this image on the same volumes.

## Security status at release (measured 2026-12-17)

- **Docker Scout:** 0 fixable critical/high vulnerabilities; runs as `rootless` (non-root); SBOM + provenance attestations present (SPDX SBOM + SLSA v1) [`docs/provenance/SCOUT_VERDICT.json`].
- **OSV cross-check:** no fixable critical/high vulnerability beyond Docker Scout's findings.
- **Signature:** cosign signature verified by ReadyStack's release gate before publishing; check it yourself with `cosign verify --key https://readystack.dev/keys/cosign.pub readystack/docker:29.10.1-CE-ubuntu24.04-r7` (signatures are recorded in the public Sigstore transparency log).
- **ReadyStack release check at release:** passed (ReadyStack's own test, not a Docker Scout grade). Vulnerabilities are disclosed every day and the image never changes, so it is re-checked daily, beside Docker Scout's own dated grade, at https://readystack.dev/queue.
- **Before exposing this service:** The container must run with --privileged (rootless Docker-in-Docker needs it, as docker:dind-rootless does): it can reach host devices and kernel interfaces. The daemon inside is rootless, so inner containers are not host root, but run only images and jobs you trust in it.
- **Before exposing this service:** Whoever holds the client certificate in /certs/client controls this daemon completely. Share it only with the CI jobs that need it, and keep port 2376 on a private network.

## Reproducibility

Rebuilds offline from this archive to the identical image digest `sha256:b06fa46953347958e005b9f01d9902e002ea95ea482699bd59c57fd7012d1da8`: run `./BUILD_OFFLINE.sh`, then `./VERIFY_OFFLINE.sh` (add `--online` to confirm the Docker Hub tag holds the same digest). Before publishing, ReadyStack rebuilt the kit with `./BUILD_OFFLINE.sh` and compared the result with the published digest [`docs/provenance/REPRO_VERIFICATION.json`], then ran `./BUILD_OFFLINE.sh` and `./VERIFY_OFFLINE.sh` from this archive (without `--online`).

## Validation

- 10 of 10 use cases passed (10 authored) against the running image [`docs/validation/test-results.json`].

## Known issues

- **low** (ReadyStack package): Security report: Incomplete shipped version. [`RSD-docker-d599e369e0`] (carried from `29.10.0-CE-ubuntu24.04-r1`, recorded there as `RSD-docker-7fa8a566ac`)
- **low** (ReadyStack package): Security report: security/SECURITY_REPORT.md:30 lists the enforced minimum dependency version for golang.org/x/net as v0.62.0 instead of v0.64.0 (the floor enforced by go-floors.sh:14 in this build). [`RSD-docker-05a58d156a`] (carried from `29.10.1-CE-ubuntu24.04-r6`, recorded there as `RSD-docker-c77aa8096c`)
- Open review finding about the release notes of `29.10.0-CE-ubuntu24.04-r1`, carried to this release because nothing shows it no longer applies: 'shipped' names only one of two shipped versions and reads as shipping below the upstream pin. [`RSD-docker-0fbbae4751`]
- Open review finding about the release notes of `29.10.1-CE-ubuntu24.04-r6`, carried to this release because nothing shows it no longer applies: RELEASE_NOTES.md:19 states that ReadyStack enforces golang.org/x/net at least v0.62.0 ('not raised, upstream already pins v0.62.0'), whereas go-floors.sh:14 raises golang.org/x/net to at least… [`RSD-docker-56f978bf75`]

## Verify this archive

```
sha256sum -c CHECKSUMS.sha256
./BUILD_OFFLINE.sh && ./VERIFY_OFFLINE.sh --online
cosign verify --key https://readystack.dev/keys/cosign.pub readystack/docker:29.10.1-CE-ubuntu24.04-r7
```

ReadyStack records every signature in the public Sigstore transparency log (Rekor), so the command needs no extra flags.

