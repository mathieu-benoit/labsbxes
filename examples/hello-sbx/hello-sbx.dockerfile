# syntax=docker/dockerfile:1.7
#
# Content overlay: the lab's instructions, landing where the Labspace kit looks
# for them, and the sbx CLI.
#
# The `shell` kits are Debian (Docker Hardened Images), so the sbx CLI comes
# from the docker-sbx package of the DHI package repository, which their apt
# sources already list. get.docker.com sets up Ubuntu repositories instead and
# can't find the package there.

# Build stage only: the distribution of the runtime workload, pinned by the
# digest the Labspace kit is built with (../../kit/labspace.dockerfile).
ARG BASE_IMAGE=docker.io/sbx/shell@sha256:89ed5d63def6bfb2373d408e3ab6ad55aa5c010f884a182a78299fcf85ea42d1

FROM ${BASE_IMAGE} AS build
USER root

# THE PIN. Supplied by the descriptor's `sbxVersion` arg; no default on purpose,
# a missing value must fail the build rather than install the newest version.
ARG SBX_VERSION

# Install the package and its dependencies, then copy out only the files of
# the packages this install added: the overlay lands on a base that already
# has the others. The dpkg database is not copied, since overwriting it would
# drop the packages of the workload or of other kits; apt in the sandbox then
# doesn't know about these, which is fine for a CLI.
RUN <<'EOF'
set -eux
[ -n "${SBX_VERSION}" ] || { echo "SBX_VERSION must be set" >&2; exit 1; }
apt-get update
version="$(apt-cache madison docker-sbx | awk -v v="${SBX_VERSION}" '$3 ~ "^" v "-" {print $3; exit}')"
[ -n "$version" ] || { echo "docker-sbx ${SBX_VERSION} is not in the package repository" >&2; exit 1; }
dpkg-query -W -f='${Package}\n' | sort > /tmp/before
DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends "docker-sbx=$version"
dpkg-query -W -f='${Package}\n' | sort > /tmp/after
comm -13 /tmp/before /tmp/after | tee /tmp/added
mkdir -p /out
for pkg in $(cat /tmp/added); do
  dpkg -L "$pkg" | while read -r f; do
    case "$f" in /usr/share/doc/*|/usr/share/man/*) continue ;; esac
    if [ -f "$f" ] || [ -L "$f" ]; then cp -a --parents "$f" /out; fi
  done
done
reported="$(sbx version)"
case "$reported" in
  "sbx version v${SBX_VERSION} "*) ;;
  *) echo "pin mismatch: wanted ${SBX_VERSION}, binary reports '$reported'" >&2; exit 1 ;;
esac
EOF

FROM scratch
COPY --from=build /out /
COPY labspace /opt/labspace/content/labspace
