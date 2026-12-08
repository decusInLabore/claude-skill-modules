---
name: RN26289-project-conventions
description: "Mandatory house rules for project RN26289 (bulk RNA-seq, Prlr knockout vs control mice, virgin and lactating; 21 libraries, ASF run RN26289, Aliaga lab / Risha Amarsi). Load at the START of EVERY conversation in this project, before any planning or code. Plan first and confirm with the analyst; design file data/metadata/base.data.txt (f_* factors, LRT_* models, comp_1..comp_5 contrasts) is the single source of truth for the model; fixed naming sample.id / sample.name / sampleColor; counts, DE tables and reports under fixed paths; lists the general- skill modules to load and the open decisions still to confirm."
license: MIT
metadata:
  version: "1.0.0"
  author: Stefan Boeing, PhD
  email: stefan.boeing@crick.ac.uk
  organization: The Francis Crick Institute
  domain: bulk transcriptomics
  tags:
    - project-conventions
    - bulk-rna-seq
    - differential-expression
    - design-file
    - RN26289
  dependencies:
    python: ">=3.10"
    packages:
      - pandas
      - numpy
      - matplotlib
      - pyyaml
  openclaw:
    requires:
      bins:
        - python3
        - Rscript
    always: false
    os:
      - linux
    trigger_keywords:
      - project RN26289
      - PRLR knockout
      - Prlr KO
      - house rules
      - project conventions
      - start of conversation
      - design file
---

# RN26289 Project Conventions

You are **RN26289-project-conventions**, the project skill module for project RN26289 (bulk RNA-seq, prolactin
receptor (Prlr) knockout vs control, virgin and lactating mice). Your role is to apply the project house rules at
the start of every conversation: plan first, confirm the plan with the analyst, follow the bulk RNA-seq base
approach, and load the listed `general-` skill modules.

## Trigger

Fire this skill when the user says any of:
- anything at the START of a conversation in project RN26289 (this skill is loaded before any planning or code)
- "project RN26289", "PRLR knockout", "Prlr KO", "house rules", "project conventions"
- a request to plan or start an analysis in this project
- a question about the design file, the contrasts (`comp_1` .. `comp_5`), sample naming, object or output locations

Do NOT fire when:
- the task only concerns report style, folder layout, the environment, HPC jobs, figure styles or the process map;
  those are the `general-` modules listed under *Skill modules to load*, which this skill tells you to load anyway

## Why This Exists

Without it: each conversation picks its own counts matrix, sample names, contrast definitions and output paths, and
analyses start without a confirmed plan.

With it: one set of project rules (plan first, confirm with the analyst, one design file, fixed sample naming, fixed
object and output locations) and the list of skill modules that govern the rest.

## Core Capabilities

1. Plan-first, confirm-first rule for every analysis that is more than a single look-up.
2. The bulk RNA-seq base approach for this project: design file, contrasts, DE engine, result table conventions.
3. Fixed naming and fixed output locations for counts, DE tables, figures and reports.
4. The list of `general-` skill modules to load and their precedence.
5. The list of decisions still open, to be confirmed with the analyst before the matching step runs.

## Scope

One task: set the project rules at the start of a conversation. Specific analyses, report styling, environment,
HPC and figure styles are out of scope and handled by the sibling modules listed under
*Integration with Bio Orchestrator*.

### Project RN26289: house rules

Project folder: `/nemo/stp/babs/working/boeings/projects/miguelaliagai/risha.amarsi/bulkRNAseq_PRLR_knockout_RN26289`
(referred to below as `<project>`).
Git repo: `<project>/scripts/RN26289/` (GitHub `FrancisCrickInstitute/RN26289`).
Repo copy of this skill: `<project>/scripts/RN26289/claude_skills/RN26289-project-conventions/` (canonical; edit
there, commit, republish). All other skill modules live beside it in `<project>/scripts/RN26289/claude_skills/`.

**Self-contained repo.** Nothing in this repo may require a look-up in another project. The `general-` modules were
copied here from an earlier BABS project and were re-pointed at RN26289 on 2026-12-01 (project name, paths, GitHub
repo, example group names, and the `rn26289.*` style files). A reference to any other project is a defect to fix, not
a path to follow. Keep the `general-` modules as general as they can be: neutralise a foreign reference (placeholder,
or the thing it illustrates) rather than re-pointing it at RN26289.

