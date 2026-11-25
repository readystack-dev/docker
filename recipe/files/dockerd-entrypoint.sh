#!/bin/sh
# ReadyStack Docker entrypoint: rootless Docker-in-Docker. Adapted from docker-library/docker's dockerd-entrypoint.sh
# (Apache-2.0, https://github.com/docker-library/docker), the entrypoint of docker:dind and docker:dind-rootless, with
# three changes:
#  1. rootless only: dockerd runs as the image user (rootless, uid 1000) inside a rootlesskit user namespace; the
#     container still needs --privileged, as docker:dind-rootless does;
#  2. without TLS (DOCKER_TLS_CERTDIR='') there is NO TCP listener (upstream then serves an unauthenticated tcp://:2375,
#     which is full control of the daemon for anyone who can reach it); the unix socket stays;
#  3. no modprobe and no iptables-legacy switch: in a user namespace kernel modules cannot be loaded, and Ubuntu's
#     iptables (nft) is used as installed.
# Arguments starting with '-' are passed to dockerd; any other command is run as given (e.g. `docker version`).
set -eu

_tls_ensure_private() {
	f="$1"
	[ -s "$f" ] || openssl genrsa -out "$f" 4096
}
_tls_san() {
	{
		ip -oneline address | awk '{ gsub(/\/.+$/, "", $4); print "IP:" $4 }'
		{
			cat /etc/hostname
			echo 'docker'
			echo 'localhost'
			hostname -f 2>/dev/null || :
			hostname -s 2>/dev/null || :
		} | sed 's/^/DNS:/'
		[ -z "${DOCKER_TLS_SAN:-}" ] || echo "$DOCKER_TLS_SAN"
	} | grep -v '^DNS:$' | sort -u | xargs printf '%s,' | sed "s/,\$//"
}
_tls_generate_certs() {
	dir="$1"
	# server/{ca,cert,key}.pem without ca/key.pem: the operator manages the CA; only verify.
	if [ -s "$dir/server/ca.pem" ] && [ -s "$dir/server/cert.pem" ] && [ -s "$dir/server/key.pem" ] && [ ! -s "$dir/ca/key.pem" ]; then
		openssl verify -CAfile "$dir/server/ca.pem" "$dir/server/cert.pem"
		return 0
	fi
	certValidDays='825'
	if [ -s "$dir/ca/key.pem" ] || [ ! -s "$dir/ca/cert.pem" ]; then
		mkdir -p "$dir/ca"
		_tls_ensure_private "$dir/ca/key.pem"
		openssl req -new -key "$dir/ca/key.pem" -out "$dir/ca/cert.pem" -subj '/CN=ReadyStack docker CA' \
			-x509 -days "$certValidDays" -addext keyUsage=critical,digitalSignature,keyCertSign
	fi
	if [ -s "$dir/ca/key.pem" ]; then
		mkdir -p "$dir/server"
		_tls_ensure_private "$dir/server/key.pem"
		openssl req -new -key "$dir/server/key.pem" -out "$dir/server/csr.pem" -subj '/CN=ReadyStack docker server'
		printf '[ x509_exts ]\nextendedKeyUsage = serverAuth\nsubjectAltName = %s\n' "$(_tls_san)" > "$dir/server/openssl.cnf"
		openssl x509 -req -in "$dir/server/csr.pem" -CA "$dir/ca/cert.pem" -CAkey "$dir/ca/key.pem" -CAcreateserial \
			-out "$dir/server/cert.pem" -days "$certValidDays" -extfile "$dir/server/openssl.cnf" -extensions x509_exts
		cp "$dir/ca/cert.pem" "$dir/server/ca.pem"
		openssl verify -CAfile "$dir/server/ca.pem" "$dir/server/cert.pem"

		mkdir -p "$dir/client"
		_tls_ensure_private "$dir/client/key.pem"
		# readable by the client contexts that mount /certs/client (upstream's choice too)
		chmod 0644 "$dir/client/key.pem"
		openssl req -new -key "$dir/client/key.pem" -out "$dir/client/csr.pem" -subj '/CN=ReadyStack docker client'
		printf '[ x509_exts ]\nextendedKeyUsage = clientAuth\n' > "$dir/client/openssl.cnf"
		openssl x509 -req -in "$dir/client/csr.pem" -CA "$dir/ca/cert.pem" -CAkey "$dir/ca/key.pem" -CAcreateserial \
			-out "$dir/client/cert.pem" -days "$certValidDays" -extfile "$dir/client/openssl.cnf" -extensions x509_exts
		cp "$dir/ca/cert.pem" "$dir/client/ca.pem"
		openssl verify -CAfile "$dir/client/ca.pem" "$dir/client/cert.pem"
	fi
}

