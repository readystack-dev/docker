# Provenance — Docker (`29.10.1-CE-ubuntu24.04-r1`)

Every item below is copied from a record in this archive; the record is named in brackets.

## Source

- Upstream repository: https://github.com/moby/moby
- Revision built: `docker-v29.10.1` (commit `54cd494d0b39abfc7a958fcc876f706271f8b909`)
- Source tree: `fae024147a6364adc6ae3b043c82a04c5ef6f06b218b3e61bcf39036f987d7c6` over 13483 files [`docs/provenance/SOURCE_TREE_HASH.json`]
- Community Edition only: enterprise code is removed or refused before the build (CE audit at acquire).

## Build

- Method: `source-rebuild-go`; base image `scratch + a chiselled Ubuntu 24.04 runtime (vendored/chisel/slices.txt, packages.tsv)`
- Compiled with `--network=none` from vendored source, dependencies and base images; BuildKit pinned to `moby/buildkit:v0.31.2` (shipped in `toolchain/`).
- SOURCE_DATE_EPOCH: `1795615245` [`SOURCE_DATE_EPOCH.txt`]
- Frozen inputs: [`docs/provenance/FREEZE_MANIFEST.json`], build recipe: [`docs/provenance/BUILD_RECIPE.json`].

## Output

- Published image: `readystack/docker:29.10.1-CE-ubuntu24.04-r1` — index digest `sha256:ff0a58dab83749f357fd65c819ff7532c81676885ff752017f97ad35bd16806f` [`docs/provenance/LOCKED_DIGEST.txt`]
- linux/amd64 image digest `sha256:4516d6fc96f9633dce7b307c959280a5b2bb898547baf68b359c8232c3b37c6c` — reproduced from this archive before publishing [`docs/provenance/REPRO_VERIFICATION.json`].

## Attestations and signature

- SBOM + SLSA provenance attached to the image: attached: an SPDX SBOM and SLSA v1 provenance [`docs/provenance/SCOUT_VERDICT.json`]
- cosign signature by the ReadyStack release key: verified before publishing. Check it: `cosign verify --key https://readystack.dev/keys/cosign.pub readystack/docker:29.10.1-CE-ubuntu24.04-r1`

## Pinned inputs, and why

- 37 pinned inputs, each with where it came from, why this one, how it was checked and when it was decided: `docs/PINS.md` [`docs/provenance/PINS.json`] (upstream source 2, base and build images 3, image digests 2, dependency versions readystack sets 10, components from other repositories 8, pins in the kit's dockerfiles 5, readystack's build engine 5, dependencies upstream chose 2).

## Build trail

- How this release passed through the ReadyStack harness, record by record (every chain, drive, stage, review round, defect and check, each naming the record it is copied from): `ReadyStack-docker-29.10.1-CE-ubuntu24.04-r1.trail.json`, published beside this archive and signed with the release key (`ReadyStack-docker-29.10.1-CE-ubuntu24.04-r1.trail.json.sigstore`), and readable at https://readystack.dev/products/docker/trail/29.10.1-CE-ubuntu24.04-r1.