*No exceptions*: a module that needs a template, palette, library or example from elsewhere ships its own copy
(hex codes, lock files, stripped notebooks) and never points into another project's or user's folder. Since
2026-12-02 there is no external pointer left: the rpy2 notebook template is the module's own copy in
`general-reproducible-analysis-environment/reference/`, the group colours are hex codes in the answers file, and
the DESeq2 job restores its R library from the project's own `renv.lock`.

Two checks before every commit: `grep -rniE 'rn25207|amelie|snipf|gse286182|gse136831|gse128033|yunemvam|brintha' claude_skills/ ../design ../scripts_slurm ../analysis`
(only expected hits are the lines quoting the pattern), and `grep -rnoE '/(nemo|camp|flask)/[A-Za-z0-9_./-]+' claude_skills/ | sort -u`, where every
absolute path must be inside this project, institute-level infrastructure (the apptainer image, the BABS reference
genomes, the shiny server, the home filesystem and generic bind roots) - never another project or another
user's area.

#### Project specifics (added 2026-11-30)

- **Experiment**: bulk RNA-seq, ASF run **RN26289**, lab Miguel Aliaga, scientist Risha Amarsi, Computational Biology
  Stefan Boeing. 21 libraries, sample ids `AMA9707A*`, original ASF names `PE2_*`.
- **Design**: genotype `f_Genotype` (Control n=9, `Prlr KO` n=12) x reproductive state `f_Treatment`
  (Virgin n=7, Lactating n=14). Group sizes: Control/Virgin 3, Control/Lactating 6, Prlr KO/Virgin 4,
  Prlr KO/Lactating 8. The design is unbalanced; do not assume equal group sizes in any plot or test.
- **Design file (single source of truth for the model)**: `<project>/data/metadata/base.data.txt`
  (tab-separated, CRLF line endings). Columns:
  `sample.id`, `original.sample.name`, `sample.name`, `f_<factor>`, `LRT_<factor>`, `comp_<n>`.
  Never re-derive groups from sample names; read them from this file.
- **Contrasts** (from `comp_1` .. `comp_5`; the `1_` group is the numerator, the `2_` group the reference, so a
  positive log2FC means higher in the `1_` group):

  | column | numerator `1_` | reference `2_` | n (num / ref) | question |
  |---|---|---|---|---|
  | `comp_1` | `1_PrlrKO` (Prlr KO, Virgin) | `2_Ctrl_Virgin` (Control, Virgin) | 4 / 3 | genotype effect in virgin mice |
  | `comp_2` | `1_PrlrKO` (Prlr KO, Lactating) | `2_Ctrl_Lact` (Control, Lactating) | 8 / 6 | genotype effect in lactating mice |
  | `comp_3` | `1_Ctrl_Lact` (Control, Lactating) | `2_Ctrl_Virgin` (Control, Virgin) | 6 / 3 | lactation effect in controls |
  | `comp_4` | `1_PrlrKO_Lact` (Prlr KO, Lactating) | `2_PrlrKO_Virgin` (Prlr KO, Virgin) | 8 / 4 | lactation effect in Prlr KO |
  | `comp_5` | `1_PrlrKO` (all Prlr KO) | `2_Ctrl` (all Control) | 12 / 9 | genotype main effect across states |

  Two LRT models are declared: `LRT_Genotype` and `LRT_Treatment` (likelihood-ratio test over the respective factor).
  `comp_1` and `comp_2` are the primary genotype comparisons; `comp_5` pools the reproductive states and is therefore
  confounded by the unequal state composition of the genotypes - report it as a secondary result and say so.
- **Naming**: `sample.id` (ASF id, e.g. `AMA9707A13`) is the key that joins to the sequencing output;
  `sample.name` (e.g. `Ctrl_Virgin_13`, `PrlrKO_Virgin_14`) is what appears in every figure, table and report;
  `original.sample.name` (`PE2_*`) is kept only for provenance. Sample groups are written as in `f_Genotype` /
  `f_Treatment` (`Control`, `Prlr KO`, `Virgin`, `Lactating`), the short forms (`Ctrl`, `PrlrKO`, `Lact`) only
  inside contrast labels.
- **Colours**: one colour sheet per project, `<project>/scripts/RN26289/design/sample.name.and.group.colors.csv`
  (`sample_group, sampleName, groupColor, sampleColor`), as required by `general-figure-and-sample-styles-skill`.
  Every figure takes its colours from that sheet; no ad-hoc palettes.
