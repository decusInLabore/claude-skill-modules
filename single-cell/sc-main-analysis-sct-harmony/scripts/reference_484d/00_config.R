## Shared configuration - analyses/02_Main_Analysis (revision 2026-11-20: initial-analysis cells and SCTransform v2 + Harmony embedding)
moduleDir  <- normalizePath(Sys.getenv("MOD", "."), winslash = "/")
projectDir <- normalizePath(file.path(moduleDir, "..", "..", "..", ".."), winslash = "/")
moduleName <- "02_Main_Analysis"; repoName <- "SC22096HuOE"; projectID <- "SC22096HuOE"
dataDir      <- file.path(projectDir, "data")
designDir    <- normalizePath(file.path(moduleDir, "..", "..", "design"), winslash = "/")
workDir      <- file.path(projectDir, "workdir", paste0(repoName, "_", moduleName))
htmlLocal    <- file.path(projectDir, "html_local")
reportFigDir <- file.path(htmlLocal, "report_figures", moduleName)
reportTabDir <- file.path(htmlLocal, "report_tables",  moduleName)
for (d in c(workDir, reportFigDir, reportTabDir)) dir.create(d, recursive = TRUE, showWarnings = FALSE)

## inputs ----------------------------------------------------------------------
## Revision 2026-11-20 (roll-back to the initial UMAP): the cells, QC and the
## integrated embedding are those of the initial analysis of 2026-10-01 (archived
## module 01_OES_subset_QC_integration): raw counts of the original six-sample
## SC22096 Seurat object, subset to OES20 / OES22, module 01 QC cut-offs, mouse
## cells removed with the species call of that object, SCTransform v2 per sample,
## Harmony on sampleName (30 PCs), no cell-cycle regression. Every step is re-run
## from these inputs by the scripts of this module.
designFN   <- file.path(designDir, "sc.design.file.csv")
geneCatFN  <- file.path(dataDir, "gene.category.list.RR.2021.08.25.plus.SC0226.Julia.2026.10.01.txt")   # SC0226 categories updated 2026-11-20
inputSeuratFN <- file.path(dataDir, "SC22096.Seurat.Robj")     # original SC22096 object (6 samples, Seurat v4 'OsC'), raw RNA counts
keepSamples   <- c("OES20", "OES22")
originalSuffix <- c(OES20 = "_4", OES22 = "_5")                  # barcode suffix of the two samples in the original object
## Cell Ranger runs (documentation chapter QC-00 and species step 01a)
crBaseHs <- "/nemo/stp/babs/working/boeings/projects/bonfantip/roberta.ragazzini/484_scRNAseq_Characterisation_EpCAM_CD90_thymic_epithelial_cells_SC22096/FASTQ_files"
crRunsHs <- c(OES20 = "RAG4782A6", OES22 = "RAG4782A7")          # human-only reference (counts analysed)
## species assignment (step 01a): combined human/mouse Cell Ranger runs of project 484A.
mmhsDir <- "/nemo/stp/babs/working/boeings/projects/bonfantip/roberta.ragazzini/484A_scRNAseq_Characterisation_EpCAM_CD90_thymic_epithelial_cells_SC22096_hash/FASTQ_files"
mmhsRuns <- c(OES20 = "RAG4782A6mmhs", OES22 = "RAG4782A7mmhs")   # <mmhsDir>/<run>/outs/raw_feature_bc_matrix
mmhsReference <- "/camp/svc/reference/Genomics/10x/10x_transcriptomes/refdata-gex-GRCh38-and-mm10-2020-A"   # reference of those runs (documentation)
speciesRuleScript <- "/nemo/stp/babs/working/boeings/projects/bonfantip/roberta.ragazzini/484_scRNAseq_Characterisation_EpCAM_CD90_thymic_epithelial_cells_SC22096/workdir/scRNAseq/extras/customScritp_inferCellSpecies.r"   # original rule (documentation)
speciesFN <- file.path(workDir, "species_assignment.csv")          # written by R/01a, read by R/01b
mixedMouseFraction <- c(0.2, 0.8)   # mouse UMI fraction range flagged as possible human-mouse doublets (flag only)
## QC cut-offs of the initial analysis (archived module 01, approved 2026-10-01)
legacyQCFN <- file.path(projectDir, "scripts", repoName, "analyses", "01_OES_subset_QC_integration", "qc_thresholds_approved.csv")
## reference coordinates for the reproducibility check of step 03 (UMAP of the initial analysis);
## optional - the check is skipped if the archived object is absent
initialUmapRefFN <- file.path(projectDir, "workdir", "SC22096HuOE_01_OES_subset_QC_integration", "obj_05_integrated.rds")
sampleColorsFixed <- c(OES20 = "#B79F00", OES22 = "#00BA38")                                  # from SC22096.Seurat.Robj

