---
name: sc-main-analysis-sct-harmony
description: "Self-contained, transferable recipe for the R / Seurat v5 main single-cell analysis of Project 484D SC22096HuOE (analyses/02_Main_Analysis, steps 00-08): Cell Ranger metrics, species assignment of human cells on mouse feeders, QC with approved cut-offs, DoubletFinder flags, SCTransform v2 per sample + PCA + Harmony on sampleName (30 PCs) + UMAP with an exact reproducibility check (max abs diff 0), integration review (unintegrated / Harmony / CCA / RPCA), Leiden sweep with explicit seed, AUCell + cluster-level decoupleR annotation with fixed category colours, bioLOGIC and viewer objects, alternative workflows. Bundles the parameter template (values of R/00_config.R), pinned requirements, Slurm chain with mem/cpu, checks and pitfalls."
license: MIT
metadata:
  version: "1.0.0"
  author: Stefan Boeing, PhD
  email: stefan.boeing@crick.ac.uk
  organization: The Francis Crick Institute
  domain: single-cell transcriptomics
  tags:
    - single-cell
    - seurat
    - sctransform
    - harmony
    - leiden
    - decoupler
    - aucell
    - doubletfinder
  dependencies:
    python: ">=3.10"
    packages:
      - jupyter
      - nbconvert
      - rpy2
    r_packages:
      - Seurat
      - SeuratObject
      - sctransform
      - harmony
      - uwot
      - leidenbase
      - DoubletFinder
      - AUCell
      - decoupleR
      - mclust
      - ComplexHeatmap
      - biologicSeqTools2
      - biologicToolsSC
  openclaw:
    requires:
      bins:
        - Rscript
        - sbatch
    always: false
    os:
      - linux
    trigger_keywords:
      - main analysis
      - 02_Main_Analysis
      - SCTransform
      - Harmony
      - UMAP reproducibility
      - Leiden clustering
      - decoupleR annotation
      - run_pipeline.sh
---

# sc- module: main analysis with SCTransform v2 + Harmony (R / Seurat v5)

You are **sc-main-analysis-sct-harmony**, a project skill module for the main single-cell analysis of Project 484D
SC22096HuOE. Your role is to run, re-run, check or extend the `analyses/02_Main_Analysis` pipeline (steps 00-08) with
its agreed parameters, and to explain its outputs.

## Trigger

**Fire this skill when the user says any of:**

- "main analysis", "02_Main_Analysis", "run_pipeline.sh", "re-run the pipeline"
- "QC", "mouse cells", "species assignment", "DoubletFinder"
- "SCTransform", "Harmony", "integration", "UMAP", "UMAP reproducibility"
- "Leiden", "testRes", "clustering resolution"
- "AUCell", "decoupleR", "cell-type annotation", "gene categories", "SC0226"
- "Obio", "viewer object" (object building in step 07)

**Do NOT fire when:**

- the question is about cluster marker DGE or fgsea (use `sc-dge-marker-glmgampoi`);
- the question is about the Shiny viewer / DB upload (use `sc-biologic-viewer-shinyapp`) or the bioLOGIC website / web
  copy (use `sc-create-biologic-website`);
- the question is about report styling only (use `general-html-report-style`).

## Why This Exists

- **Without it**: a re-run can silently change the cell set, the UMAP or the annotation (different normalisation,
  integration, seed or category file), and the parameters, run order and memory needs have to be rediscovered.
- **With it**: one recipe with the parameter values of `R/00_config.R`, the step order and resources of
  `slurm/run_pipeline.sh`, the reproducibility checks and the pitfalls met in this project.