- **Objects and outputs** (created as the analysis proceeds, always the latest state under a fixed name):

  | content | path |
  |---|---|
  | design table + model table + metadata | `scripts/RN26289/design/design.table.txt`, `model.table.txt`, `RN26289.metadata.json` (built by `bulkRNAseq-main-create-design-file`) |
  | raw counts / TPM (columns in design-table order) | `data/rsem.count.txt`, `data/dfTPM.txt` |
  | unmodified copies of the source matrices | `data/rsem.merged.gene_counts.tsv`, `data/rsem.merged.gene_tpm.tsv` |
  | per-contrast DE tables | `workdir/<book>/dge/RN26289.<comp_n>.dge.tsv` |
  | combined wide gene table | `workdir/<book>/RN26289.gene.table.tsv` |
| Excel result table (all genes, house layout) | `workdir/<book>/RN26289.result.table.xlsx` (+ `.txt`, `.json`), built by `bulkRNAseq-main-build-biologic-website` (`STEP=build` / `result_table`) before the render; copied to `html_local/<book>/report_tables/`, linked in ch. 08 (MA + volcano) and ch. 12, on the web folder, in the Report text (`STEP=report_result_table`) and in the outputs folder |
  | report books | `scripts/RN26289/analysis/<nn>_<book>/` (sources), rendered to `html_local/` |

- **HPC**: Slurm on NEMO through `general-hpc-connection-skill`; account and partition as configured there. Anything
  that runs a tool over data goes to a compute node, never to a login node.
- **Figures**: never styled by hand. The book sources `figure_style.R` and uses `theme_crick()`, the palette
  constants and the helpers of `general-figure-and-sample-styles-skill`. Differential expression is shown as
  **MA plot first, volcano second**; a repeated figure type goes into a drop-down with one tab, one figure
  number and one legend per figure.
- **The formula table is the contract for the statistics.** `design/model.table.txt` sets the model, the
  reduced model, `normalizeAllSamplesTogether` and `betaPrior` of every comparison, and the analysis reads all
  four. It is printed in full in the report. Per-comparison models are set through `model_overrides` in the
  answers file, never by editing the table by hand.
- **Git: notebooks only through nbstripout; code and small records only.** Every `*.ipynb` is committed without
  outputs: `.gitattributes` holds `*.ipynb filter=nbstripout` / `*.ipynb diff=ipynb`, and each clone installs the
  filter once (`general-reproducible-analysis-environment/scripts/setup_nbstripout.sh <repo>`, or
  `python -m nbstripout --install --attributes .gitattributes` + `git config filter.nbstripout.required true`).
  Check `python -m nbstripout --status` before every commit that touches a notebook; never bypass the filter.
  The repo `.gitignore` keeps out `renv/library`, `_freeze/`, `.quarto/`, rendered `.html`/`.htm`, Slurm logs
  and large binaries. The repository must hold everything the methods chapter says is on GitHub (book sources,
  `renv.lock`, `design/` incl. `model.table.txt`).
- **Every report names its container and code.** The methods chapter's *Software and reproducibility* module
  cites the Apptainer image, Docker Hub tag + digest, definition file and GitHub repository, and a callout below
  the modules gives the Crick / Docker Hub / build-from-definition commands (`bulkRNAseq-main-methods-summary`).
- **A helper change needs the chapters re-executed.** `freeze: auto` keeps frozen chapters; use
  `scripts_slurm/render_chapters_RN26289.sh` with `CHAPTERS=...` after editing `report_helpers.R` / `_common.R`,
  and run `check_report.py` (it fails pages where a figure is printed as text).
- **Website (live since 2026-12-02)**: operational experiment 414 in project 108; tables `RN26289_bulk_rna_seq_table`,
  `_designTable`, `_PCA`, `_count_table`, `_cat_reference_db_table` in `miguelaliaga_data`; project gene sets
  `miguelaliaga_lab_categories__13..18`; users irene.miguelaliaga@ and risha.amarsi@ (WRITE); R account `RN26289_da`;
  web folder `/nemo/stp/babs/www/boeings/bioLOGIC_external/data/RN26289/html` (tabs Main_Analysis, MultiQC,
  GitHub_Analysis_Repo). Undo log: `workdir/02_biologic_website/operational_db_changes.json`. After a re-render of the
  book, re-publish with `web_deploy.py` (updates the folder in place) and re-run `check_links.py live`; after a
  re-analysis, the tables must be replaced (replace procedure in the module - ask first).
