#!/bin/bash
#SBATCH --job-name=RN26289_gmt
#SBATCH --partition=ncpu
#SBATCH --cpus-per-task=1
#SBATCH --mem=16G
#SBATCH --time=01:00:00
#SBATCH --output=%x.%j.out
set -euo pipefail
PROJECT=/nemo/stp/babs/working/boeings/Projects/miguelaliagai/risha.amarsi/bulkRNAseq_PRLR_knockout_RN26289
IMAGE=/flask/apps/containers/all-singularity-images/r450.python310.ubuntu.22.04.v3.sif
LIB=$PROJECT/scripts/RN26289/analysis/01_main_analysis/renv/library/R-4.5/x86_64-pc-linux-gnu
module purge; ml Singularity/3.6.4
singularity exec --cleanenv --no-home -B /nemo -B /camp -B /flask \
    --env RN_PROJECT="$PROJECT",R_LIBS_USER="$LIB" \
    "$IMAGE" Rscript "$PROJECT/scripts/RN26289/scripts_slurm/build_project_gmt_RN26289.R"
