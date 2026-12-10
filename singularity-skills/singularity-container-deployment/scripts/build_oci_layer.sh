#!/bin/bash
#SBATCH --job-name=sif_to_layer
#SBATCH --partition=ncpu
#SBATCH --time=04:00:00
#SBATCH --cpus-per-task=8
#SBATCH --mem=32G
#SBATCH --output=logs/%x.%j.out
# Turn a .sif into one gzip'd rootfs tar layer for Docker Hub (same packing as the 2026.11 v3
# upload: single layer, full file tree incl. /.singularity.d). Ownership is kept exactly by
# unpacking and tarring inside ONE fakeroot session.
#   sbatch --export=ALL,SIF=/path/x.sif,NAME=x build_oci_layer.sh
# Needs ./fakeroot/bin/fakeroot (singularity-apptainer-rootless-build/scripts/install_fakeroot.sh).
set -euo pipefail
B=$SLURM_SUBMIT_DIR; cd $B; mkdir -p logs oci
SIF=${SIF:?set SIF}; NAME=${NAME:?set NAME}
FR=${FAKEROOT:-$B/fakeroot/bin/fakeroot}; [ -x "$FR" ] || { echo "no fakeroot at $FR"; exit 2; }
ml Apptainer/1.4.2
W=${TMPDIR:-/tmp}/layer_$SLURM_JOB_ID; mkdir -p $W; trap 'chmod -R u+rwX $W 2>/dev/null; rm -rf $W' EXIT
ID=$(apptainer sif list "$SIF" | awk -F'|' '/Squashfs/ {gsub(/ /,"",$1); print $1; exit}')
[ -n "$ID" ] || { echo "no squashfs partition found"; apptainer sif list "$SIF"; exit 3; }
apptainer sif dump "$ID" "$SIF" > $W/rootfs.sqfs
OUT=$B/oci/$NAME.rootfs.tar.gz
"$FR" -- bash -c "set -e; unsquashfs -no-progress -d $W/rootfs $W/rootfs.sqfs >/dev/null; \
  tar -C $W/rootfs --numeric-owner -cf - . | gzip -6 > $OUT.partial"
mv $OUT.partial $OUT
sha256sum $OUT | tee $OUT.sha256
ls -la $OUT
echo "files: $(tar -tzf $OUT | wc -l)"
echo "check: $(tar -tzvf $OUT ./etc/shadow ./usr/local/bin/claude ./.singularity.d/env/90-environment.sh 2>&1 | tr '\n' ';')"
