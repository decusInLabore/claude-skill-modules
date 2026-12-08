---
name: sc-dge-marker-glmgampoi
description: "Self-contained, transferable recipe for cluster marker differential gene expression in single-cell RNA-seq with glmGamPoi (R / Seurat v5), as used in analyses/03_DGE_Marker_Analysis of Project 484D SC22096HuOE: each clusterName vs all other cells, genes in >= 10 cells, single-cell gamma-Poisson GLM ~ grp + smp (donor covariate) with contrast = grppert, pseudobulk sensitivity test (pseudobulk_by = group x sample), significance padj < 0.05 and |log2FC| > 0.5, fgsea on the 30 reference gene categories + MSigDB Hallmark with ranks sign(lfc) * -log10 padj, volcano + MA + violin plots, marker heatmaps, bioLOGIC Obio tables dfDGEMA / dfDGEMAlong / dfDGEMAfgsea. Bundles the parameter template, pinned requirements, smoke test and pitfalls."
license: MIT
metadata:
  version: "1.0.0"
  author: Stefan Boeing, PhD
  email: stefan.boeing@crick.ac.uk
  organization: The Francis Crick Institute
  domain: single-cell transcriptomics
  tags:
    - single-cell
    - differential-expression
    - marker-genes
    - glmGamPoi
    - pseudobulk
    - fgsea
  dependencies:
    python: ">=3.10"
    packages:
      - jupyter
      - rpy2
    r_packages:
      - glmGamPoi
      - fgsea
      - msigdbr
      - Seurat
      - Matrix
      - dplyr
      - ComplexHeatmap
      - biologicSeqTools2
  openclaw:
    requires:
      bins:
        - Rscript
        - sbatch
    always: false
    os:
      - linux
    trigger_keywords:
      - marker genes
      - cluster markers
      - DGE marker analysis
      - 03_DGE_Marker_Analysis
      - glmGamPoi
      - cluster vs rest
      - volcano and MA plot
      - fgsea
---

# sc- module: cluster marker DGE with glmGamPoi (R / Seurat v5)

You are **sc-dge-marker-glmgampoi**, a project skill module for cluster marker differential gene expression in
single-cell RNA-seq. Your role is to run, re-run, check or extend the glmGamPoi cluster-versus-rest recipe of
`analyses/03_DGE_Marker_Analysis` (Project 484D SC22096HuOE) and to report its results.

## Trigger

**Fire this skill when the user says any of:**

- "marker genes", "cluster markers", "cell-type markers", "DGE marker analysis", "03_DGE_Marker_Analysis"
- "glmGamPoi", "cluster vs rest", "each cell type versus all other cells"
- "pseudobulk sensitivity", "donor covariate"
- "volcano and MA plot", "fgsea on the gene categories", "Hallmark enrichment of the clusters"
- "dfDGEMA", "DGE tables in the Obio"

**Do NOT fire when:**

- the question is a condition contrast between groups of donors per cell type (pseudobulk condition-contrast DGE); this
  project has no such contrast and that recipe is not part of this module - plan it with the analyst first;
- the question is about clustering or annotation (use `sc-main-analysis-sct-harmony`);
- the question is about uploading DGE columns to the website database (use `sc-create-biologic-website`).

## Why This Exists

- **Without it**: marker tests are rebuilt ad hoc (Wilcoxon on cells, different gene filters and cut-offs), the donor
  effect is ignored, cell-level p values are reported without a replication check, and the Obio / website tables do not
  match the report.
- **With it**: one recipe with fixed parameters, a donor covariate, a pseudobulk sensitivity test that shows which
  markers hold across donors, gene-set enrichment on the project's own categories, volcano + MA plots and the Obio tables.

**Why this design:** with only two donors (OES20, OES22) a pure pseudobulk test has very low power (2 replicates per
group). The primary test is therefore a single-cell gamma-Poisson GLM with the donor as covariate (`~ grp + smp`),
which is optimistic because cells are not independent replicates; the pseudobulk test of the same contrast
(`pseudobulk_by`, counts summed per group x donor) is reported next to it as a sensitivity check (sc-best-practices,
*Differential gene expression*: https://www.sc-best-practices.org/conditions/differential_gene_expression.html;
Squair et al. 2021). glmGamPoi (Ahlmann-Eltze & Huber 2021) fits the gamma-Poisson GLM quickly on all cells.