ports=
if [ "$#" -eq 0 ] || [ "${1#-}" != "$1" ]; then
	uid="$(id -u)"
	if [ "$uid" = '0' ]; then
		echo >&2 "docker: this image runs dockerd rootless as the user rootless (uid 1000); do not start it with --user 0"
		exit 1
	fi
	: "${XDG_RUNTIME_DIR:=/run/user/$uid}"
	dockerSocket="unix://$XDG_RUNTIME_DIR/docker.sock"
	case "${DOCKER_HOST:-}" in
		unix://*) dockerSocket="$DOCKER_HOST" ;;
	esac
	if [ -n "${DOCKER_TLS_CERTDIR:-}" ]; then
		_tls_generate_certs "$DOCKER_TLS_CERTDIR"
		set -- dockerd \
			--host="$dockerSocket" \
			--host=tcp://0.0.0.0:2376 \
			--tlsverify \
			--tlscacert "$DOCKER_TLS_CERTDIR/server/ca.pem" \
			--tlscert "$DOCKER_TLS_CERTDIR/server/cert.pem" \
			--tlskey "$DOCKER_TLS_CERTDIR/server/key.pem" \
			"$@"
		ports='-p 0.0.0.0:2376:2376/tcp'
	else
		echo >&2 "docker: DOCKER_TLS_CERTDIR is empty: the Docker API is served on $dockerSocket only, with no TCP listener"
		set -- dockerd --host="$dockerSocket" "$@"
	fi
fi

if [ "$1" = 'dockerd' ]; then
	uid="$(id -u)"
	user="$(id -un 2>/dev/null || :)"
	: "${XDG_RUNTIME_DIR:=/run/user/$uid}"
	export XDG_RUNTIME_DIR
	# a stale PID file from an unclean stop keeps dockerd from starting
	rm -f "$XDG_RUNTIME_DIR/docker.pid" "$XDG_RUNTIME_DIR/dockerd-rootless/child_pid" 2>/dev/null || :
	# tini as PID 1 of the namespace reaps the zombie shims (docker-library/docker#318)
	set -- docker-init -- "$@"
	if ! grep -qE "^($uid${user:+|$user}):" /etc/subuid || ! grep -qE "^($uid${user:+|$user}):" /etc/subgid; then
		echo >&2 "docker: missing entries in /etc/subuid and/or /etc/subgid for $uid"
		exit 1
	fi
	if ! mkdir -p "$XDG_RUNTIME_DIR" || [ ! -w "$XDG_RUNTIME_DIR" ] || ! mkdir -p "$HOME/.local/share/docker" || [ ! -w "$HOME/.local/share/docker" ]; then
		echo >&2 "docker: need writable HOME ($HOME) and XDG_RUNTIME_DIR ($XDG_RUNTIME_DIR) for user $uid"
		exit 1
	fi
	if [ -f /proc/sys/user/max_user_namespaces ] && [ "$(cat /proc/sys/user/max_user_namespaces)" = '0' ]; then
		echo >&2 "docker: user namespaces are disabled on this host (user.max_user_namespaces is 0)"
		exit 1
	fi
	# shellcheck disable=SC2086 # $ports and DOCKERD_ROOTLESS_ROOTLESSKIT_FLAGS are word lists
	# /usr/bin/rootlesskit by path: Ubuntu hosts' AppArmor profile for that path is what allows the user namespace.
	exec /usr/bin/rootlesskit \
		--net="${DOCKERD_ROOTLESS_ROOTLESSKIT_NET:-slirp4netns}" \
		--mtu="${DOCKERD_ROOTLESS_ROOTLESSKIT_MTU:-1500}" \
		--disable-host-loopback \
		--port-driver=builtin \
		--copy-up=/etc \
		--copy-up=/run \
		$ports \
		${DOCKERD_ROOTLESS_ROOTLESSKIT_FLAGS:-} \
		"$@"
fi

exec "$@"
