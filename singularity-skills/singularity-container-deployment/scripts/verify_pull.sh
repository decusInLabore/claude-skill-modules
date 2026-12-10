#!/bin/bash
#SBATCH --job-name=verify_pull
#SBATCH --partition=ncpu
#SBATCH --time=02:00:00
#SBATCH --cpus-per-task=8
#SBATCH --mem=32G
#SBATCH --output=logs/%x.%j.out
# Pull the published image back from Docker Hub anonymously and compare it with the deployed
# .sif (same inside_checks.sh as the build skill).
#   sbatch --export=ALL,IMAGE=boeings/r450.python310.ubuntu.22.04:2026.12,DEPLOYED=/flask/.../x.sif verify_pull.sh
B=$SLURM_SUBMIT_DIR; cd $B; mkdir -p compare logs
IMAGE=${IMAGE:?}; DEPLOYED=${DEPLOYED:?}
ml Apptainer/1.4.2
export APPTAINER_CACHEDIR=$B/cache APPTAINER_TMPDIR=${TMPDIR:-/tmp}/pull_$SLURM_JOB_ID; mkdir -p $APPTAINER_TMPDIR
PULLED=$B/pulled_$(echo $IMAGE | tr '/:' '__').sif
apptainer pull --force $PULLED docker://$IMAGE; rm -rf $APPTAINER_TMPDIR
ml purge; ml Singularity/3.6.4
for t in deployed pulled; do img=$DEPLOYED; [ $t = pulled ] && img=$PULLED
  singularity exec --cleanenv --env OUTDIR=$B/compare,TAG=$t --bind /nemo:/nemo,/camp:/camp $img bash $B/inside_checks.sh > compare/checks_$t.tsv 2>compare/checks_$t.err
done
echo "== check differences (deployed vs pulled) =="; diff <(sort compare/checks_deployed.tsv) <(sort compare/checks_pulled.tsv) && echo NONE
for k in dpkg pip rlib; do diff -q compare/${k}_deployed.txt compare/${k}_pulled.txt >/dev/null && echo "$k identical" || echo "$k DIFFERS"; done
echo "== PATH preference for host-side claude in pulled image =="
singularity exec $PULLED bash -c 'ls /.singularity.d/env/; echo PATH=$PATH'
echo "== runscript of pulled image (expected: docker CMD /bin/bash, not the def runscript) =="
singularity inspect --runscript $PULLED | head -5
ls -la $PULLED $DEPLOYED