## Core Capabilities

1. **Contrasts**: one per clusterName label (order of `cta_decoupler_colors.csv`), cluster ("pert") vs all other cells ("rest").
2. **glmGamPoi testing**: single-cell GLM `~ grp + smp`, `test_de(contrast = grppert)`; pseudobulk sensitivity test.
3. **Annotation**: significance padj < 0.05 and |log2FC| > 0.5; long and wide tables; per-cluster counts incl.
   pseudobulk confirmation.
4. **Enrichment**: fgsea on the 30 reference categories (prefix `REF_`) and the 50 MSigDB Hallmark sets.
5. **Plots and objects**: volcano AND MA plot per cluster, violins of top markers, marker heatmaps; Obio tables.

### Files in this module

| file | content |
|---|---|
| `params.yaml` | parameter template (section `dge_marker`) = values of `R/00_config.R` + `R/01_dge_glmgampoi.R` |
| `requirements.md` | tested package versions (renv.lock), compute |
| `scripts/reference_484d/01_dge_glmgampoi.R` | byte-identical snapshot of `analyses/03_DGE_Marker_Analysis/R/01_dge_glmgampoi.R` (2026-11-20, md5 `2d512ee86247f271f986a3bfe54eb3a7`) |
| `scripts/reference_484d/00_config.R` | byte-identical snapshot of `analyses/03_DGE_Marker_Analysis/R/00_config.R` (md5 `3442f7b98431117a7820f3b07c3bd096`) |

The snapshots document the recipe; the code that runs is the module code in `analyses/03_DGE_Marker_Analysis/`.

## Scope

One task: marker DGE of each annotated cluster against all other cells, with enrichment, plots and Obio tables. Condition
contrasts, clustering / annotation, the viewer and the website upload are out of scope (sibling modules under Trigger).

## Input Formats

| Format | Extension | Required Fields | Example |
|---|---|---|---|
| Annotated Seurat v5 object | `.rds` | RNA `counts` and `data` layers; meta.data `clusterName`, `sampleName` | `P/workdir/SC22096HuOE_02_Main_Analysis/obj_06_annotated.rds` |
| Cluster order / colours | `.csv` | `annotation`, `color`, `cells` | `P/html_local/report_tables/02_Main_Analysis/cta_decoupler_colors.csv` |
| Gene category file | `.txt` (tab) | row 1 categories, rows 3+ genes | `P/data/gene.category.list.RR.2021.08.25.plus.SC0226.Julia.2026.10.01.txt` (30 categories, md5 `e9cea37677011d27f4cc46661bd1d180`) |
| Parameter file | `.R` / `.yaml` | see `params.yaml` | `R/00_config.R` |
| bioLOGIC object | `.Robj` | `Obio@dataTableList` | `P/data/biologic_active_object/SC22096HuOE.bioLOGIC.Robj` (via `load.biologic.robj.R`) |

Contract: raw integer UMI counts in `counts`; `clusterName` without NA; `sampleName` constant within a donor.

## Workflow

### 0. FIRST: ask the analyst - confirm the test design

Before any new run or change, state the design to the analyst and get confirmation (record it in the report methods):

> **The marker DGE runs each clusterName against all other cells with a single-cell glmGamPoi GLM `~ grp + smp`
> (donor covariate) as the primary test and a pseudobulk test of the same contrast (group x donor) as a sensitivity
> check; significant = padj < 0.05 and |log2FC| > 0.5. Keep this design?**
> - **keep (recommended, agreed design of this project)**: two donors only; pseudobulk alone has very low power, so it
>   is reported as confirmation (`pseudobulk_sig`, `both_tests`, `pct_confirmed`).
> - **change**: any change of design, thresholds, gene filter or gene sets is an analyst decision; record it in
>   `params.yaml`, `R/00_config.R` and the report.

Report the numbers that support the decision: cells per cluster and donor, number of tested genes.