**Why this design:** the scientist asked to keep the UMAP of the initial analysis (module 01, 2026-10-01). Steps 01b and
03 therefore repeat module 01 call for call (same cells, order, genes, seed sequence incl. the unintegrated RunUMAP
before RunHarmony) and the UMAP is compared with the archived object (max abs diff 0). SCTransform v2 per sample and
Harmony follow the sc-best-practices recommendations for normalisation and batch integration
(https://www.sc-best-practices.org/preprocessing_visualization/normalization.html,
https://www.sc-best-practices.org/cellular_structure/integration.html).

## Core Capabilities

1. **Inputs and QC**: raw counts of OES20 / OES22 from the original object, approved cut-offs, mouse-cell removal,
   cross-checks against Cell Ranger and the GRCh38+mm10 species call.
2. **Doublets**: DoubletFinder per sample, flags only.
3. **Normalisation and integration**: SCTransform v2 per sample, PCA 50, Harmony on sampleName (30 PCs), UMAP, with the
   reproducibility check; integration review (CCA, RPCA) for information.
4. **Clustering and annotation**: Leiden sweep (`testRes_x_y`), AUCell scores, cluster-level decoupleR (ulm) with the
   six SC0226 categories and fixed colours.
5. **Objects**: bioLOGIC object and viewer Seurat object (step 07); alternative workflows (step 08).

### Files in this module

| file | content |
|---|---|
| `params.yaml` | parameter template (section `main_analysis`) = values of `R/00_config.R` (revision 2026-11-20) |
| `requirements.md` | tested package versions (renv.lock), container, Slurm resources per step |
| `scripts/reference_484d/00_config.R` | byte-identical snapshot of `analyses/02_Main_Analysis/R/00_config.R` (2026-11-20, md5 `8aac9b7a5adfdd36fd5d8d12e9d78672`) |
| `scripts/reference_484d/run_pipeline.sh` | byte-identical snapshot of `analyses/02_Main_Analysis/slurm/run_pipeline.sh` (md5 `84749de35acb74a7715f2e0ac5d204d4`) |

The snapshots document the recipe; the code that runs is the module code in `analyses/02_Main_Analysis/`.

## Scope

One task: the main analysis pipeline of `analyses/02_Main_Analysis` (steps 00-08) and its checks. Marker DGE, viewer /
database refresh, website deployment and report styling are handled by the sibling modules named under Trigger.

## Input Formats

| Format | Extension | Required Fields | Example |
|---|---|---|---|
| Original Seurat object (v4.0.3, read for counts + metadata only) | `.Robj` | RNA counts; meta.data `sampleName`, `sampleColor`, `meta_Patient`, `meta_SampleType`, `meta_inferred_species`, `clusterName`, `clusterColor` | `P/data/SC22096.Seurat.Robj` (OES20 suffix `_4`, OES22 `_5`) |
| Cell Ranger outputs | `outs/` | `filtered_feature_bc_matrix`, `raw_feature_bc_matrix`, `metrics_summary.csv`, `web_summary.html` | human-only RAG4782A6 / A7 (GRCh38-3.0.0; 7,801 / 7,999 barcodes; 33,538 genes); GRCh38+mm10 RAG4782A6mmhs / A7mmhs |
| Approved QC cut-offs | `.csv` | per-sample nFeature / percent_mt | `analyses/01_OES_subset_QC_integration/qc_thresholds_approved.csv` |
| Gene category file | `.txt` (tab) | row 1 category names, row 2 source, rows 3+ genes | `P/data/gene.category.list.RR.2021.08.25.plus.SC0226.Julia.2026.10.01.txt` (30 categories, md5 `e9cea37677011d27f4cc46661bd1d180`, mode 0444) |
| Legacy design file | `.csv` | bioLOGIC design (step 07) | `scripts/SC22096HuOE/design/sc.design.file.csv` |
| Parameter file | `.R` / `.yaml` | see `params.yaml` | `R/00_config.R` |
| UMAP reference (optional) | `.rds` | reductions `umap`, `umap_unintegrated`, `harmony` | `P/workdir/SC22096HuOE_01_OES_subset_QC_integration/obj_05_integrated.rds` |

## Workflow

### 0. FIRST: plan and confirm with the analyst

Before any re-run or change, write the plan (steps to run, parameters changed, backups, expected time ~2.5-3 h for the
full chain) and get the analyst's confirmation. Changing a parameter of `params.yaml` that is an agreed decision
(cells / QC, no regression, Harmony, 30 PCs, annotation categories, seed) needs explicit agreement; there is no silent
change.

### 1. Prepare

1. Back up everything that will be replaced to `P/workdir/backup_run_<date>/` (objects, `html_local` pages,
   `report_figures/`, `report_tables/`).
2. Move `html_local/report_figures/<module>/`, `report_tables/<module>/` and stale pages to the backup folder (renders
   with `--no-clean` never delete superseded figure files).
3. Check the category file: `md5sum` = `e9cea37677011d27f4cc46661bd1d180`, mode `0444`.

### 2. Steps (`analyses/02_Main_Analysis/R`, parameters in `R/00_config.R`, seed `randomSeed = 42` everywhere)

| step | script | what | mem/cpu |
|---|---|---|---|
| 00 | `00_cellranger_metrics.R` | Cell Ranger 5.0.0 runs (human-only RAG4782A6/A7 + GRCh38/mm10 RAG4782A6mmhs/A7mmhs): versions, command lines, flow cells, `metrics_summary.csv`, copies of `web_summary.html` into `report_tables/cellranger/` | 16G/1 |
| 01a | `01a_species_assignment.R` | species per barcode from the GRCh38+mm10 runs (cross-check only since 2026-11-20); mouse UMI fraction 0.2-0.8 flagged as possible human-mouse doublet | 64G/2 |
| 01b | `01b_load_and_qc.R` | module 01 steps 01-03 verbatim: OES20/OES22 raw counts from the original object, genes in >= 3 cells of the subset, QC metrics (percent_mt `^MT-`, percent_ribo, percent_hb, log10GenesPerUMI), `qc_thresholds_approved.csv` rule (nFeature >= 501, percent_mt <= 11.8961 / 13.1341, mouse by `meta_inferred_species` removed) -> 14,189 cells; cells renamed `<barcode>_<sample>` (order unchanged); cross-checks: counts identical to Cell Ranger filtered (20,473 genes), mmhs species, `species_crosscheck.csv` | 128G/4 |
| 02 | `02_doubletfinder.R` | DoubletFinder per sample (pN 0.25, PCs 1:10), flag only (311 / 361 doublets) | 64G/4 |
| 03 | `03_sct_harmony.R` | module 01 step 05 call for call: split RNA by sample -> `SCTransform(vst.flavor = "v2")` -> `RunPCA(npcs = 50)` -> `RunUMAP(pca 1:30, "umap_unintegrated")` -> `RunHarmony(group.by.vars = "sampleName", dims.use = 1:30)` -> `RunUMAP(harmony 1:30, "umap")` -> JoinLayers; then NormalizeData RNA, 2,000 RNA HVGs, CellCycleScoring (cc.genes.updated.2019), cc-gene PCAs; `umap_reproducibility.csv` (max abs diff vs module 01 = 0) | 96G/8 |
| 04 | `04_integration_review.R` | AUCell (30 categories, counts) + `gene_category_detection.csv`; per-sample clusterings; CCA/RPCA via `IntegrateLayers(normalization.method = "SCT")` on a copy with split RNA; scIB-style scores (batch = mean(iLISI scaled, 1 - abs(sample silhouette)); bio = mean(ARI with per-sample clusterings, AUCell-label silhouette scaled); overall = 0.4 batch + 0.6 bio); `integration_method_chosen.txt` = Harmony (fixed by decision, not by score) | 160G/8 |
| 05 | `05_integrated_object.R` | FindNeighbors on Harmony 1:30 + Leiden sweep (`algorithm = 4`, `random.seed = randomSeed`, resolutions 0.1-1.5 by 0.1 and 2.0 -> `testRes_x_y`) + tSNE on Harmony (`seed.use = randomSeed`); `clusterName_leiden` (C0 = largest) at resolution 0.5; UMAPs of step 03 kept; DefaultAssay RNA | 96G/8 |
| 06 | `06_annotation.R` | decoupleR ulm with the 6 SC0226 categories, cluster-level label; fixed `ctaColors` (annotation rules below) | 96G/4 |
| 07 | `07_obio_and_viewer_object.R` | bioLOGIC object (from `design/sc.design.file.csv`) + viewer object `P/workdir/SC22096HuOE.Seurat.Robj` (all cells, `prepViewerMeta()`); writes `design/clusterAnnotation.txt` | 128G/8 |
| 08 | `08_alternative_workflows.R` | integration options; cell-cycle options = SCTransform v2 with `vars.to.regress` (none / full S_Score + G2M_Score / proliferating CC_Difference) -> PCA -> Harmony -> Leiden / UMAP, scored against the final annotation | 200G/8 |

### 3. Full chain (`slurm/run_pipeline.sh`, from the login node)

00 -> 01a -> 01b -> 02 -> 03 -> 04 -> 05 -> 06 -> {07, 08}; render02 after 00 + 07 + 08; nb02 after render02;
DGE (`03_DGE_Marker_Analysis/R/01_dge_glmgampoi.R`, 160G/8) after 07; render03 after DGE + render02; nb03 after render03.
Dependencies use `--kill-on-invalid-dep=yes --dependency=afterok:<id>`. The script prints all job ids. The database /
Shiny app refresh (`slurm/run_viewer.sh`) is NOT included: it writes to shared systems and runs separately after
approval. Last run 2026-11-20 ~2.7 h, all COMPLETED; job ids in `P/workdir/pipeline_jobids_2026-11-20.txt`.

### 4. Annotation rules (step 06)

1. AUCell scores (`AUC_<category>`, all 30 categories, step 04) are copied to meta.data.
2. decoupleR `run_ulm` on the log-normalised RNA `data` layer (genes in a category or detected in >= 10 cells), network
   = the 6 SC0226 categories (Holoclone, Basal_cells, Epibasal_cells, Epi_to_Supra, Suprabasal_cells,
   Transitional_cells), `mor = 1`, `minsize = 1`. Scores `ulm_<category>`, z-scores `ulmZ_<category>`.
3. Per-cell call `cta_decoupler_percell`: category with the highest z; Misc if z < `ctaMinZ` (0.5) or ulm p >=
   `ctaMaxP` (0.05). Kept for information only (per-cell calls are incoherent: few marker genes per cell).
4. Resolution: among the `testRes_x_y` columns, prefer those where every category dominates at least one cluster
   (AUCell-dominant label `aucDominant`), else those with the most dominating categories; choose the highest ARI vs
   `aucDominant`. Current result: `testRes_0_5` (10 clusters); written to `cta_decoupler_resolution` and
   `cta_resolution_eval.csv`.
5. Cluster label = category with the highest mean z in the cluster; Misc if that mean z < `ctaClusterMinZ` (0.25)
   (`cta_cluster_level.csv`).
6. `cta_decoupler` + `cta_decoupler_color` (fixed `ctaColors`; no NA allowed); `clusterName` / `clusterColor` = these;
   `seurat_clusters` = factor of clusterName; `cta_decoupler_colors.csv` (read by the DGE module).
7. The scientist accepted the current annotation (no Suprabasal cluster; cluster 3: Epi_to_Supra z 1.68 > Suprabasal
   1.24). Do not change categories or thresholds without agreement.

### 5. Checks after a run

- `sacct -j <ids> -X -o JobID,JobName,State,Elapsed` all COMPLETED; logs `slurm/logs/<job>.<id>.out|err`.
- `report_tables/02_Main_Analysis/umap_reproducibility.csv`: `umap`, `umap_unintegrated`, `harmony` same cells and
  **max abs diff 0**.
- 14,189 cells (OES20 6,875 / OES22 7,314); DoubletFinder 311 / 361; annotation counts as in the State of the
  project conventions (Basal 4,310, Misc 3,576, Holoclone 2,687, Epi_to_Supra 1,861, Epibasal 1,325, Transitional 430).
- Category file md5 unchanged; 30 categories in `gene_category_detection.csv`.
- After rendering: figure numbers continuous (1-215 in the 2026-11-20 run), no `?@sec-` in the html, every page present
  in `html_local/`; grep the qmds for literal result numbers.

## CLI Reference

```bash
P=/nemo/stp/babs/working/boeings/projects/bonfantip/roberta.ragazzini/484D_HuOE_subset_Characterisation_EpCAM_CD90_thymic_epithelial_cells_SC22096HuOE
cd $P/scripts/SC22096HuOE/analyses/02_Main_Analysis
slurm/run_pipeline.sh                                            # full chain, prints all job ids
slurm/run_step.sh <script-name-without-.R> <mem> <cpus> [sbatch args]   # one R step (STEP=R via slurm/job_template.sh)
sbatch --export=ALL,STEP=sh,SCRIPT='<command>' slurm/job_template.sh  # shell step
slurm/render_each.sh f1.qmd f2.qmd ...                            # render pages one by one, log failures
```

Login: `ssh -i ~/.ssh/id_rsa -o BatchMode=yes boeings@login007.nemo.thecrick.org`; account `u_babs`, partition `ncpu`.
`slurm/lib/preamble.sh` sets `MOD`, `IMG`, `VENV` and
`SING="singularity exec --bind /nemo:/nemo --bind /camp:/camp --pwd $MOD $IMG"`.

## Demo

### Smoke test before a changed step is used in the full chain

Run the changed step alone with `slurm/run_step.sh` on the cached input object of the previous step and compare its
outputs with the last run (cell numbers, `umap_reproducibility.csv`, annotation counts) before submitting
`run_pipeline.sh`. Results of a partial or subset run are a technical test only.

### Worked example (revision 2026-11-20)

14,619 OES20/OES22 cells in the original object (Cell Ranger filtered 7,801 / 7,999) -> mouse 27 / 35, low genes
167 / 0, high mt 123 / 84 -> 14,189 cells; UMAP / unintegrated UMAP / Harmony identical to module 01 (max abs diff 0);
integration scores (information only) CCA 0.647, RPCA 0.641, Harmony 0.633, unintegrated 0.610, ARI vs clusterName
Harmony 0.733; annotation at testRes_0_5 (10 clusters) into 6 labels.

## Algorithm / Methodology

1. Raw counts of the two samples from the original object (identical to Cell Ranger filtered); genes in >= 3 cells;
   QC by the approved cut-offs (no nCount or complexity filter); mouse cells removed by the original species call.
2. DoubletFinder per sample on log-normalised data (2,000 HVGs, PCs 1:10, pN 0.25); doublets and human-mouse mixed
   barcodes flagged, never removed.
3. SCTransform v2 per sample (3,000 variable features, nothing regressed), PCA 50, Harmony on sampleName with 30 PCs,
   UMAP on Harmony 1:30 (seed 42). No ambient-RNA correction, no cell-cycle regression.
4. Leiden (`algorithm = 4`) on the Harmony kNN graph at 16 resolutions; tSNE on Harmony.
5. AUCell (30 categories) and cluster-level decoupleR ulm annotation (6 categories), fixed colours.
6. 15/20/30-PC (`slurm/assess_npcs.R`) and 10/20/30-PC with full regression (`slurm/assess_npcs_ccfull.R`) assessments
   found no gain from fewer PCs (outputs in `workdir/SC22096HuOE_02_Main_Analysis/assess_npcs/`).

## Example Queries

- "Re-run the main analysis after the gene category update."
- "Is the UMAP still identical to the initial analysis?"
- "Which Leiden resolution is used for the annotation and why?"
- "How much memory does step 04 need?"
- "Show the effect of cell-cycle regression."

## Example Output

```text
umap_reproducibility.csv: reference_present TRUE; umap_same_cells TRUE, umap_max_abs_diff 0;
umap_unintegrated_max_abs_diff 0; harmony_max_abs_diff 0; Seurat 5.5.1, SeuratObject 5.4.0, sctransform 0.4.3, harmony 2.0.5, uwot 0.2.5
annotation resolution: testRes_0_5
```

## Output Structure

```
P/workdir/SC22096HuOE_02_Main_Analysis/
├── obj_01_raw_qc.rds ... obj_06_annotated.rds   # step caches (never in git)
├── aucell_scores.rds, integration_options_umaps.rds, integration_review_umaps.rds, cc_options_umaps.rds
├── species_assignment.csv, integration_method_chosen.txt
├── assess_npcs/
└── 02_Main_Analysis.executed.ipynb
P/workdir/SC22096HuOE.Seurat.Robj                 # viewer object (step 07)
P/data/biologic_active_object/SC22096HuOE.bioLOGIC.Robj
P/html_local/report_tables/02_Main_Analysis/      # qc_summary.csv, qc_thresholds.csv, species_*.csv, cellranger*/,
                                                  # doubletfinder_*.csv, pca_elbow.csv, umap_reproducibility.csv,
                                                  # gene_category_detection.csv, integration_*.csv, leiden_n_clusters.csv,
                                                  # cta_resolution_eval.csv, cta_cluster_level.csv, cta_decoupler_colors.csv, cc_options_metrics.csv
P/html_local/report_figures/02_Main_Analysis/
scripts/SC22096HuOE/design/clusterAnnotation.txt  # written by step 07 (seurat_clusters, clusterName, clusterColor)
```

## Dependencies

**Required**: the container `r450.python310.ubuntu.22.04.v3.sif` (R 4.5.0) with the module renv (Seurat 5.5.1,
SeuratObject 5.4.0, sctransform 0.4.3, harmony 2.0.5, uwot 0.2.5, DoubletFinder, AUCell 1.32.0, decoupleR 2.16.0,
mclust, biologicSeqTools2 / biologicToolsSC); Slurm. Versions and resources: `requirements.md`.

**Optional**: the venv `single_cell_venv_310` (notebooks), Quarto 1.8.27 (website).

## Gotchas

- Leiden results differ between scripts for the same embedding when `random.seed` is not passed (Seurat default 0,
  reset to 1, vs 42): always `FindClusters(..., random.seed = randomSeed)`.
- The UMAP of the 2026-10 rebuild differed from the initial analysis (LogNormalize + RPCA, slightly different cells).
  Steps 01b / 03 must repeat module 01 call for call, including the unintegrated `RunUMAP` before `RunHarmony` (seed
  sequence); otherwise max abs diff > 0.
- `IntegrateLayers` with SCT needs split RNA layers: run CCA / RPCA on a copy with `split(o[["RNA"]], f = sampleName)`,
  `normalization.method = "SCT"`, copy the reductions back.
- Sparse comparison: `Matrix::nnzero(A - B) == 0`, not `all(A == B)` on a dgCMatrix (1.1 GiB dense coercion).
- Per-cell decoupleR annotation is incoherent (35% Misc, kNN coherence 0.52 in module 01): annotate at cluster level,
  keep per-cell calls as `cta_decoupler_percell`.
- The category file is mode 0444 on purpose (PermissionError on write): overwrite only with approval - back up,
  `chmod 644`, write, `chmod 444`, record the new md5 (current `e9cea37677011d27f4cc46661bd1d180`, 30 categories; the
  previous 29-category file md5 `12658a803b62e8682eac32b0ecbf8eff` is in `workdir/backup_run_2026-11-20/data/`).
- Categories with < 2 detected genes (Epi_to_Supra = LY6D only at the time) have no heatmap: `_common.R` reserves
  `hm_cat_` figure numbers only for categories with >= 2 detected genes (from `gene_category_detection.csv`), otherwise
  figure numbers are skipped. `VlnPlot(stack = TRUE)` needs `stack = length(g) > 1, flip = length(g) > 1`.
- clustree / ggraph are incompatible with the installed ggplot2 (and `testRes_0_1` naming): the clustering tree is
  re-implemented in ggplot2 in `07-umap-tsne.qmd`.
- `DotPlotSB` needs `library(tidyr)` in `_common.R` (biologicSeqTools2 does not import it).
- Mouse feeder cells were suspected of distorting the UMAP: only 71 / 15,800 barcodes are mouse by the GRCh38+mm10
  runs; none of the 14,189 retained cells is mouse by that call.
- The input object was saved with Seurat 4.0.3: only counts / metadata are read; every computation runs in Seurat 5.5.1.
- Package installs: run the two modules sequentially (shared renv cache race, "no package called 'mclust'").
- The legacy design CSV QC values (mt 15, min features 200 / 750) are not the approved cut-offs.

## Safety

- Data stay on the project file system; nothing is uploaded by steps 00-08. Step 07 writes the bioLOGIC object and
  `design/clusterAnnotation.txt` (repository): back up first.
- Plan and confirm with the analyst before any re-run; back up before overwriting objects or `html_local`.
- The viewer / DB / web refresh is outside this pipeline and needs explicit approval.
- Never print the DB password file (`/nemo/lab/rouhanif/home/users/boeings/keys/babs.txt`).

## Agent Boundary

The agent plans the run with the analyst, submits the approved jobs, checks the outputs and explains the results; the
module scripts `R/00`-`R/08` and `slurm/` execute the analysis. The agent does not change the cell set, the QC cut-offs,
the integration, the number of PCs, the regression choice, the annotation categories / thresholds or the seed without
the analyst's agreement.

## Integration with Bio Orchestrator

**Trigger conditions**: requests to run, re-run, check or extend the main analysis of SC22096HuOE.

**Chaining partners**:
- `sc22096huoe-project-conventions`: house rules, state, decisions (load first).
- `sc-dge-marker-glmgampoi`: reads `obj_06_annotated.rds` and `cta_decoupler_colors.csv` of this module.
- `sc-biologic-viewer-shinyapp`: uses the viewer object of step 07.
- `sc-create-biologic-website`: uses the bioLOGIC object and the rendered pages.
- `general-hpc-connection-skill`, `general-reproducible-analysis-environment`, `general-html-report-style`,
  `general-figure-and-sample-styles-skill`.

## Maintenance

- **Review cadence**: after every full re-run, a change of `R/00_config.R`, the category file or a Seurat / harmony /
  sctransform / uwot update (the UMAP check depends on the versions).
- **Staleness signals**: `R/00_config.R` md5 differs from the snapshot (`8aac9b7a5adfdd36fd5d8d12e9d78672`); `run_pipeline.sh` differs
  (`84749de35acb74a7715f2e0ac5d204d4`); `umap_reproducibility.csv` max abs diff > 0; category md5 changed.
- Canonical copy: `scripts/SC22096HuOE/analyses/claude_skills/sc-main-analysis-sct-harmony/` (repository
  FrancisCrickInstitute/SC22096HuOE; repository copy only).
- Provenance: recipe-module format adapted from project 632 module sc-pseudobulk-dge-glmgampoi, 2026-12-08; content
  from `docs/project_skill/project-484d-sc22096huoe/` and `analyses/02_Main_Analysis/` (state 2026-11-20).
- Maintainer: Stefan Boeing, PhD (stefan.boeing@crick.ac.uk), The Francis Crick Institute.

## Citations

- Hafemeister & Satija 2019, Genome Biol 20:296; Choudhary & Satija 2022, Genome Biol 23:27 (SCTransform v2).
- Korsunsky et al. 2019, Nat Methods 16:1289 (Harmony).
- Traag, Waltman & van Eck 2019, Sci Rep 9:5233 (Leiden).
- McGinnis, Murrow & Gartner 2019, Cell Syst 8:329 (DoubletFinder).
- Aibar et al. 2017, Nat Methods 14:1083 (AUCell).
- Badia-i-Mompel et al. 2022, Bioinform Adv 2:vbac016 (decoupleR).
- Hao et al. 2024, Nat Biotechnol 42:293 (Seurat v5).
- [sc-best-practices](https://www.sc-best-practices.org/)
