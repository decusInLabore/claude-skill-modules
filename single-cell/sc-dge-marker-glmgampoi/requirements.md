# Requirements - sc-dge-marker-glmgampoi

Tested 2026-11-20 (DGE job of the full chain, COMPLETED) in the Crick container `r450.python310.ubuntu.22.04.v3.sif`
(R 4.5.0, Bioconductor 3.22). Versions read from `analyses/03_DGE_Marker_Analysis/renv.lock`.

## R (module renv)
| package | tested | source | role |
|---|---|---|---|
| glmGamPoi | 1.22.0 | Bioconductor | `glm_gp`, `test_de` (+ `pseudobulk_by`) |
| fgsea | 1.36.2 | Bioconductor | preranked GSEA |
| msigdbr | 26.1.1 | CRAN | Hallmark sets (`collection = "H"`, fallback `category = "H"`) |
| Seurat / SeuratObject | 5.5.1 / 5.4.0 | GitHub / CRAN | object access |
| Matrix | 1.7-6 | CRAN | |
| dplyr | 1.2.1 | GitHub | summaries |
| BiocParallel | 1.44.0 | Bioconductor | |
| DelayedArray / matrixStats | 0.36.1 / 1.5.0 | Bioconductor / CRAN | glmGamPoi back end |
| ComplexHeatmap | 2.26.1 | Bioconductor | marker heatmaps |
| ggplot2 | 4.0.3 | CRAN | volcano / MA / violin |
| DT | 0.34.0 | CRAN | report tables |
| biologicSeqTools2 | 0.0.0.9000 | GitHub | Obio tables |

Install extra packages with `slurm/add_packages.R` (renv::install + snapshot) as a Slurm job; never in parallel with
the 02 module (shared renv cache).

## Compute
`slurm/run_step.sh 01_dge_glmgampoi 160G 8 --time=08:00:00` (as in `02_Main_Analysis/slurm/run_pipeline.sh`).
The single-cell fit uses a dense count matrix (`as.matrix(cnt)`, all 14,189 cells x genes in >= 10 cells), hence the
memory. render03: 96G / 4 / 04:00:00; nb03: 48G / 2 / 02:00:00.