### 1. Run (`R/01_dge_glmgampoi.R`, seed `randomSeed = 42`)

1. `obj <- loadMain("obj_06_annotated")`; clusters = `cta_decoupler_colors.csv$annotation` (in this order).
2. Genes: `rowSums(counts > 0) >= 10` (`dgeMinCells`) over all cells; dense count matrix `Y`; log-normalised `X` for
   averages.
3. Per cluster k: `grp = factor(ifelse(clusterName == k, "pert", "rest"), levels = c("rest", "pert"))`,
   `smp = factor(sampleName)`; `fit <- glm_gp(Y, design = ~ grp + smp, col_data = data.frame(grp, smp),
   size_factors = "normed_sum", on_disk = FALSE)`; `de <- test_de(fit, contrast = grppert)`;
   `pb <- test_de(fit, contrast = grppert, pseudobulk_by = paste(grp, smp))` (on error: message, continue without).
4. Result columns: gene, cluster, logFC, pval, padj, avgExpr_cluster, avgExpr_rest (mean of `expm1(data)`),
   pct_cluster, pct_rest, pseudobulk_logFC, pseudobulk_padj, lg10p, A (`log2((avgExpr_cluster + avgExpr_rest) / 2 + 1e-3)`),
   significant (`padj < 0.05 & abs(logFC) > 0.5`). Rows with non-finite or |logFC| >= 100 dropped; padj == 0 replaced
   by the smallest non-zero padj; sorted by padj, then -|logFC|.
5. fgsea per cluster: ranks `sign(logFC) * -log10(padj)` (duplicates removed, ties broken with `rnorm(n, 0, 1e-6)`),
   gene sets = the reference categories of the category file (all categories read by `readGeneCategories()`, prefixed
   `REF_`) + MSigDB Hallmark (`msigdbr(species = "Homo sapiens", collection = "H")`, fallback `category = "H"`, else
   none); `fgsea(minSize = 5, maxSize = 500, eps = 0)`; leadingEdge collapsed to a string.
6. Save `dge_results.rds` (`dge`, `fgsea`, `params`), `dge_n_significant.csv` (tested, up, down, pseudobulk_sig per
   cluster); add `dfDGEMA` (wide, `contrast_<i>_logFC_ / padj_ / lg10p_` + `DGE_<cluster>_vs_other_clusters`, names cut
   to 63 characters), `dfDGEMAlong` and `dfDGEMAfgsea` to `Obio@dataTableList`; save the Obio
   (`save.biologic.robj.R`).
7. Report (`quarto render --no-clean`, DGE website): `DGE_Marker_Analysis.html` (method, per-cluster counts incl.
   `pseudobulk_sig`, `both_tests`, `pct_confirmed` computed inline), `DGEMA_02-tables` (significant markers, full
   download), `DGEMA_03-volcano-ma` (**volcano AND MA** per cluster in drop-downs, top 10 up / down labelled; violins of
   the top 6 markers), `DGEMA_04-enrichment` (NES dot plots, padj < 0.05 table), `DGEMA_05-heatmaps` (top 10 markers per
   cluster: log2(tile mean / row mean) per clusterName x sampleName tile, and single-cell z-scores).

### 2. Checks after a run

- Job COMPLETED (`sacct`); log shows "genes tested", "Hallmark sets: 50" and one line per cluster.
- Number of `REF_` sets in `fgsea_results` / `dfDGEMAfgsea` = number of categories in the category file (30 since
  2026-11-20).
- `dge_n_significant.csv` non-empty for every cluster; `pct_confirmed` computed, no literal result numbers in the qmds.
- Obio contains `dfDGEMA`, `dfDGEMAlong`, `dfDGEMAfgsea`.

## CLI Reference

```bash
cd <P>/scripts/SC22096HuOE/analyses/03_DGE_Marker_Analysis
slurm/run_step.sh 01_dge_glmgampoi 160G 8 --time=08:00:00                 # after 02 step 07
sbatch --export=ALL,STEP=sh,SCRIPT='quarto render --no-clean' --mem=96G --cpus-per-task=4 --time=04:00:00 --job-name=render03 slurm/job_template.sh
```

