#!/bin/bash
#SBATCH --job-name=build_sif
#SBATCH --partition=ncpu
#SBATCH --time=12:00:00
#SBATCH --cpus-per-task=32
#SBATCH --mem=128G
#SBATCH --output=logs/%x.%j.out
# Rootless build on a NEMO compute node. Usage (from your build dir):
#   sbatch --export=ALL,DEF=r450.python310.ubuntu.22.04.v4.def,NAME=r450.python310.ubuntu.22.04.v4 build_sif.sh
# Writes $NAME.raw.sif; then run fix_permissions.sh to produce $NAME.sif.
# If the log stops growing for >20 min at an apt-get step, a mirror connection
# has stalled: scancel and resubmit (optionally with --exclude=<node>).
set -uo pipefail
B=$SLURM_SUBMIT_DIR; cd $B; mkdir -p logs
DEF=${DEF:?set DEF}; NAME=${NAME:?set NAME}
export PATH=$B/fakeroot/bin:$PATH
ml Apptainer/1.4.2
export APPTAINER_CACHEDIR=$B/cache
export APPTAINER_TMPDIR=/tmp/apt_build_$SLURM_JOB_ID; mkdir -p $APPTAINER_TMPDIR
apptainer build --fakeroot --force $NAME.raw.sif $DEF > logs/build_$NAME.$SLURM_JOB_ID.log 2>&1
rc=$?; rm -rf $APPTAINER_TMPDIR; echo BUILD_EXIT=$rc; exit $rc
