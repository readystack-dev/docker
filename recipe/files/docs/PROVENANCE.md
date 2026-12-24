# Provenance — Docker (`29.10.1-CE-ubuntu24.04-r9`)

Every item below is copied from a record in this archive; the record is named in brackets.

## Source

- Upstream repository: https://github.com/moby/moby
- Revision built: `docker-v29.10.1` (commit `54cd494d0b39abfc7a958fcc876f706271f8b909`)
- Source tree: `fae024147a6364adc6ae3b043c82a04c5ef6f06b218b3e61bcf39036f987d7c6` over 13483 files [`docs/provenance/SOURCE_TREE_HASH.json`]
- Community Edition only: enterprise code is removed or refused before the build (CE audit at acquire).

## Build

- Method: `source-rebuild-go`; base image `scratch + a chiselled Ubuntu 24.04 runtime (vendored/chisel/slices.txt, packages.tsv)`
- Compiled with `--network=none` from vendored source, dependencies and base images; BuildKit pinned to `moby/buildkit:v0.31.2` (shipped in `toolchain/`).
- SOURCE_DATE_EPOCH: `1798104172` [`SOURCE_DATE_EPOCH.txt`]
- Frozen inputs: [`docs/provenance/FREEZE_MANIFEST.json`], build recipe: [`docs/provenance/BUILD_RECIPE.json`].

## Output

- Published image: `readystack/docker:29.10.1-CE-ubuntu24.04-r9` — index digest `sha256:9417c61161f5adb240798615a2d2034c0ce7ad63e4e9cf47b70cb0bba7299c6e` [`docs/provenance/LOCKED_DIGEST.txt`]
- linux/amd64 image digest `sha256:ba72792554c449c69afd5d08f0f7855999b31f89596fc469645ed834e397ff8b` — reproduced from this archive before publishing [`docs/provenance/REPRO_VERIFICATION.json`].

## Attestations and signature

- SBOM + SLSA provenance attached to the image: attached: an SPDX SBOM and SLSA v1 provenance [`docs/provenance/SCOUT_VERDICT.json`]
- cosign signature by the ReadyStack release key: verified before publishing. Check it: `cosign verify --key https://readystack.dev/keys/cosign.pub readystack/docker:29.10.1-CE-ubuntu24.04-r9`

## Pinned inputs, and why

- 52 pinned inputs, each with where it came from, why this one, how it was checked and when it was decided: `docs/PINS.md` [`docs/provenance/PINS.json`] (upstream source 2, base and build images 3, image digests 2, dependency versions readystack sets 25, components from other repositories 8, pins in the kit's dockerfiles 5, readystack's build engine 5, dependencies upstream chose 2).

## Build trail

- How this release passed through the ReadyStack harness, record by record (every chain, drive, stage, review round, defect and check, each naming the record it is copied from): `ReadyStack-docker-29.10.1-CE-ubuntu24.04-r9.trail.json`, published beside this archive and signed with the release key (`ReadyStack-docker-29.10.1-CE-ubuntu24.04-r9.trail.json.sigstore`), and readable at https://readystack.dev/products/docker/trail/29.10.1-CE-ubuntu24.04-r9.