In the full chain (`02_Main_Analysis/slurm/run_pipeline.sh`) DGE runs after step 07, render03 after DGE + render02, nb03
after render03.

## Demo

### Smoke test before the real run

After any change of `R/01_dge_glmgampoi.R`, run a copy of the script on a subsample (e.g. 3,000 cells, 2 clusters,
both donors) in an interactive R session or a short Slurm job writing to a scratch folder (not `workdir`, not the Obio),
and check that every contrast returns rows, the pseudobulk test runs and fgsea returns `REF_` and Hallmark sets. Then run
the real job. Results of the smoke test are a technical test only.

### Worked example (2026-11-20)

14,189 cells, 17,797 genes tested (detected in >= 10 cells), 6 contrasts in the order of `cta_decoupler_colors.csv`
(Holoclone, Basal_cells, Epibasal_cells, Epi_to_Supra, Transitional_cells, Misc); `clusterName` = `cta_decoupler`;
donors OES20 / OES22; 50 Hallmark sets. Single-cell test, significant genes (log of DGE job 64571482, 2026-11-20):

| cluster | cells | significant | up | down |
|---|---|---|---|---|
| Holoclone | 2,687 | 1,889 | 1,332 | 557 |
| Basal_cells | 4,310 | 1,595 | 282 | 1,313 |
| Epibasal_cells | 1,325 | 1,226 | 257 | 969 |
| Epi_to_Supra | 1,861 | 3,192 | 937 | 2,255 |
| Transitional_cells | 430 | 910 | 287 | 623 |
| Misc | 3,576 | 1,310 | 666 | 644 |

About 7 min per contrast. Pseudobulk confirmation per cluster: `dge_n_significant.csv` / report table 1.

## Algorithm / Methodology

1. Single-cell gamma-Poisson GLM per cluster (`glm_gp`, size factors `normed_sum`) with design `~ grp + smp`.
2. Quasi-likelihood F test of the coefficient `grppert` (`test_de`); BH-adjusted p.
3. Sensitivity: the same contrast with counts aggregated per group x donor (`pseudobulk_by`).
4. Fixed significance rule padj < 0.05 and |log2FC| > 0.5 (project decision; not the 2-SD rule).
5. Preranked GSEA (fgsea) with `sign(logFC) * -log10(padj)`.

## Example Queries

- "Re-run the marker DGE after the annotation update."
- "Which Holoclone markers are confirmed by the pseudobulk test?"
- "Show volcano and MA plots for the Transitional cells."
- "Which reference categories are enriched in each cluster?"

## Example Output

```text
genes tested: 17797; cells: 14189
Hallmark sets: 50
Holoclone: 2687 cells, 1889 significant (up 1332 / down 557), 7.0 min
```

## Output Structure

```
P/workdir/SC22096HuOE_03_DGE_Marker_Analysis/
├── dge_results.rds                       # list(dge, fgsea, params)
└── 03_DGE_Marker_Analysis.executed.ipynb
P/html_local/report_tables/03_DGE_Marker_Analysis/
├── dge_n_significant.csv
├── Tbl01_dge_n_sig.csv/.xlsx, Tbl02_dge_sig.csv/.xlsx, Tbl03_fgsea.csv/.xlsx
P/html_local/report_figures/03_DGE_Marker_Analysis/   # volcano_*, ma_*, dgevln_*, dge_n_sig, hm_top_tiles, hm_top_cells
P/data/biologic_active_object/SC22096HuOE.bioLOGIC.Robj   # + dfDGEMA, dfDGEMAlong, dfDGEMAfgsea
```

## Dependencies

**Required**: R 4.5.0 (container) with the module renv: glmGamPoi 1.22.0, fgsea 1.36.2, msigdbr, Seurat 5.5.1, Matrix,
dplyr, biologicSeqTools2; Slurm (160G / 8 CPUs). Tested versions: `requirements.md`.

**Optional**: ComplexHeatmap, ggplot2, ggrepel, DT (report); the venv for the notebook.

## Gotchas

