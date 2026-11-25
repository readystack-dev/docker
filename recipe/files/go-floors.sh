#!/bin/sh
# go-floors.sh <go module dir> — the CVE floors (strategies/docker.json dep_bumps), applied raise-only to ONE Go module
# tree, then `go mod tidy && go mod vendor`. Dockerfile.vendor runs it in every Go source stage, so all bundled binaries
# share one list (no per-binary drift). The same tool as product-kits/rancher/build/go-floors.sh.
#
# Raise-only and present-only: a module the tree does not use is skipped, and one it already pins at or above the floor
# is left alone (a bare `go get m@vX` SETS the version, which can DOWNGRADE: traefik chain 475). A module the tree pins
# with a `replace` gets its replace raised (a replace overrides require); a replace to a fork keeps the fork's path.
# Exact versions only, never @latest: an unbounded floor resolves differently on every vendor run.
set -eu
cd "$1"
FLOORS='
golang.org/x/crypto v0.56.0
golang.org/x/net v0.62.0
google.golang.org/grpc v1.83.2
github.com/klauspost/compress v1.20.3
github.com/go-jose/go-jose/v4 v4.1.6
github.com/moby/sys/user v0.4.1
'
FLOORS="$FLOORS
$(printf '%s\n' ${FLOORS_EXTRA:-} | tr '=' ' ')"
# Fail closed (L-A133): only "not a known dependency" means the tree does not use the module (an empty answer); any
# other error (a missing go.sum entry, the proxy unreachable) fails floor(), and set -e stops the floors there instead
# of skipping that one and every later one.
ver() {
  e=$(mktemp)
  if v=$(go list -mod=mod -m -f '{{if .Replace}}{{.Replace.Version}}{{else}}{{.Version}}{{end}}' "$1" 2>"$e"); then
    rm -f "$e"; printf '%s\n' "$v"; return 0
  fi
  if grep -q 'not a known dependency' "$e"; then rm -f "$e"; return 0; fi
  cat "$e" >&2; rm -f "$e"; return 1
}
floor() {
  cur=$(ver "$1") || return 1; [ -n "$cur" ] || return 0
  [ "$(printf '%s\n%s\n' "$cur" "$2" | sort -V | tail -1)" = "$cur" ] && return 0
  rp=$(go list -mod=mod -m -f '{{if .Replace}}{{.Replace.Path}}{{end}}' "$1") || return 1
  if [ -n "$rp" ]; then go mod edit -replace="$1=$rp@$2"; else go mod edit -require="$1@$2"; fi
  echo "floor $1 $cur -> $2"
}
echo "$FLOORS" | while read -r m v; do if [ -n "$m" ]; then floor "$m" "$v"; fi; done
go mod tidy
go mod vendor
