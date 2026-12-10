#!/bin/bash
# Push a rootfs layer to Docker Hub as <REPO>:<TAG> with crane, set config (env, cmd, platform,
# OCI labels like the 2026.11 upload), optionally move `latest`. Runs where the Docker Hub token
# is available (Claude sandbox cell that declares the credential DOCKERHUB_TOKEN).
#   LAYER=oci/x.rootfs.tar.gz REPO=boeings/r450.python310.ubuntu.22.04 TAG=2026.12 \
#   VERSION_LABEL=2026.12 SIF_SHA256=<sha> MOVE_LATEST=1 bash push_dockerhub.sh
# The token is read from $DOCKERHUB_TOKEN and never printed; the crane login lives in a
# temporary DOCKER_CONFIG that is deleted on exit.
set -euo pipefail
: "${LAYER:?}" "${REPO:?}" "${TAG:?}" "${SIF_SHA256:?}"
DH_USER=${DH_USER:-${REPO%%/*}}
CRANE=${CRANE:-$(command -v crane || echo ./tools/crane)}
[ -x "$CRANE" ] || { echo "crane not found; download go-containerregistry_Linux_x86_64.tar.gz"; exit 2; }
[ -n "${DOCKERHUB_TOKEN:-}" ] || { echo "DOCKERHUB_TOKEN not set (declare the credential)"; exit 2; }
export DOCKER_CONFIG=$(mktemp -d); trap 'rm -rf "$DOCKER_CONFIG"' EXIT
printf '%s' "$DOCKERHUB_TOKEN" | "$CRANE" auth login index.docker.io -u "$DH_USER" --password-stdin >/dev/null
REF=docker.io/$REPO:$TAG
"$CRANE" append -f "$LAYER" -t "$REF"
"$CRANE" mutate "$REF" -t "$REF" --set-platform linux/amd64 --cmd /bin/bash -w / \
  -e PATH=/opt/conda/bin:/usr/local/bin:/usr/local/sbin:/usr/sbin:/usr/bin:/sbin:/bin \
  -e R_HOME=/usr/local/lib/R -e LD_LIBRARY_PATH=/usr/local/lib/R/lib \
  -e LANG=en_US.UTF-8 -e LC_ALL=en_US.UTF-8 \
  -l org.opencontainers.image.title="${REPO#*/}" \
  -l org.opencontainers.image.version="${VERSION_LABEL:-$TAG}" \
  -l org.opencontainers.image.created="$(date +%F)" \
  -l org.opencontainers.image.authors="${AUTHORS:-Stefan Boeing}" \
  -l org.opencontainers.image.base.name=docker.io/library/ubuntu:22.04 \
  -l org.opencontainers.image.source=${SOURCE_URL:-https://github.com/decusInLabore/singularityInstance} \
  -l org.opencontainers.image.description="${IMAGE_DESC:-R 4.5.0 and Python 3.10 on Ubuntu 22.04 for single-cell analysis, with Claude Code}" \
  -l uk.ac.crick.babs.sif.sha256="$SIF_SHA256"
if [ "${MOVE_LATEST:-0}" = 1 ]; then "$CRANE" tag "$REF" latest; echo "latest -> $TAG"; fi
echo "DIGEST $("$CRANE" digest "$REF")"
"$CRANE" config "$REF" | python3 -c "import sys,json;c=json.load(sys.stdin);print('arch',c.get('architecture'),'cmd',c['config'].get('Cmd'));print('labels',sorted(c['config'].get('Labels',{})))"
