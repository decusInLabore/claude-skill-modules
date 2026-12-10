#!/bin/bash
#SBATCH --job-name=install_fakeroot
#SBATCH --partition=ncpu
#SBATCH --time=00:30:00
#SBATCH --cpus-per-task=4
#SBATCH --mem=8G
#SBATCH --output=logs/%x.%j.out
# One-off: compile the `fakeroot` command into ./fakeroot (run from your build dir).
# Apptainer's rootless --fakeroot mode needs it on PATH when the user has no
# /etc/subuid entry (the case on NEMO); without it apt-get fails in %post.
# capset wrapping is disabled because NEMO nodes lack the libcap headers.
set -euo pipefail
B=${SLURM_SUBMIT_DIR:-$PWD}; FR=$B/fakeroot; V=1.37.1.1
W=$(mktemp -d /tmp/frsrc.XXXX); cd $W
curl -fsSL -O https://deb.debian.org/debian/pool/main/f/fakeroot/fakeroot_${V}.orig.tar.gz
tar xzf fakeroot_${V}.orig.tar.gz; cd fakeroot-${V}
ac_cv_func_capset=no ./configure --prefix=$FR --quiet
make -j${SLURM_CPUS_PER_TASK:-4} >/dev/null; make install >/dev/null
cd $B; rm -rf $W
$FR/bin/fakeroot id -u   # prints 0
