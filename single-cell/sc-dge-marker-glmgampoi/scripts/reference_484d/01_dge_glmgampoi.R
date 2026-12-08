## Step 01 - cluster marker DGE with glmGamPoi (607 DGEMA chapter 1 logic):
## each cell type versus all other cells. Primary test: single-cell
## gamma-Poisson GLM with the donor as covariate (~ group + sampleName).
## Sensitivity: pseudobulk (cell type x sample) test of the same contrast,
## which accounts for donor replication (only 2 donors -> low power).
## fgsea on the reference gene categories and MSigDB Hallmark gene sets.
source("R/00_config.R")
suppressPackageStartupMessages({ library(Seurat); library(glmGamPoi); library(dplyr); library(fgsea) })
set.seed(randomSeed)
obj <- loadMain(); md <- obj@meta.data
cols <- read.csv(file.path(mainTabDir, "cta_decoupler_colors.csv")); clusters <- cols$annotation
cnt <- GetAssayData(obj, assay = "RNA", layer = "counts"); keepG <- Matrix::rowSums(cnt > 0) >= dgeMinCells; cnt <- cnt[keepG, ]
X <- GetAssayData(obj, assay = "RNA", layer = "data")[keepG, ]; Y <- as.matrix(cnt)
message("genes tested: ", nrow(cnt), "; cells: ", ncol(cnt))
cats <- readGeneCategories()
hall <- tryCatch(msigdbr::msigdbr(species = "Homo sapiens", collection = "H"), error = function(e)
        tryCatch(msigdbr::msigdbr(species = "Homo sapiens", category = "H"), error = function(e2) { message("MSigDB Hallmark not available: ", conditionMessage(e2)); NULL }))
hall <- if (is.null(hall)) list() else split(hall$gene_symbol, hall$gs_name); message("Hallmark sets: ", length(hall))
res <- list(); gsea <- list()
for (k in clusters) {
    t0 <- Sys.time()
    grp <- factor(ifelse(md$clusterName == k, "pert", "rest"), levels = c("rest", "pert")); smp <- factor(md$sampleName)
    fit <- glm_gp(Y, design = ~ grp + smp, col_data = data.frame(grp = grp, smp = smp), size_factors = "normed_sum", on_disk = FALSE, verbose = FALSE)
    de  <- test_de(fit, contrast = grppert)
    pb  <- tryCatch(test_de(fit, contrast = grppert, pseudobulk_by = paste(grp, smp)),
                    error = function(e) { message("pseudobulk test failed: ", conditionMessage(e)); NULL })
    inG <- md$clusterName == k
    d <- data.frame(gene = de$name, cluster = k, logFC = de$lfc, pval = de$pval, padj = de$adj_pval,
                    avgExpr_cluster = Matrix::rowMeans(expm1(X[de$name, inG])), avgExpr_rest = Matrix::rowMeans(expm1(X[de$name, !inG])),
                    pct_cluster = 100 * Matrix::rowMeans(cnt[de$name, inG] > 0), pct_rest = 100 * Matrix::rowMeans(cnt[de$name, !inG] > 0))
    if (!is.null(pb)) { d$pseudobulk_logFC <- pb$lfc[match(d$gene, pb$name)]; d$pseudobulk_padj <- pb$adj_pval[match(d$gene, pb$name)] }
    d <- d[is.finite(d$logFC) & abs(d$logFC) < 100, ]
    minP <- min(d$padj[d$padj > 0], na.rm = TRUE); d$padj[d$padj == 0] <- minP; d$lg10p <- -log10(d$padj)
    d$A <- log2((d$avgExpr_cluster + d$avgExpr_rest) / 2 + 1e-3)
    d$significant <- d$padj < dgePadj & abs(d$logFC) > dgeLog2FC
    res[[k]] <- d[order(d$padj, -abs(d$logFC)), ]
    rk <- setNames(sign(d$logFC) * d$lg10p, d$gene); rk <- rk[!duplicated(names(rk))] + rnorm(length(rk), 0, 1e-6)
    gs <- c(setNames(cats, paste0("REF_", names(cats))), hall)
    fg <- fgsea(pathways = gs, stats = rk, minSize = 5, maxSize = 500, eps = 0)
    fg$cluster <- k; fg$leadingEdge <- vapply(fg$leadingEdge, paste, "", collapse = ", ")
    gsea[[k]] <- as.data.frame(fg)[order(fg$padj), ]
    message(sprintf("%s: %d cells, %d significant (up %d / down %d), %.1f min", k, sum(inG), sum(d$significant),
                    sum(d$significant & d$logFC > 0), sum(d$significant & d$logFC < 0), as.numeric(difftime(Sys.time(), t0, units = "mins"))))
}
dge <- do.call(rbind, res); fg <- do.call(rbind, gsea); rownames(dge) <- NULL; rownames(fg) <- NULL
saveRDS(list(dge = dge, fgsea = fg, params = list(minCells = dgeMinCells, padj = dgePadj, log2FC = dgeLog2FC, design = "~ group + sampleName")), objFN("dge_results"))
nSig <- dge %>% group_by(cluster) %>% summarise(tested = n(), up = sum(significant & logFC > 0), down = sum(significant & logFC < 0),
                                                pseudobulk_sig = sum(pseudobulk_padj < dgePadj, na.rm = TRUE)) %>% as.data.frame()
print(nSig); write.csv(nSig, file.path(reportTabDir, "dge_n_significant.csv"), row.names = FALSE)

## store in the bioLOGIC object (607: wide DGE table with contrast_i_ columns)
source("load.biologic.robj.R")
wide <- NULL
for (i in seq_along(clusters)) { k <- clusters[i]; d <- res[[k]]; tag <- paste0("contrast_", i, "_")
    nm <- paste0("DGE_", safe <- gsub("[^A-Za-z0-9]+", "_", k), "_vs_other_clusters")
    w <- data.frame(gene = d$gene, d$logFC, d$padj, d$lg10p); names(w)[2:4] <- substr(paste0(tag, c("logFC_", "padj_", "lg10p_"), nm), 1, 63)
    wide <- if (is.null(wide)) w else merge(wide, w, by = "gene", all = TRUE) }
Obio@dataTableList$dfDGEMA <- wide; Obio@dataTableList$dfDGEMAlong <- dge; Obio@dataTableList$dfDGEMAfgsea <- fg
source("save.biologic.robj.R")
