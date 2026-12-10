#!/bin/bash
# Copy a validated .sif into the institute image folder, never overwriting an existing file,
# verify the copy by sha256 and give it the same mode and ACL as the reference image.
#   bash deploy_to_flask.sh <new.sif> <dest_name.sif> [reference.sif]
# Run on a NEMO node (login node is fine: one sequential copy, no compute).
set -euo pipefail
NEW=${1:?new .sif}; NAME=${2:?destination file name}
DEST_DIR=${DEST_DIR:-/flask/apps/containers/all-singularity-images}
REF=${3:-$DEST_DIR/r450.python310.ubuntu.22.04.v3.sif}
DEST=$DEST_DIR/$NAME; TMP=$DEST_DIR/.${NAME}.partial.$$
[ -e "$DEST" ] && { echo "REFUSING: $DEST already exists (move it aside yourself if intended)"; exit 3; }
[ -r "$REF" ] || { echo "reference $REF not readable"; exit 2; }
trap 'rm -f "$TMP"' EXIT
cp --preserve=timestamps "$NEW" "$TMP"
s_new=$(sha256sum "$NEW" | cut -d" " -f1); s_tmp=$(sha256sum "$TMP" | cut -d" " -f1)
[ "$s_new" = "$s_tmp" ] || { echo "CHECKSUM MISMATCH $s_new vs $s_tmp"; exit 4; }
chmod --reference="$REF" "$TMP"
if command -v getfacl >/dev/null && command -v setfacl >/dev/null; then
  getfacl -p "$REF" 2>/dev/null | setfacl --set-file=- "$TMP" || echo "WARNING: ACL copy failed; check access for users"
fi
mv -n "$TMP" "$DEST"; trap - EXIT
[ -e "$TMP" ] && { echo "mv -n did not move (race?)"; exit 5; }
echo "DEPLOYED $DEST"; echo "sha256 $s_new"
ls -la "$REF" "$DEST"; getfacl -p "$DEST" 2>/dev/null | grep -vE '^#|^$' | tr '\n' ' '; echo
