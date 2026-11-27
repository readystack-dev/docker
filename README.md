# Docker: ReadyStack build kit

The offline build kit for the Docker image `readystack/docker:29.10.1-CE-ubuntu24.04-r1`. It holds what the image is built from (upstream source, base images, toolchain, pinned dependencies) and the documents, so the image can be rebuilt with no network access (`docker build --network=none`).

- Release: [29.10.1-CE-ubuntu24.04-r1](https://github.com/readystack-dev/docker/releases/tag/29.10.1-CE-ubuntu24.04-r1)
- Image: [`docker.io/readystack/docker:29.10.1-CE-ubuntu24.04-r1`](https://hub.docker.com/r/readystack/docker/tags), manifest digest `sha256:4516d6fc96f9633dce7b307c959280a5b2bb898547baf68b359c8232c3b37c6c`
- Product page: https://readystack.dev/products/docker
- Source and build recipe: https://readystack.dev/products/docker/recipe
- Build trail: https://readystack.dev/products/docker/trail/29.10.1-CE-ubuntu24.04-r1
- Defects: this repository's Issues (defects recorded from 25 November 2026 on) and https://readystack.dev/defects.html?product=docker

## The image

One container that is a Docker host: dockerd, containerd and runc run as the non-root user rootless (uid 1000) inside a rootlesskit user namespace (root inside it is uid 1000 outside, the other ids are the subordinate ids 100000-165535), with slirp4netns for networking. The container needs --privileged, as docker-library's docker:dind-rootless does. Inner containers, images and volumes live under /home/rootless/.local/share/docker (the image's volume). The docker CLI is in the image; clients elsewhere connect over TLS on port 2376.

## Who uses Docker and why

Developers and operations teams who build, ship and run applications in containers.

Docker Engine is the daemon, API and command-line client that build container images and create and manage containers, networks and volumes.

A typical use: A team needs a container engine on a shared build host but does not want the daemon running as root. Docker's rootless mode runs the daemon and its containers inside a user namespace as an ordinary user, which limits the damage a vulnerability in the daemon or the container runtime can do.

From the upstream project's own description: https://docs.docker.com/engine/, https://docs.docker.com/engine/security/rootless/, https://github.com/docker-library/docs/blob/master/docker/content.md.

## This release

- Docker Scout policy grade at release: **A** (94%), graded 2026-11-25 with `docker scout policy` (CLI 1.26.0, docker-default configuration).
  - Docker Scout counts 62 packages with copyleft licences (GPL, LGPL, MPL), all of them operating-system packages (it counts only packages whose licence it can read; the SBOM lists every component).
- Signed with ReadyStack's release key (fingerprint `04daa92344a52dbc`): https://readystack.dev/keys/cosign.pub.
- Runs as a non-root user (`rootless`).
- Attestations on the image: an SPDX SBOM and SLSA provenance v1.
- Rebuilt from this kit with network egress blocked on 2026-11-25; the rebuilt image digest is the published one.
- Base: Ubuntu 24.04.

The current grade, measured again every day, is on https://readystack.dev/products/docker.

Docker is distributed under its upstream licence (Apache-2.0); the kit contains upstream's source under that licence, and each vendored component under its own.

## Download

From the [29.10.1-CE-ubuntu24.04-r1 release](https://github.com/readystack-dev/docker/releases/tag/29.10.1-CE-ubuntu24.04-r1): `ReadyStack-docker-29.10.1-CE-ubuntu24.04-r1.tar.gz` (525.0 MB), SHA-256 `295a5b891436210fadf1b9a136604d6a5b46265f4f32326dccaae8f1aa69fe84`.

```sh
sha256sum --check --ignore-missing SHA256SUMS
```

## Verify and rebuild

The rebuild statement is signed with the ReadyStack release key. Check the signature before you rely on it:

```sh
cosign verify-blob --key https://readystack.dev/keys/cosign.pub \
  --bundle ReadyStack-docker-29.10.1-CE-ubuntu24.04-r1.rebuild.json.sigstore ReadyStack-docker-29.10.1-CE-ubuntu24.04-r1.rebuild.json
```

Unpack with `-p` so file modes are kept, then follow the kit's own README.md and docs/REBUILD.md:

```sh
tar -xpzf ReadyStack-docker-29.10.1-CE-ubuntu24.04-r1.tar.gz
cd 29.10.1-CE-ubuntu24.04-r1
less README.md docs/REBUILD.md
```

The build trail (`ReadyStack-docker-29.10.1-CE-ubuntu24.04-r1.trail.json`, signed the same way, and its Markdown copy) records how this release was built and checked.

## This repository

`recipe/` holds the kit's recipe files (Dockerfiles, build scripts, pins) as published at https://readystack.dev/products/docker/recipe. The complete kit is the release download. Each release is a tag here.

— ReadyStack · https://readystack.dev