## parameters ------------------------------------------------------------------
minCellsPerGene <- 3
qcMinFeatures   <- 501      # approved: nFeature > 500 (also in legacyQCFN)
qcNmads         <- 3        # documentation: the legacy percent_mt cut-offs were median + 3 MAD per sample
## percent_mt cut-offs are read from legacyQCFN (OES20 11.8961, OES22 13.1341), not recomputed
nVarFeatures    <- 2000     # log-normalised RNA: per-sample steps (DoubletFinder, per-sample clusterings), variation chapter, Obio
nSCTFeatures    <- 3000     # SCTransform v2 default number of variable features (used for the SCT PCA)
normalisationMethod <- "SCTransform v2 (per sample)"
nPCsCompute     <- 50
nPCs            <- 30
integrationMethod <- "Harmony"    # fixed: the integration of the initial analysis (user decision 2026-11-20); other methods shown for comparison
integrationReductions <- c(unintegrated = "pca", Harmony = "harmony", CCA = "integrated.cca", RPCA = "integrated.rpca")
varsToRegress   <- character(0)   # main workflow: no cell-cycle regression (user decision 2026-10-02, kept 2026-11-20)
varsToRegressArg <- if (length(varsToRegress)) varsToRegress else NULL
ccAltRegress <- list(none = NULL, full = c("S_Score", "G2M_Score"), proliferating = "CC_Difference")   # chapter QC-02
leidenRes       <- c(seq(0.1, 1.5, by = 0.1), 2.0)
clusterNameRes  <- 0.5
dfPN            <- 0.25     # DoubletFinder
dfPCs           <- 1:10
## cell-type annotation: SC0226 categories (updated 2026-11-20; Transitional_cells added)
ctaCategories   <- c("Holoclone", "Basal_cells", "Epibasal_cells", "Epi_to_Supra", "Suprabasal_cells", "Transitional_cells")
ctaColors       <- c(Holoclone = "#F8766D", Basal_cells = "#A3A500", Epibasal_cells = "#00BF7D", Epi_to_Supra = "#00B0F6",
                     Suprabasal_cells = "#E76BF3", Transitional_cells = "#E58606", Misc = "#B3B3B3")
ctaMinZ <- 0.5; ctaMaxP <- 0.05; ctaClusterMinZ <- 0.25
dotsize <- 0.5; legendDotSize <- 5; rasterDpi <- 300
## Random seed (reproducibility). randomSeed = 42 is used by every stochastic step:
## set.seed(randomSeed) at the top of every R/ script and before DoubletFinder,
## Harmony and silhouette subsampling; FindClusters(random.seed = randomSeed);
## RunUMAP / RunTSNE(seed.use = randomSeed). Same seed as the initial analysis
## (module 01) and the original 484 object (RunPCA / RunUMAP seed.use = 42).
randomSeed <- 42

## helpers ---------------------------------------------------------------------
resColName <- function(r) paste0("testRes_", gsub("[.]", "_", formatC(r, format = "f", digits = 1)))
objFN  <- function(name) file.path(workDir, paste0(name, ".rds"))
saveObj <- function(obj, name) { saveRDS(obj, objFN(name)); invisible(objFN(name)) }
loadObj <- function(name) { fn <- objFN(name); if (!file.exists(fn)) stop("missing cached object: ", fn); readRDS(fn) }
colorMap <- function(md, nameCol, colorCol) { u <- unique(md[, c(nameCol, colorCol)]); setNames(u[[colorCol]], u[[nameCol]]) }
sampleColors  <- function(md) colorMap(md, "sampleName", "sampleColor")[sort(unique(md$sampleName))]
clusterColors <- function(md, nameCol = "clusterName", colorCol = "clusterColor") {
    cc <- colorMap(md, nameCol, colorCol)
    if (all(grepl("^C[0-9]+$", names(cc)))) return(cc[order(as.integer(sub("^C", "", names(cc))))])
    lv <- if (is.factor(md[[nameCol]])) levels(md[[nameCol]]) else names(sort(table(md[[nameCol]]), decreasing = TRUE))
    cc[c(setdiff(intersect(lv, names(cc)), "Misc"), intersect("Misc", names(cc)))]
}
readGeneCategories <- function(fn = geneCatFN) {
    x <- utils::read.delim(fn, header = FALSE, sep = "\t", quote = "", colClasses = "character", fill = TRUE)
    x[] <- lapply(x, function(v) trimws(gsub("\r", "", v)))
    cats <- as.character(x[1, ]); keep <- nzchar(cats)
    setNames(lapply(which(keep), function(j) { g <- x[-(1:2), j]; unique(g[nzchar(g)]) }), cats[keep])
}
nCores <- function() as.integer(Sys.getenv("SLURM_CPUS_PER_TASK", "4"))
