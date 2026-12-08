# Requirements - sc-main-analysis-sct-harmony

Tested 2026-11-20 (full chain, all jobs COMPLETED) in the Crick container `r450.python310.ubuntu.22.04.v3.sif`
(R 4.5.0, Bioconductor 3.22, system Python 3.10.12, Quarto 1.8.27; md5 `645ddfcf9c6106fa5a37e78c53f3b795`).
Versions below are read from `analyses/02_Main_Analysis/renv.lock` (renv 1.3.0).

## R (module renv; library module-scoped, cache global, `RENV_PATHS_ROOT=P/workdir/renv_root`)
| package | tested | source | role |
|---|---|---|---|
| Seurat | 5.5.1 | GitHub | all computations (v5) |
| SeuratObject | 5.4.0 | CRAN | |
| sctransform | 0.4.3 | CRAN | SCTransform v2 |
| harmony | 2.0.5 | CRAN | integration on sampleName |
| uwot | 0.2.5 | CRAN | UMAP |
| leidenbase | 0.1.37 | GitHub | Leiden (`algorithm = 4`) |
| igraph | 2.3.4 | CRAN | |
| DoubletFinder | 2.0.6 | GitHub chris-mcginnis-ucsf | doublet flags |
| AUCell | 1.32.0 | Bioconductor | category scores |
| decoupleR | 2.16.0 | Bioconductor | ulm annotation |
| mclust | 6.1.3 | CRAN | ARI |
| ComplexHeatmap | 2.26.1 | Bioconductor | heatmaps |
| ggplot2 | 4.0.3 | CRAN | plots |
| ggrastr | 1.0.2 | CRAN | rasterised points |
| clustree | 0.5.1 | CRAN | (clustering tree re-implemented in ggplot2, see Gotchas) |
| sleepwalk | 0.3.2 | CRAN | Euclidean distance chapter |
| msigdbr | 26.1.1 | CRAN | |
| dplyr / tidyr | 1.2.1 / 1.3.2 | | |
| Matrix | 1.7-6 | CRAN | |
| DT | 0.34.0 | CRAN | report tables |
| biologicSeqTools2 / biologicToolsSC / biologicViewerSC | 0.0.0.9000 / 0.0.0.9000 / 0.0.1.0 | GitHub | Obio, viewer |
| RMySQL | 0.11.3 | GitHub | DB (viewer step only) |

Same versions as module 01 for Seurat 5.5.1 / SeuratObject 5.4.0 / sctransform 0.4.3 / harmony 2.0.5 / uwot 0.2.5; the
UMAP reproducibility check depends on them.

Install extra packages with `slurm/add_packages.R` (renv::install + snapshot) as a Slurm job. Install the modules
**sequentially**, never in parallel (shared cache race; `--dependency=afterany`).

## Python (notebooks)
venv `/nemo/lab/rouhanif/home/users/boeings/venv/single_cell_venv_310` (system Python 3.10.12): jupyter 1.1.1,
nbconvert 7.16.6, ipykernel 7.1.0, rpy2 3.6.7. The first notebook cell preloads `libR.so` with `RTLD_GLOBAL`.

## Compute (Slurm, account `u_babs`, partition `ncpu`; values of `slurm/run_pipeline.sh`)
| step | mem / cpus / time |
|---|---|
| 00_cellranger_metrics | 16G / 1 / 00:30:00 |
| 01a_species_assignment | 64G / 2 / 01:00:00 |
| 01b_load_and_qc | 128G / 4 / 01:00:00 |
| 02_doubletfinder | 64G / 4 / 03:00:00 |
| 03_sct_harmony | 96G / 8 / 02:00:00 |
| 04_integration_review | 160G / 8 / 06:00:00 |
| 05_integrated_object | 96G / 8 / 02:00:00 |
| 06_annotation | 96G / 4 / 02:00:00 |
| 07_obio_and_viewer_object | 128G / 8 / 03:00:00 |
| 08_alternative_workflows | 200G / 8 / 08:00:00 |
| render02 (`quarto render --no-clean`) | 128G / 4 / 08:00:00 |
| nb02 (nbconvert execute) | 48G / 2 / 02:00:00 |

Full chain incl. DGE, render03 and nb03: ~2.5-3 h (last run 2026-11-20 ~2.7 h).
Batch shells do not run renv activation before R starts: `slurm/lib/preamble.sh` pins `R_LIBS` to the platform
subdirectory (`.../R/library/linux-ubuntu-jammy/R-4.5/x86_64-pc-linux-gnu`) and exports `OMP_NUM_THREADS` etc. to the
CPU count.
