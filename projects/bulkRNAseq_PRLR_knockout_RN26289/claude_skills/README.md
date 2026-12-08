# Claude skill modules - project RN26289

Skill modules used by Claude Science sessions in project RN26289 (bulk RNA-seq, Prlr knockout vs control mice,
virgin and lactating). Each folder is a self-contained module with a `SKILL.md` (the rules), a `README.md`
(one-screen summary) and, where useful, `scripts/`, `templates/` and `examples/`.

Load **`RN26289-project-conventions` first in every conversation**; it lists the rest and their precedence.

| module | load when | governs |
|---|---|---|
| `RN26289-project-conventions` | start of every conversation | house rules: plan first and confirm with the analyst, the design file and contrasts, sample naming, fixed output paths, the module list, the open decisions |
| `bulkRNAseq-main-locate-input-data` | before any chapter that reads counts, FASTQ or QC files | asks where the primary sequencing data and the nf-core/rnaseq results are and which quantification level is used; records the reference annotation release, samplesheet, launch command and tool versions for the report |
| `bulkRNAseq-main-create-design-file` | after the input data are located, and whenever comparisons, samples or colours change | collects lab, scientist, bioLOGIC project + id, title and description; builds `design/design.table.txt`, `design/model.table.txt` and `design/<id>.metadata.json`; keeps the sample order of the sheet; prepares the count matrix when the analysis starts from counts |
| `bulkRNAseq-main-run-nf-core-rnaseq` | when processed data are missing or the pipeline must be re-run | asks for species and reference, checks the reference is readable, builds the nf-core samplesheet in the biological sample names, writes the params file and submits the Slurm head job (BAMs via `save_align_intermeds`) |
| `bulkRNAseq-main-define-analysis-settings` | once the input data are located and the design file is built, before the first analysis chapter | the analysis settings: library properties read from the pipeline (strandedness, read length), DE engine, model and thresholds, top variable genes, genes of interest, timecourse, viewer and figure labels, bioLOGIC database, and the tissue, collection and manuscript details the methods section needs |
| `bulkRNAseq-main-deseq2-analysis` | after the design file and the analysis settings exist, before the first analysis chapter | differential expression with DESeq2 called directly: per-comparison Wald fits, likelihood-ratio tests, shrunken fold changes, variance stabilisation, PCA and per-gene PC regression, written in the column names the bioLOGIC viewer parses and asserted against that contract before anything is written |
| `bulkRNAseq-main-pca-variance-attribution` | when the PCA chapter is written and the design has more than one factor | regresses each principal component on the design factors twice - independent (every factor in one model, p from dropping it) and dependent-tolerant (each factor alone) - and produces the per-component significance table and the two tile plots; the contrast between the panels is what exposes confounding |
| `bulkRNAseq-main-category-enrichment` | once differential expression results exist | gene category enrichment against the viewer's own category database: the project GMT keyed by cat_id, hypergeometric tests on the significant gene lists, fGSEA on the ranked lists, and the link conventions that make every reported category clickable |
| `bulkRNAseq-main-analysis-report-book` | when the analysis tables exist and the deliverable has to be written or rebuilt | the Quarto book and the mirrored Jupyter notebook: chapter set, numbered legends with a download link and an interactive link, continuous figure and table counters, container and kernel setup, Slurm renders and the post-render checks that must pass |
| `bulkRNAseq-main-result-reasoning` | last, after every other chapter is computed, rendered and checked | the closing review: the results read back against the stated goals, the checks that attack the headline result, the effectors the literature names, the published context, and what would settle each open question |
| `bulkRNAseq-main-build-biologic-website` | after the report is rendered and `check_report.py` PASSED | the bioLOGIC website: tables in the viewer contract (incl. RSEM counts for the R download), the formatted Excel result table of all genes (`<id>.result.table.xlsx`, built before the render, Report section), link checks, gene sets, settings JSON, operational rows, users and permissions, read-only R account, web folder with tabs and a GitHub tab, undo log |
| `bulkRNAseq-coverageplot-preprocessing` | when coverage plots, exon-level or junction-level counts are needed (analysis module `NN_coverage_plots`) | strand-specific, size-factor-normalised fragment coverage per base from the BAMs, exon-bin and splice-junction counts, recovered DESeq2 size factors; the module renv linked from the shared renv cache; Slurm runners |
| `bulkRNAseq-coverageplot-plotting` | after the coverage preprocessing, for figures and the coverage book | IGV-style group tracks with exact replicate-agreement shading, transcript track with reference transcript and exon numbers, locus and intron-compressed exon views, per-sample tracks, highlight bands, per-exon tables; the coverage Quarto book |
| `bulkRNAseq-coverageplot-knockout-efficiency` | optional: only for a conditional allele that removes defined exons | knockout fraction per sample from deleted/retained exon coverage and junctions, reporter (e.g. eGFP) reads among unmapped reads, matched controls, negative-control gene, caveats; an optional chapter set of the coverage book switched on by a `knockout:` block |
| `bulkRNAseq-powerpoint-presentation` | when a result-summary presentation is wanted, after the books are rendered and checked | editable deck in the Crick template from existing results only: Minto ghost deck first, metadata cover, nf-metro schematic, downsized figures, number checks, editability audit |
| `bulkRNAseq-publish-powerpoint-presentation-on-biologic` | after the deck is approved and the website is live | JPEG per slide (`001_slide_1.jpg ...`) via a Slurm job, `slides/` + `report_presentations/` next to `html/` on the web folder (Slideshow), Report text section with the downloads |
| `bulkRNAseq-finish-copy-results-to-output-folder` | last: final delivery to the lab | `html_local/` -> lab outputs folder as `analysis_report/` (variant-spelling check, inherited ACLs kept, 755/644 on the copy), lab-side path verified, Report text section with that path |
| `general-setup-folder-structure-and-project-directory` | project set-up, deciding where a file belongs | project folder layout (`envs/ workdir/ html_local/ data/ scripts/`), no large files in `scripts/` |
| `general-reproducible-analysis-environment` | before running code | container, venv, renv, Jupyter + rpy2 notebooks, Quarto book, `envs/` record |
| `general-hpc-connection-skill` | anything that runs a tool over data | Slurm jobs on the Crick HPC |
| `general-figure-and-sample-styles-skill` | every figure | Crick palette, colour sheet, heatmaps, volcano and MA plots |
| `general-html-report-style` | every report | Quarto books, numbered legends with downloads, dynamic tables, post-render check |
| `general-nf-metro-dokumentation-skill` | process map chapter | metro-style process map (first chapter, rendered last) |

## Conventions for these modules

- The canonical copy of every module is the one in this repo; edit here, commit, republish.
- The repo is self-contained: no module may require a look-up in another project. The `general-` modules were
  copied here from an earlier BABS project and were re-pointed at RN26289 on 2026-12-01 (project name, paths, GitHub
  repo, example group names, and the `rn26289.*` style files). A reference to any other project is a defect to fix,
  not a path to follow - neutralise it (placeholder, or the thing it illustrates) rather than re-pointing it at
  RN26289, so the `general-` modules stay as general as possible. Pointers to shared templates are not allowed
  either: every module ships its own copy. Check before every commit with
  `grep -rniE 'rn25207|amelie|snipf|gse286182|gse136831|gse128033|yunemvam|brintha' claude_skills/` (only the lines quoting the
  pattern should hit) and `grep -rnoE '/(nemo|camp|flask)/[A-Za-z0-9_./-]+' claude_skills/ | sort -u` (every absolute path
  inside this project or institute infrastructure).
- Project-specific facts belong in `RN26289-project-conventions` or in the project design files, not in a
  `general-` module.
