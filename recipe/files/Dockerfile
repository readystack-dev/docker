# =====================================================================
# Docker Engine 29.10.1 (rootless Docker-in-Docker) L-009 HERMETIC OFFLINE BUILD — the canonical, attestation-producing
# build. build_kit runs
#   docker buildx build --builder readystack-builder-max --network=none
#     --attest type=provenance,mode=max --attest type=sbom --push <git-context>
# Pinned-public-base + vendored model: golang 1.27.4 + ubuntu 24.04 pinned BY DIGEST (BASE_IMAGE_DIGESTS.lock);
# vendored/*-src are fully vendored Go trees (GOPROXY=off, -mod=vendor), every Go program in the image compiled here on
# the one pinned Go (the toolchain upstream's 29.10.1 bundle reports: go1.27.4); vendored/chisel is the runtime rootfs
# (FROM scratch: no apt, dpkg or bash in the image).
# Dockerfile and Dockerfile.offline are byte copies of this file (the repo-wide convention).
#
# SHAPE: docker-library's docker:29-dind-rootless on Ubuntu 24.04: dockerd, containerd and runc run as the non-root user
# rootless (uid 1000) inside a rootlesskit user namespace with slirp4netns networking; the container needs --privileged
# (as docker:dind-rootless does). The Docker API is the unix socket $XDG_RUNTIME_DIR/docker.sock and, with TLS
# (DOCKER_TLS_CERTDIR=/certs, the default), tcp://0.0.0.0:2376 with client certificates.
# =====================================================================
FROM golang:1.27.4-bookworm@sha256:4fa7c968ba93f1635670522dbb01a2c78150443e1385746924566079f36570ea AS gobuild
# libseccomp-dev for runc (built with seccomp support, as upstream builds it), dpkg'd offline.
RUN --mount=type=bind,source=vendored/builddebs,target=/tmp/builddebs dpkg -i /tmp/builddebs/*.deb
ENV GOTOOLCHAIN=local GOWORK=off GOFLAGS="-mod=vendor -buildvcs=false" GOPROXY=off CGO_ENABLED=0
# Fail closed on a stale toolchain: `go version <binary>` reads the toolchain recorded in the binary. gocheck ends every
# compile RUN and empties the Go build cache, so no stage's layer keeps it.
RUN printf '%s\n' '#!/bin/sh' 'set -eu' 'for b in "$@"; do v=$(go version "$b" | awk "{print \$2}"); echo "$b: $v";' \
      '[ "$(printf "%s\n%s\n" go1.27.4 "$v" | sort -V | head -n1)" = go1.27.4 ] || { echo "$b built with $v < go1.27.4" >&2; exit 1; }; done' \
      'go clean -cache' > /usr/local/bin/gocheck && chmod 0755 /usr/local/bin/gocheck

# dockerd + docker-proxy: moby's hack/make.sh binary-daemon / binary-proxy (DOCKER_STATIC=1: tags grpcnotrace netgo
# osusergo static_build nri_no_wasm, grpcnotrace new in docker-v29.10.0's hack/make.sh; LDFLAGS -w, the dockerversion
# stamps). journald is not built in (no libsystemd). BuildTime is the release's cut date (its SOURCE_DATE_EPOCH), not the
# wall clock; PlatformName/DefaultProductLicense are the values of upstream's static release bundle.
FROM gobuild AS moby-build
WORKDIR /src
COPY vendored/docker-src/ .
RUN go build -trimpath -tags "grpcnotrace netgo osusergo static_build nri_no_wasm" -ldflags "-w \
      -X 'github.com/moby/moby/v2/dockerversion.Version=29.10.1' \
      -X 'github.com/moby/moby/v2/dockerversion.GitCommit=54cd494' \
      -X 'github.com/moby/moby/v2/dockerversion.BuildTime=2026-12-03T21:22:27Z' \
      -X 'github.com/moby/moby/v2/dockerversion.PlatformName=Docker Engine - Community' \
      -X 'github.com/moby/moby/v2/dockerversion.ProductName=docker' \
      -X 'github.com/moby/moby/v2/dockerversion.DefaultProductLicense=Community Engine'" \
      -o /out/dockerd ./cmd/dockerd && \
    go build -trimpath -tags "grpcnotrace netgo osusergo static_build nri_no_wasm" -ldflags "-w" -o /out/docker-proxy ./cmd/docker-proxy && \
    gocheck /out/dockerd /out/docker-proxy && /out/dockerd --version | grep -q 'Docker version 29\.10\.1, build 54cd494'

# docker CLI: docker/cli scripts/build/binary (GO_LINKMODE static -> tags osusergo netgo + grpcnotrace; the
# cli/version stamps; BuildTime is the v29.10.1 commit's committer date). No go.mod upstream: link it to vendor.mod as
# scripts/with-go-mod.sh does.
FROM gobuild AS cli-build
WORKDIR /src
COPY vendored/cli-src/ .
RUN ln -s vendor.mod go.mod && ln -s vendor.sum go.sum && \
    go build -trimpath -tags "grpcnotrace osusergo netgo" -ldflags "-w \
      -X 'github.com/docker/cli/cli/version.GitCommit=c48360f' \
      -X 'github.com/docker/cli/cli/version.BuildTime=2026-11-24T19:06:31Z' \
      -X 'github.com/docker/cli/cli/version.Version=29.10.1' \
      -X 'github.com/docker/cli/cli/version.PlatformName=Docker Engine - Community'" \
      -o /out/docker ./cmd/docker && \
    gocheck /out/docker && /out/docker --version | grep -q 'Docker version 29\.10\.1, build c48360f'

# containerd, ctr, containerd-shim-runc-v2: containerd's Makefile (STATIC: netgo osusergo static_build, version stamps).
FROM gobuild AS containerd-build
WORKDIR /src
COPY vendored/containerd-src/ .
RUN for c in containerd ctr containerd-shim-runc-v2; do \
      go build -trimpath -tags "urfave_cli_no_docs netgo osusergo static_build" -ldflags "-w \
        -X github.com/containerd/containerd/v2/version.Version=v2.4.2 \
        -X github.com/containerd/containerd/v2/version.Revision=b7a25261e029d68978bbf290df0a62fc819b3c51 \
        -X github.com/containerd/containerd/v2/version.Package=github.com/containerd/containerd/v2" \
        -o "/out/$c" "./cmd/$c" || exit 1; done && \
    gocheck /out/containerd /out/ctr /out/containerd-shim-runc-v2 && \
    /out/containerd --version | grep -q 'containerd github.com/containerd/containerd/v2 v2\.4\.2 b7a25261e029d68978bbf290df0a62fc819b3c51'

# runc: upstream's Makefile `runc` target (PIE, cgo, BUILDTAGS "seccomp urfave_cli_no_docs", -X main.gitCommit). Without
# the optional libpathrs tag (a Rust library; runc falls back to its Go path-safety code, as upstream's README allows).
FROM gobuild AS runc-build
WORKDIR /src
COPY vendored/runc-src/ .
RUN CGO_ENABLED=1 go build -trimpath -buildmode=pie -tags "seccomp urfave_cli_no_docs" \
      -ldflags "-w -X main.gitCommit=v1.5.3-0-g46365c6" -o /out/runc . && \
    gocheck /out/runc && /out/runc --version | grep -q 'runc version 1\.5\.3'

# rootlesskit v3.3.0 (the user namespace + slirp4netns network + port forwarding dockerd runs in), CGO off, built as
# moby's Dockerfile at docker-v29.10.1 builds it for the static bundle (-tags urfave_cli_no_docs, -ldflags '-s -w').
FROM gobuild AS rootlesskit-build
WORKDIR /src
COPY vendored/rootlesskit-src/ .
RUN go build -trimpath -tags urfave_cli_no_docs -ldflags "-s -w" -o /out/rootlesskit ./cmd/rootlesskit && \
    gocheck /out/rootlesskit && /out/rootlesskit --version | grep -q 'rootlesskit version 3\.3\.0'

# ---- rootfs: the chiselled Ubuntu 24.04 runtime (vendored/chisel, cut by Dockerfile.vendor's chiselcut stage from Ubuntu's
# own .debs, with ReadyStack's slice definitions for tini, libslirp0 and slirp4netns, which chisel-releases has none for),
# the rootless user and the programs, laid out on the pinned base. Only /rootfs reaches the image.
# docker-library's dind-rootless user: rootless, uid 1000, with subordinate ids 100000-165535 for the user namespace.
# /run/user is world-writable (sticky) for XDG_RUNTIME_DIR; /certs holds the generated TLS material. awk is mawk, as the
# alternatives symlink of a full image names it (chisel runs no maintainer script).
FROM ubuntu:24.04@sha256:261d8cb462e9e7dba34577fd5e443220b1d9cc650157958bbab4523a5c5124e2 AS rootfs
ARG SOURCE_DATE_EPOCH=1796332947
ADD vendored/chisel/rootfs.tar /rootfs/
RUN printf 'rootless:x:1000:1000::/home/rootless:/bin/sh\n' >> /rootfs/etc/passwd && \
    printf 'rootless:x:1000:\n' >> /rootfs/etc/group && \
    echo 'rootless:100000:65536' > /rootfs/etc/subuid && echo 'rootless:100000:65536' > /rootfs/etc/subgid && \
    mkdir -p /rootfs/run/user /rootfs/home/rootless/.local/share/docker /rootfs/certs && chmod 1777 /rootfs/run/user && \
    chown -R 1000:1000 /rootfs/home/rootless /rootfs/certs && ln -s mawk /rootfs/usr/bin/awk
COPY --from=moby-build /out/dockerd /out/docker-proxy /rootfs/usr/local/bin/
COPY --from=cli-build /out/docker /rootfs/usr/local/bin/docker
COPY --from=containerd-build /out/containerd /out/ctr /out/containerd-shim-runc-v2 /rootfs/usr/local/bin/
COPY --from=runc-build /out/runc /rootfs/usr/local/bin/runc
# /usr/bin/rootlesskit exactly: on an Ubuntu 24.04 host (kernel.apparmor_restrict_unprivileged_userns=1) the host's stock
# AppArmor profile /etc/apparmor.d/rootlesskit ('profile rootlesskit /usr/bin/rootlesskit flags=(unconfined) { userns, }')
# is what lets it create the user namespace; from /usr/local/bin it failed even under --privileged with
# 'failed to start the child: fork/exec /proc/self/exe: operation not permitted' (measured on <redacted: internal host>; rancher learnt the same).
COPY --from=rootlesskit-build /out/rootlesskit /rootfs/usr/bin/rootlesskit
COPY --chown=root:root --chmod=0755 dockerd-entrypoint.sh /rootfs/usr/local/bin/dockerd-entrypoint.sh
# docker-init is what dockerd runs for `docker run --init`; the bundle's is tini 0.19.0 built static, which Ubuntu ships as
# tini-static. newuidmap/newgidmap must keep their setuid bit (rootlesskit maps the subordinate ids with them).
RUN ln -s /usr/bin/tini-static /rootfs/usr/local/bin/docker-init && \
    chroot /rootfs /usr/local/bin/docker-init --version | grep -q 'tini version 0\.19\.0' && \
    for b in dockerd docker-proxy docker containerd ctr containerd-shim-runc-v2 runc; do \
      test -x "/rootfs/usr/local/bin/$b" || { echo "/usr/local/bin/$b is missing" >&2; exit 1; }; done && \
    test -L /rootfs/usr/local/bin/docker-init && \
    test -x /rootfs/usr/bin/rootlesskit && test -x /rootfs/usr/bin/slirp4netns && test -x /rootfs/usr/bin/nsenter && \
    chroot /rootfs /usr/local/bin/runc --version | grep -q 'libseccomp: 2\.' && \
    { chroot /rootfs /usr/bin/newuidmap 2>&1 | grep -qi usage; } && test -u /rootfs/usr/bin/newuidmap && test -u /rootfs/usr/bin/newgidmap
# The scanners' inputs must be in the image: /etc/os-release and a dpkg status that names every package of the cut
# (chisel writes none; Dockerfile.vendor generates it, with each package's file list). The wall-clock paths go.
RUN --mount=type=bind,source=vendored/chisel,target=/chisel set -eu; \
    [ -e /rootfs/etc/os-release ] || { echo "no /etc/os-release: base-files_release-info is missing" >&2; exit 1; }; \
    [ "$(grep -c '^Package: ' /rootfs/var/lib/dpkg/status)" = "$(wc -l < /chisel/packages.tsv)" ] || \
      { echo "/var/lib/dpkg/status does not list every package of vendored/chisel/packages.tsv" >&2; exit 1; }; \
    rm -rf /rootfs/var/log/dpkg.log /rootfs/var/log/alternatives.log /rootfs/var/log/apt /rootfs/var/cache/ldconfig/aux-cache /rootfs/var/cache/fontconfig

FROM scratch
ARG SOURCE_DATE_EPOCH=1796332947
COPY --from=rootfs /rootfs/ /
ENV PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin \
    DOCKER_TLS_CERTDIR=/certs \
    XDG_RUNTIME_DIR=/run/user/1000 \
    DOCKER_HOST=unix:///run/user/1000/docker.sock
VOLUME /home/rootless/.local/share/docker
EXPOSE 2376
HEALTHCHECK --interval=10s --timeout=10s --start-period=30s --retries=5 \
  CMD docker info --format '{{.ServerVersion}}' >/dev/null || exit 1
USER rootless
WORKDIR /home/rootless
ENTRYPOINT ["dockerd-entrypoint.sh"]
CMD []
# >>> readystack OCI labels: strategies/docker.json image_labels plus the standard OCI labels,
# the set a generated kit carries (gen_dockerfile.label_lines). Written by scripts/kit_migrations.py;
# scripts/retarget.py re-renders it with every retarget. Never edit it by hand.
LABEL org.opencontainers.image.licenses="Apache-2.0"
LABEL org.opencontainers.image.title="Docker"
LABEL org.opencontainers.image.description="Docker Engine 29 and the Docker CLI, built from source, as a rootless Docker-in-Docker container: a disposable, isolated Docker host for CI pipelines and sandboxes, with the daemon running as a non-root user and its API protected by mutual TLS."
LABEL org.opencontainers.image.source="https://github.com/readystack-dev/docker"
LABEL org.opencontainers.image.version="29.10.1-CE-ubuntu24.04-r3"
LABEL org.opencontainers.image.revision="54cd494d0b39abfc7a958fcc876f706271f8b909"
LABEL readystack.upstream.source="https://github.com/moby/moby"
LABEL org.opencontainers.image.url="https://readystack.dev/products/docker"
LABEL org.opencontainers.image.documentation="https://github.com/readystack-dev/docker#readme"
LABEL org.opencontainers.image.authors="ReadyStack <contact@readystack.dev>"
LABEL org.opencontainers.image.vendor="ReadyStack.dev"
# <<< readystack OCI labels
