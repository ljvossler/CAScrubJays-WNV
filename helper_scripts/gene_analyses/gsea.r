#!/usr/bin/env Rscript

# Load required packages, installing if necessary
required_packages <- c("clusterProfiler", "dplyr", "org.Hs.eg.db", "tidyr", "ggplot2", "msigdbr")
installed_packages <- rownames(installed.packages())

cat("Checking required packages...\n")
for (pkg in required_packages) {
  if (!(pkg %in% installed_packages)) {
    install.packages(pkg, repos = "http://cran.us.r-project.org")
  }
  library(pkg, character.only = TRUE)
}

cat("Parsing command-line arguments...\n")
# Parse command-line arguments
args <- commandArgs(trailingOnly = TRUE)
outdir <- args[1]
genelist <- args[2] # This should be a tab-separated file containing all genes in your organism including any stats of interest (composite FST/TD, RSB, XPEHH, etc).
                    # Should also have a column with mapped human gene ids
metric <- args[3] # Should match a column name of a stat in the file you want
key_type <- args[4] # usually always SYMBOL
pval <- as.numeric(args[5])
outname <- args[7]

genelist_df <- read.table(genelist, header=1, sep="\t")

metric_scores <- genelist_df[c("gene_name", metric)]

cat("Sorting input data...\n")

metric_scores_nona <- metric_scores %>% drop_na()

labeled_metric_scores <- metric_scores_nona[[2]]
names(labeled_metric_scores) <- metric_scores_nona[[1]]

sorted_metric_scores <- sort(labeled_metric_scores, decreasing=TRUE)
sorted_metric_scores <- sorted_metric_scores[!duplicated(names(sorted_metric_scores))]

cat("Performing gseGO analysis...\n")
ego2 <- gseGO(geneList     = sorted_metric_scores,
              OrgDb        = org.Hs.eg.db,
              ont          = "ALL",
              minGSSize    = 100,
              maxGSSize    = 100000,
              pvalueCutoff = p_val,
              keyType       = key_type,
              scoreType    = "std")


cat("Performing MSigDB GSEA...\n")
H_t2g <- msigdbr(species = "Homo sapiens", collection = "H") |>
  dplyr::select(gs_name, gene_symbol)
em_H <- GSEA(sorted_metric_scores, TERM2GENE = H_t2g, pvalueCutoff = p_val)

C3_t2g <- msigdbr(species = "Homo sapiens", collection = "C3") |>
  dplyr::select(gs_name, gene_symbol)
em_C3 <- GSEA(sorted_metric_scores, TERM2GENE = C3_t2g, pvalueCutoff = p_val)

C5_t2g <- msigdbr(species = "Homo sapiens", collection = "C5") |>
  dplyr::select(gs_name, gene_symbol)
em_C5 <- GSEA(sorted_metric_scores, TERM2GENE = C5_t2g, pvalueCutoff = p_val)

C7_t2g <- msigdbr(species = "Homo sapiens", collection = "C7") |>
  dplyr::select(gs_name, gene_symbol)
em_C7 <- GSEA(sorted_metric_scores, TERM2GENE = C7_t2g, pvalueCutoff = p_val)


cat("Saving outputs to file...\n")
ego2_df <- as.data.frame(ego2)
write.table(ego2_df, file = paste0(outdir, "/" , outname, "_gseGO.tsv"), sep = '\t')

emH_df <- as.data.frame(em_H)
write.table(emH_df, file = paste0(outdir, "/" , outname, "_emH.tsv"), sep = '\t')

emC3_df <- as.data.frame(em_C3)
write.table(emC3_df, file = paste0(outdir, "/" , outname, "_emC3.tsv"), sep = '\t')

emC5_df <- as.data.frame(em_C5)
write.table(emC5_df, file = paste0(outdir, "/" , outname, "_emC5.tsv"), sep = '\t')

emC7_df <- as.data.frame(em_C7)
write.table(emC7_df, file = paste0(outdir, "/" , outname, "_emC7.tsv"), sep = '\t')

cat("DONE!\n")