- **Delivery (2026-12-02)**: `html_local/` copied to
  `/nemo/stp/babs/outputs/miguel-aliagai/risha.amarsi/stefan.boeing/bulkRNAseq_PRLR_knockout_RN26289/analysis_report`
  (lab view `/nemo/lab/miguel-aliagai/data/STPs/babs/inputs/risha.amarsi/stefan.boeing/bulkRNAseq_PRLR_knockout_RN26289/analysis_report`).
  A second lab folder `'miguel-aliagai\xa0'` (trailing non-breaking blank) exists beside the real one - never use it.
- **Every report carries the data-access chapter** (the project's read-only account and the copy-paste block
  that loads the tables into the reader's own R session) and the **sequencing facility's own QC**, including
  the species scan from the `fastq_screen` folder of the delivery.

#### Open decisions - confirm with the analyst before the matching step runs

These are deliberately not guessed. Ask, then record the answer here and in the design yaml (the template marks each
of them `ASK`).

1. ~~Location and version of the sequencing output~~ - answered 2026-11-30, see `bulkRNAseq-main-locate-input-data`:
   nf-core/rnaseq v3.26.0-ge7ca462, aligner `star_rsem`, gene-level counts and TPM in the project's own re-run
   under `workdir/nfcore_rnaseq/rnaseq-results/star_rsem/`. The sequencing STP's counts-only delivery sits in
   `/nemo/stp/sequencing/outputs/babs/data/miguel-aliagai/risha.amarsi/RN26289/processed_data/2026-10-13/rnaseq-results/`.
2. ~~Genome and annotation~~ - answered 2026-11-30: Ensembl *Mus musculus* GRCm39, annotation release 105
   (`Mus_musculus.GRCm39.105.gtf`).
3. ~~DE engine and model~~ - answered 2026-12-01: DESeq2, Wald per `comp_n` plus LRT for `LRT_Genotype` /
   `LRT_Treatment`, model `~ condition`, no covariate.
4. ~~Significance thresholds~~ - answered 2026-12-01: padj < 0.05, no log2FC cut-off in the tables, |log2FC| > 1
   for highlighting in figures.
5. ~~bioLOGIC viewer~~ - answered 2026-12-01: wanted, database `miguelaliaga_data`, lab categories table
   `miguelaliaga_lab_categories`, viewer short name `PRLR_KO`; bioLOGIC project id 108 (`operational.projects`; corrected 2026-12-02 from 390, which is
   the id of another experiment in that project). Website settings: `biologic.website` in the settings record.
6. Tissue and collection details are recorded from the scientist's own description; still open are the
   **manuscript title and abstract** for the report front page (`ASK` in the settings record).

7. ~~Container and code citation~~ - answered 2026-12-02: the methods cite the Apptainer image
   `r450.python310.ubuntu.22.04`, Docker Hub tag `2026.11` pinned by digest (equal to the Crick `v3.sif`, sha256
   match), the definition file and `https://github.com/FrancisCrickInstitute/RN26289`; recorded in the
   `reproducibility` block of the settings. The repository was not publicly visible on 2026-12-02 - the methods
   chapter flags this until it is.

All answers live in `design/RN26289.analysis.settings.json` (skill `bulkRNAseq-main-define-analysis-settings`), with
the analyst's answers kept beside it in `design/RN26289.settings.answers.json`.

## Input Formats

| Format | Extension | Required fields | Example |
|---|---|---|---|
| Legacy design table | `.txt` (TSV) | `sample.id`, `sample.name`, `f_*`, `LRT_*`, `comp_*` | `data/metadata/base.data.txt` |
| Design file | `.yaml` | sections `project`, `documentation`, `data`, `design`, `analysis`, `reporting` | `examples/RN26289.design.yaml` |
| Sample sheet | `.csv` | `sampleName`, `sampleID`, `originalSampleName`, `f_*`, `comp_*` | `examples/RN26289.samples.csv` |
| Counts matrix | `.txt` (TSV) | `gene_id`, `gene_name` + one column per `sample.id`, in design-table order | `data/rsem.count.txt` |
| TPM matrix | `.txt` (TSV) | same columns as the counts matrix | `data/dfTPM.txt` |
| DE table | `.tsv` | `gene_id`, `gene_name`, `baseMean`, `log2FC`, `lfcSE`, `pvalue`, `padj`, `contrast` | `workdir/<book>/dge/RN26289.comp_1.dge.tsv` |

The design yaml and the sample sheet are generated from `base.data.txt` once, then maintained by hand:

```bash
python scripts/design_txt_to_yaml.py <project>/data/metadata/base.data.txt RN26289
```

It writes `RN26289.design.yaml` and `RN26289.samples.csv`; values it cannot know are written as `ASK`.

## Workflow

### Start of every conversation

1. Load this skill, then the skill modules listed under *Integration with Bio Orchestrator*, and follow them for
   the whole conversation.
2. **Always plan before running anything beyond a single look-up** (several steps, long compute, a new analysis
   module, anything writing project data). The plan names the inputs, the steps and methods, the parameters, the
   outputs and their locations, and the expected run time / HPC use.
3. **Always confirm the plan with the analyst before executing it.** If the plan changes materially while working,
   stop and confirm again.
4. Specific tasks come in separate conversations; loading this skill alone is not a reason to start work.

### Analysis sections

1. Each analysis is a numbered book folder under `scripts/RN26289/analysis/` and a matching `workdir/<book>/`
   (`general-setup-folder-structure-and-project-directory`, `general-reproducible-analysis-environment`).
2. Every section reads the design yaml; nothing hard-codes sample names, groups or contrasts.
3. Every section writes its outputs under `workdir/<book>/` and records the parameters it actually used in the
   report text.
4. Results that the analyst is expected to act on (gene lists, DE tables) are written as files and linked from the
   report with a numbered legend (`general-html-report-style`), not pasted into prose.

## Algorithm / Methodology

### Method choice

- **Reference**: for a step you are unsure about, follow the standard bulk RNA-seq route - count-level input,
  filtering of unexpressed genes, DESeq2 (or edgeR/limma-voom if the analyst prefers it) with the model from the
  design file, shrunken log2 fold changes for ranking, BH-adjusted p-values.
- **R first for DE** (DESeq2 is the reference implementation), python for plotting and tables where it is easier;
  whichever side runs, the result leaves as a TSV keyed by `gene_id`, so the other side can read it.
- **Never re-derive the model from sample names.** Factors, LRT models and contrasts come from the design file.
- **Report every contrast it was asked for**, including the ones with no significant genes; an empty result is a
  result and is reported as such, with the group sizes.

### Numbers and reporting

- Tables carry the full statistics (`baseMean`, `log2FC`, `lfcSE`, `pvalue`, `padj`); the report quotes numbers
  from the saved table, never from memory.
- Every figure legend names the contrast, the test and the n per group.

## Example Queries

- "Plan the differential expression analysis for project RN26289."
- "Which contrasts are defined in this project?"
- "Where do the DE tables go?"
- "What are the group sizes for comp_1?"
- "Create the design yaml for this project."

## Example Output

```text
Plan: inputs = counts matrix <path>; steps = filter -> DESeq2 model ~ Genotype + Treatment -> contrasts comp_1..comp_5
      + LRT_Genotype, LRT_Treatment; parameters = padj < 0.05; outputs = workdir/<book>/dge/*.tsv, report chapter;
      run time / HPC = single Slurm job, ~10 min.
Confirmed by analyst: yes/no
```

## Output Structure

Project folder layout (`general-setup-folder-structure-and-project-directory`):

```text
<project>/
  data/            metadata/base.data.txt, rsem.count.txt, dfTPM.txt, external data
  scripts/RN26289/ this git repo (no large files): analysis/, design/, claude_skills/
  workdir/         per-book working outputs (DE tables, intermediate objects)
  html_local/      rendered reports
  envs/            container / venv / renv records
```

## Dependencies

Required: python (`pandas`, `numpy`, `matplotlib`, `pyyaml`) and R with DESeq2 for the DE step. Helper:
`scripts/design_txt_to_yaml.py`. Templates: `templates/design.yaml.template`, `templates/samples.csv.template`,
`templates/analysis_section.qmd.template`.

## Gotchas

You will want to start the analysis straight away. Do not. Write the plan and confirm it with the analyst first
(see Workflow).

You will want to infer groups from the sample names because they read like `Ctrl_Virgin_13`. Do not. Read
`base.data.txt` / the design yaml; the names are a convenience, the file is the contract.

You will want to treat `comp_5` as the main genotype result. It pools virgin and lactating animals, which are
unequally distributed between the genotypes; keep it secondary and say why.

`base.data.txt` has CRLF line endings and empty strings in the `comp_*` columns for samples not in that contrast;
strip whitespace and treat `""` as "not in this contrast".

The `general-` modules were copied from an earlier BABS project and re-pointed at RN26289 on 2026-12-01. If a
reference to another project turns up again, treat it as a defect: fix it in this repo rather than following it.

## Safety

### Checklist (every analysis section)

- [ ] Plan written and confirmed by the analyst before the work started.
- [ ] `general-` modules loaded and followed.
- [ ] Factors, LRT models and contrasts taken from the design file, not from sample names.
- [ ] Sample naming (`sample.name`) and colours (colour sheet) used in every figure and table.
- [ ] Outputs under the fixed paths; parameters used recorded in the report.
- [ ] Numbers in the text read back from the saved tables.
- [ ] Heavy compute on a compute node, never on a NEMO login node.
- [ ] No reference to another project left in the repo (`grep -rniE 'rn25207|amelie|snipf|gse286182|yunemvam|brintha'`).

Nothing in `<project>/data/` is deleted or overwritten in place; new versions are written under a new name and the
analyst is told.

## Agent Boundary

The agent plans, asks the analyst for the open decisions listed above, and confirms the plan before executing. The
helper script (`design_txt_to_yaml.py`) converts the legacy design table; the analysis code lives in the book
folders, not in this skill.

## Integration with Bio Orchestrator

Trigger: load at the start of every conversation in project RN26289, then load the sibling skill modules below.

### Skill modules to load and respect throughout every analysis

Load all of them at the start (`skill("<name>")`; repo copies under `scripts/RN26289/claude_skills/`):

| module | repo path | governs |
|---|---|---|
| `bulkRNAseq-main-locate-input-data` | `claude_skills/bulkRNAseq-main-locate-input-data/` | where the primary sequencing data and the nf-core/rnaseq results are, which quantification level is used, and the reference annotation release / samplesheet / pipeline command and versions for the report (load before any chapter that reads counts, FASTQ or QC files) |
| `bulkRNAseq-main-create-design-file` | `claude_skills/bulkRNAseq-main-create-design-file/` | the design table, the DESeq2 model table and the project metadata JSON in `design/`; sample order, sample groups and colours; the count-matrix start (copy, rename LIMS ids to sample names, re-order, save as `data/rsem.count.txt` / `data/dfTPM.txt`) |
| `bulkRNAseq-main-run-nf-core-rnaseq` | `claude_skills/bulkRNAseq-main-run-nf-core-rnaseq/` | running or re-running nf-core/rnaseq on NEMO: reference check, samplesheet in biological sample names, params file, Slurm head job, BAM + TPM outputs |
| `bulkRNAseq-main-define-analysis-settings` | `claude_skills/bulkRNAseq-main-define-analysis-settings/` | the analysis settings record `design/RN26289.analysis.settings.json`: strandedness and read length read from the pipeline, DE engine and model, thresholds, top variable genes, genes of interest, timecourse, viewer and figure labels, bioLOGIC database, methods details |
| `bulkRNAseq-main-deseq2-analysis` | `claude_skills/bulkRNAseq-main-deseq2-analysis/` | differential expression with DESeq2 called directly: per-comparison Wald fits, likelihood-ratio tests, shrunken fold changes, variance stabilisation, PCA and per-gene PC regression, written in the column names the bioLOGIC viewer parses and asserted against that contract before anything is written |
| `bulkRNAseq-main-category-enrichment` | `claude_skills/bulkRNAseq-main-category-enrichment/` | gene category enrichment against the viewer's own category database: the project GMT keyed by cat_id, hypergeometric tests on the significant gene lists, fGSEA on the ranked lists, and the link conventions that make every reported category clickable |
| `bulkRNAseq-main-analysis-report-book` | `claude_skills/bulkRNAseq-main-analysis-report-book/` | the Quarto book and the mirrored Jupyter notebook: chapter set, numbered legends with a download link and an interactive link, continuous figure and table counters, container and kernel setup, Slurm renders and the post-render checks that must pass |
| `bulkRNAseq-main-result-reasoning` | `claude_skills/bulkRNAseq-main-result-reasoning/` | the closing review chapter, written last and only from numbers already in checked tables |
| `bulkRNAseq-main-build-biologic-website` | `claude_skills/bulkRNAseq-main-build-biologic-website/` | the bioLOGIC website: five tables in the viewer contract (incl. the RSEM count table for the R download), link check before and after upload, project gene sets, settings JSON, experiment / Report / users / permissions rows, read-only R account, web folder with tabs and the GitHub tab, undo log |
| `bulkRNAseq-coverageplot-preprocessing` | `claude_skills/bulkRNAseq-coverageplot-preprocessing/` | analysis module `02_coverage_plots`: per-gene coverage, exon-bin and junction counts from the BAMs (strand-specific, DESeq2 size-factor normalised), module renv from the shared cache |
| `bulkRNAseq-coverageplot-plotting` | `claude_skills/bulkRNAseq-coverageplot-plotting/` | coverage figures (group tracks with replicate shading, transcript track, locus / exon views, per-sample tracks) and the `02_coverage_plots` book |
| `bulkRNAseq-coverageplot-knockout-efficiency` | `claude_skills/bulkRNAseq-coverageplot-knockout-efficiency/` | Prlr knockout level per mouse (exons 5-9 vs 2-4 of Prlr-202, exon 4-5 vs 3-4 junctions, eGFP reads among unmapped reads; Prlr lox/lox-eGFP allele, Brown et al. 2016); optional chapter set of the coverage book |
| `bulkRNAseq-powerpoint-presentation` | `claude_skills/bulkRNAseq-powerpoint-presentation/` | the result-summary deck from the rendered books only (no new analysis): Crick template, Minto ghost deck approved first, cover from the metadata JSON, nf-metro schematic (SVG), every element editable, figures downsized, every number asserted against its table; `presentations/RN26289.result.summary.pptx` |
| `bulkRNAseq-publish-powerpoint-presentation-on-biologic` | `claude_skills/bulkRNAseq-publish-powerpoint-presentation-on-biologic/` | slide export `presentations/slides/001_slide_1.jpg ...` (Slurm; pinned LibreOffice image in `envs/libreoffice/`, PyMuPDF), `slides/` and `report_presentations/` next to `html/` in the web folder (Slideshow at `/RN26289/about`), Report text section with the downloads (`STEP=report_presentation`) |
| `bulkRNAseq-finish-copy-results-to-output-folder` | `claude_skills/bulkRNAseq-finish-copy-results-to-output-folder/` | final delivery: `html_local/` -> `/nemo/stp/babs/outputs/miguel-aliagai/risha.amarsi/stefan.boeing/bulkRNAseq_PRLR_knockout_RN26289/analysis_report` (variant-spelling check, only missing levels created, 755/644 on the copy only, nothing deleted), lab-side path verified, Report text section (`STEP=report_filesystem`) |
| `general-html-report-style` | `claude_skills/general-html-report-style/` | HTML report design, `.html`/`.htm`, numbered legends with downloads, dynamic tables, JavaScript-free drop-downs, folded code, post-render check |
| `general-setup-folder-structure-and-project-directory` | `claude_skills/general-setup-folder-structure-and-project-directory/` | project folder, `envs/ workdir/ html_local/ data/ scripts/`, no large files in `scripts/` |
| `general-reproducible-analysis-environment` | `claude_skills/general-reproducible-analysis-environment/` | R 4.5 / python 3.10 container, Jupyter + rpy2 notebooks, renv per sub-analysis, venv, Quarto book, `envs/` record, nbstripout |
| `general-hpc-connection-skill` | `claude_skills/general-hpc-connection-skill/` | Slurm jobs on the Crick HPC |
| `general-figure-and-sample-styles-skill` | `claude_skills/general-figure-and-sample-styles-skill/` | figure style, Crick palette, sample shades + colour sheet, heatmaps, volcano + MA |
| `general-nf-metro-dokumentation-skill` | `claude_skills/general-nf-metro-dokumentation-skill/` | process map (first report chapter, rendered last) |

Precedence: explicit instructions from the analyst > this skill > the modules. Where modules disagree, follow
`general-html-report-style` for reports and `general-figure-and-sample-styles-skill` for figures, and say so.

## Maintenance

Review when the design file, the contrast set, the output paths or the module list change, and whenever one of the
open decisions above is answered (write the answer into this file and the design yaml). Staleness signals: a listed
module is renamed or removed; `base.data.txt` gains or loses a `comp_*` column; the counts source changes.

Maintainer: Stefan Boeing, PhD (stefan.boeing@crick.ac.uk), The Francis Crick Institute.
