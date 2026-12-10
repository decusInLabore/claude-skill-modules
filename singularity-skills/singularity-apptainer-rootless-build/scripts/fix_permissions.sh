#!/bin/bash
#SBATCH --job-name=fix_permissions
#SBATCH --partition=ncpu
#SBATCH --time=02:00:00
#SBATCH --cpus-per-task=16
#SBATCH --mem=64G
#SBATCH --output=logs/%x.%j.out
# Rootless (--fakeroot) builds keep the real temporary mode of files whose final
# chmod happened under fakeroot (e.g. /etc/inputrc 600, R's KaTeX help dir 700).
# Restore the modes a root build gives (verified against the v3 image built as
# root). Re-check with compare_to_reference.sh; extend the list if needed.
#   sbatch --export=ALL,NAME=r450.python310.ubuntu.22.04.v4 fix_permissions.sh
set -euo pipefail
B=$SLURM_SUBMIT_DIR; cd $B; NAME=${NAME:?set NAME}
export PATH=$B/fakeroot/bin:$PATH
ml Apptainer/1.4.2
export APPTAINER_CACHEDIR=$B/cache
export APPTAINER_TMPDIR=/tmp/apt_fix_$SLURM_JOB_ID; mkdir -p $APPTAINER_TMPDIR
SB=$APPTAINER_TMPDIR/sandbox
apptainer build --fakeroot --sandbox $SB $NAME.raw.sif
apptainer exec --fakeroot --writable --no-home $SB bash -c '
  set -e
  chmod 644 /etc/default/keyboard /etc/inputrc /etc/locale.gen /etc/papersize \
            /etc/perl/XML/SAX/ParserDetails.ini /var/lib/xfonts/excluded-aliases \
            /var/lib/ucf/hashfile.* "/var/lib/ucf/cache/:etc:papersize" \
            "/var/lib/ucf/cache/:etc:perl:XML:SAX:ParserDetails.ini"
  find /usr/local/lib/R/doc/html/katex -type d -exec chmod 755 {} +
  find /usr/local/lib/R/doc/html/katex -type f -exec chmod 644 {} +
  echo "root-owned 600/700 entries left under /etc /usr /var/lib (should be few, e.g. ssl/private):"
  find /etc /usr /var/lib -xdev -user root \( -perm 600 -o -perm 700 \) 2>/dev/null | head -20'
apptainer build --fakeroot --force $NAME.sif $SB
rm -rf $APPTAINER_TMPDIR
ls -la $NAME.sif