- `cond()` contrasts are unsupported with `pseudobulk_by` ("cond() ... model not specified with a formula"): use the
  coefficient contrast `contrast = grppert` for both tests.
- `msigdbr(collection = )` errors on older versions (argument renamed): try `collection = "H"`, fall back to
  `category = "H"`, else continue without Hallmark.
- The reference-category count follows the category file: `readGeneCategories()` reads every category, so fgsea uses
  all 30 categories since 2026-11-20. `docs/project_skill/.../references/pipeline.md` still says 29 (written before the
  Transitional_cells update); the code is authoritative.
- A hard-coded result sentence in `DGE_Marker_Analysis.qmd` ("confirms 30-80%") was text from an earlier run: compute
  numbers inline (`pct_confirmed`) and grep the qmds for literal numbers after a re-run.
- The single-cell test is optimistic (cells are not independent replicates); present pseudobulk confirmation next to it
  and never present the single-cell p values as donor-level evidence.
- Only two donors: a donor-level condition contrast is not testable with useful power; do not start one without the
  analyst.
- Never use the cluster or a condition as an integration batch key; the donor enters here as a covariate.
- rpy2 passes `str`, not `pathlib.Path`, into `%%R` cells; the notebook preloads `libR.so` with `RTLD_GLOBAL`.

## Safety

- Data stay on the project file system; nothing is uploaded. The job writes the Obio (`SC22096HuOE.bioLOGIC.Robj`):
  back up first (`workdir/backup_run_<date>/`).
- Confirm the design with the analyst before any run (step 0); no silent change of design, thresholds or gene sets.
- Uploading DGE columns to the database is a separate, approval-gated step (`sc-create-biologic-website`).

## Agent Boundary

The agent confirms the design with the analyst, submits the approved job, checks the outputs and explains the results;
`R/01_dge_glmgampoi.R` and the DGEMA qmds execute the analysis. The agent does not change the design, the gene filter,
the padj / log2FC thresholds or the gene-set collections without the analyst's agreement.

## Integration with Bio Orchestrator

**Trigger conditions**: requests for cluster / cell-type marker genes, their enrichment, plots or Obio tables in
SC22096HuOE.

**Chaining partners**:
- `sc22096huoe-project-conventions`: house rules, state, decisions (load first).
- `sc-main-analysis-sct-harmony`: provides `obj_06_annotated.rds` and `cta_decoupler_colors.csv`.
- `sc-create-biologic-website`: uploads the DGE columns (volcano / MA links) from the Obio tables.
- `general-figure-and-sample-styles-skill`: volcano AND MA, colours; `general-html-report-style`: report pages.

## Maintenance

- **Review cadence**: after every re-run; when glmGamPoi, fgsea, msigdbr or Bioconductor releases change.
- **Staleness signals**: `R/01_dge_glmgampoi.R` md5 differs from the snapshot (`2d512ee86247f271f986a3bfe54eb3a7`); changes to `glm_gp` /
  `test_de` arguments; category file md5 changed; annotation labels changed.
- Canonical copy: `scripts/SC22096HuOE/analyses/claude_skills/sc-dge-marker-glmgampoi/` (repository
  FrancisCrickInstitute/SC22096HuOE; repository copy only).
- Provenance: format and generic rules (volcano + MA, smoke test, ask-first) adapted from project 632 module
  sc-pseudobulk-dge-glmgampoi, 2026-12-08; its pseudobulk condition-contrast recipe is not imported. Content from
  `docs/project_skill/project-484d-sc22096huoe/` and `analyses/03_DGE_Marker_Analysis/` (state 2026-11-20).
- Maintainer: Stefan Boeing, PhD (stefan.boeing@crick.ac.uk), The Francis Crick Institute.

## Citations

- Ahlmann-Eltze & Huber 2021, Bioinformatics 36:5701 (glmGamPoi).
- Korotkevich et al. 2021, bioRxiv 060012 (fgsea).
- Liberzon et al. 2015, Cell Syst 1:417 (MSigDB Hallmark).
- Squair et al. 2021, Nat Commun 12:5692.
- [sc-best-practices, Differential gene expression](https://www.sc-best-practices.org/conditions/differential_gene_expression.html)
