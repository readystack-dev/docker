# Docker: ReadyStack build kit

The offline build kit for the Docker image `readystack/docker:29.10.0-CE-ubuntu24.04-r1`. It holds what the image is built from (upstream source, base images, toolchain, pinned dependencies) and the documents, so the image can be rebuilt with no network access (`docker build --network=none`).

- Release: [29.10.0-CE-ubuntu24.04-r1](https://github.com/readystack-dev/docker/releases/tag/29.10.0-CE-ubuntu24.04-r1)
- Image: [`docker.io/readystack/docker:29.10.0-CE-ubuntu24.04-r1`](https://hub.docker.com/r/readystack/docker/tags), manifest digest `sha256:f23435b6069babe28c33610b18a06ed38f4c7193883e57d56a5ad59fbcd7dfa5`
- Product page: https://readystack.dev/products/docker
- Defects: this repository's Issues (defects recorded from 25 November 2026 on) and https://readystack.dev/defects.html?product=docker

Docker is distributed under its upstream licence (Apache-2.0); the kit contains upstream's source under that licence, and each vendored component under its own.

## Download

From the [29.10.0-CE-ubuntu24.04-r1 release](https://github.com/readystack-dev/docker/releases/tag/29.10.0-CE-ubuntu24.04-r1): `ReadyStack-docker-29.10.0-CE-ubuntu24.04-r1.tar.gz` (525.0 MB), SHA-256 `260e48ce1c51982005973c19f8e46b7dd0e422c69e20f4b2f3eb26db34080097`.

```sh
sha256sum --check --ignore-missing SHA256SUMS
```

## Verify and rebuild

The rebuild statement is signed with the ReadyStack release key. Check the signature before you rely on it:

```sh
cosign verify-blob --key https://readystack.dev/keys/cosign.pub \
  --bundle ReadyStack-docker-29.10.0-CE-ubuntu24.04-r1.rebuild.json.sigstore ReadyStack-docker-29.10.0-CE-ubuntu24.04-r1.rebuild.json
```

Unpack with `-p` so file modes are kept, then follow the kit's own README.md and docs/REBUILD.md:

```sh
tar -xpzf ReadyStack-docker-29.10.0-CE-ubuntu24.04-r1.tar.gz
cd 29.10.0-CE-ubuntu24.04-r1
less README.md docs/REBUILD.md
```

The build trail (`ReadyStack-docker-29.10.0-CE-ubuntu24.04-r1.trail.json`, signed the same way, and its Markdown copy) records how this release was built and checked.

## This repository

`recipe/` holds the kit's recipe files (Dockerfiles, build scripts, pins) as published at https://readystack.dev/products/docker/recipe. The complete kit is the release download. Each release is a tag here.
