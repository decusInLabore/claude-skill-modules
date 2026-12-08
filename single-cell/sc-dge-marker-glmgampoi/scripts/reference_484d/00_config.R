## Shared configuration - analyses/03_DGE_Marker_Analysis (glmGamPoi cluster markers; revision 2026-11-20)
moduleDir  <- normalizePath(Sys.getenv("MOD", "."), winslash = "/")
projectDir <- normalizePath(file.path(moduleDir, "..", "..", "..", ".."), winslash = "/")
moduleName <- "03_DGE_Marker_Analysis"; repoName <- "SC22096HuOE"; projectID <- "SC22096HuOE"
dataDir      <- file.path(projectDir, "data")
designDir    <- normalizePath(file.path(moduleDir, "..", "..", "design"), winslash = "/")
workDir      <- file.path(projectDir, "workdir", paste0(repoName, "_", moduleName))
htmlLocal    <- file.path(projectDir, "html_local")
reportFigDir <- file.path(htmlLocal, "report_figures", moduleName)
reportTabDir <- file.path(htmlLocal, "report_tables",  moduleName)
for (d in c(workDir, reportFigDir, reportTabDir)) dir.create(d, recursive = TRUE, showWarnings = FALSE)

## inputs ----------------------------------------------------------------------
designFN   <- file.path(designDir, "sc.design.file.csv")
geneCatFN  <- file.path(dataDir, "gene.category.list.RR.2021.08.25.plus.SC0226.Julia.2026.10.01.txt")
sampleColorsFixed <- c(OES20 = "#B79F00", OES22 = "#00BA38")                                  # from SC22096.Seurat.Robj

## parameters ------------------------------------------------------------------
## main-analysis parameters needed for display only (cells, clusters and annotation come from
## analyses/02_Main_Analysis, obj_06_annotated: SCTransform v2 + Harmony, no cell-cycle regression)
leidenRes       <- c(seq(0.1, 1.5, by = 0.1), 2.0)
ctaCategories   <- c("Holoclone", "Basal_cells", "Epibasal_cells", "Epi_to_Supra", "Suprabasal_cells", "Transitional_cells")
dotsize <- 0.5; legendDotSize <- 5; rasterDpi <- 300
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

## inputs from analyses/02_Main_Analysis -----------------------------------------
mainWorkDir <- file.path(projectDir, "workdir", paste0(repoName, "_02_Main_Analysis"))
mainTabDir  <- file.path(htmlLocal, "report_tables", "02_Main_Analysis")
loadMain <- function(name = "obj_06_annotated") readRDS(file.path(mainWorkDir, paste0(name, ".rds")))
## DGE parameters
dgeMinCells <- 10; dgePadj <- 0.05; dgeLog2FC <- 0.5
