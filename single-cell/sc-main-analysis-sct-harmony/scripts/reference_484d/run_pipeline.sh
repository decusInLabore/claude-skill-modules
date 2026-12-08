#!/usr/bin/env bash
## Full SC22096HuOE analysis chain (revision 2026-11-20), submitted from the login node:
##   cd scripts/SC22096HuOE/analyses/02_Main_Analysis && slurm/run_pipeline.sh
## Steps 00-08 of 02_Main_Analysis, DGE of 03_DGE_Marker_Analysis, rendering of both
## websites and execution of both notebooks, chained with Slurm dependencies.
## The database / Shiny app refresh (slurm/run_viewer.sh) is NOT included: it writes to
## shared systems and is run separately after approval.
set -euo pipefail
M=$(cd "$(dirname "$0")/.." && pwd); D=$M/../03_DGE_Marker_Analysis
P=$(cd "$M/../../../.." && pwd)
dep(){ echo "--kill-on-invalid-dep=yes --dependency=afterok:$1"; }
cd "$M"
j0=$(slurm/run_step.sh 00_cellranger_metrics 16G 1 --time=00:30:00)
ja=$(slurm/run_step.sh 01a_species_assignment 64G 2 --time=01:00:00)
jb=$(slurm/run_step.sh 01b_load_and_qc 128G 4 --time=01:00:00 $(dep $ja))
j2=$(slurm/run_step.sh 02_doubletfinder 64G 4 --time=03:00:00 $(dep $jb))
j3=$(slurm/run_step.sh 03_sct_harmony 96G 8 --time=02:00:00 $(dep $j2))
j4=$(slurm/run_step.sh 04_integration_review 160G 8 --time=06:00:00 $(dep $j3))
j5=$(slurm/run_step.sh 05_integrated_object 96G 8 --time=02:00:00 $(dep $j4))
j6=$(slurm/run_step.sh 06_annotation 96G 4 --time=02:00:00 $(dep $j5))
j7=$(slurm/run_step.sh 07_obio_and_viewer_object 128G 8 --time=03:00:00 $(dep $j6))
j8=$(slurm/run_step.sh 08_alternative_workflows 200G 8 --time=08:00:00 $(dep $j6))
jr2=$(sbatch --parsable $(dep $j0:$j7:$j8) --export=ALL,STEP=sh,SCRIPT='quarto render --no-clean' --mem=128G --cpus-per-task=4 --time=08:00:00 --job-name=render02 slurm/job_template.sh)
jn2=$(sbatch --parsable $(dep $jr2) --export=ALL,STEP=sh,SCRIPT="cd notebooks && \$VENV/bin/jupyter nbconvert --to notebook --execute --ExecutePreprocessor.timeout=3600 --output-dir $P/workdir/SC22096HuOE_02_Main_Analysis --output 02_Main_Analysis.executed.ipynb 02_Main_Analysis.ipynb" --mem=48G --cpus-per-task=2 --time=02:00:00 --job-name=nb02 slurm/job_template.sh)
cd "$D"
jd=$(slurm/run_step.sh 01_dge_glmgampoi 160G 8 --time=08:00:00 $(dep $j7))
jr3=$(sbatch --parsable $(dep $jd:$jr2) --export=ALL,STEP=sh,SCRIPT='quarto render --no-clean' --mem=96G --cpus-per-task=4 --time=04:00:00 --job-name=render03 slurm/job_template.sh)
jn3=$(sbatch --parsable $(dep $jr3) --export=ALL,STEP=sh,SCRIPT="cd notebooks && \$VENV/bin/jupyter nbconvert --to notebook --execute --ExecutePreprocessor.timeout=3600 --output-dir $P/workdir/SC22096HuOE_03_DGE_Marker_Analysis --output 03_DGE_Marker_Analysis.executed.ipynb 03_DGE_Marker_Analysis.ipynb" --mem=48G --cpus-per-task=2 --time=02:00:00 --job-name=nb03 slurm/job_template.sh)
echo "00=$j0 01a=$ja 01b=$jb 02=$j2 03=$j3 04=$j4 05=$j5 06=$j6 07=$j7 08=$j8 render02=$jr2 nb02=$jn2 dge=$jd render03=$jr3 nb03=$jn3"
