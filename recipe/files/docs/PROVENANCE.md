# Provenance — Docker (`29.10.0-CE-ubuntu24.04-r1`)

Every item below is copied from a record in this archive; the record is named in brackets.

## Source

- Upstream repository: https://github.com/moby/moby
- Revision built: `docker-v29.10.0` (commit `06db1734267bf7770914b417bff6556d835bf8cc`)
- Source tree: `ee7a64794454db787b9169ee5303b4b1e9370b6a18c72c43d34c71d118475215` over 13481 files [`docs/provenance/SOURCE_TREE_HASH.json`]
- Community Edition only: enterprise code is removed or refused before the build (CE audit at acquire).

## Build

- Method: `source-rebuild-go`; base image `scratch + a chiselled Ubuntu 24.04 runtime (vendored/chisel/slices.txt, packages.tsv)`
- Compiled with `--network=none` from vendored source, dependencies and base images; BuildKit pinned to `moby/buildkit:v0.31.2` (shipped in `toolchain/`).
- SOURCE_DATE_EPOCH: `1794885571` [`SOURCE_DATE_EPOCH.txt`]
- Frozen inputs: [`docs/provenance/FREEZE_MANIFEST.json`], build recipe: [`docs/provenance/BUILD_RECIPE.json`].

## Output

- Published image: `readystack/docker:29.10.0-CE-ubuntu24.04-r1` — index digest `sha256:cd29030a344949519131881807c48b4a096a2f805e2e3bd251126a2ef80f14e8` [`docs/provenance/LOCKED_DIGEST.txt`]
- linux/amd64 image digest `sha256:f23435b6069babe28c33610b18a06ed38f4c7193883e57d56a5ad59fbcd7dfa5` — reproduced from this archive before publishing [`docs/provenance/REPRO_VERIFICATION.json`].

## Attestations and signature

- SBOM + SLSA provenance attached to the image: attached: an SPDX SBOM and SLSA v1 provenance [`docs/provenance/SCOUT_VERDICT.json`]
- cosign signature by the ReadyStack release key: verified before publishing. Check it: `cosign verify --key https://readystack.dev/keys/cosign.pub readystack/docker:29.10.0-CE-ubuntu24.04-r1`

## Pinned inputs, and why

- 37 pinned inputs, each with where it came from, why this one, how it was checked and when it was decided: `docs/PINS.md` [`docs/provenance/PINS.json`] (upstream source 2, base and build images 3, image digests 2, dependency versions readystack sets 10, components from other repositories 8, pins in the kit's dockerfiles 5, readystack's build engine 5, dependencies upstream chose 2).

## Build trail

- How this release passed through the ReadyStack harness, record by record (every chain, drive, stage, review round, defect and check, each naming the record it is copied from): `ReadyStack-docker-29.10.0-CE-ubuntu24.04-r1.trail.json`, published beside this archive and signed with the release key (`ReadyStack-docker-29.10.0-CE-ubuntu24.04-r1.trail.json.sigstore`), and readable at https://readystack.dev/products/docker/trail/29.10.0-CE-ubuntu24.04-r1.

