library(ggplot2)
library(rehh)
library(vcfR)
library(data.table)

# Should be run per-population for calculation of iHS

cat("Parsing command-line arguments...\n")
args <- commandArgs(trailingOnly = TRUE)
wgscan1 <- args[1]
wgscan2 <- args[2]
outdir <- args[3]
pop1 <- args[4]
pop2 <- args[5]

options(scipen = 999)

wgscan1_df <- read.table(file = wgscan1, sep = "\t", header=1)
wgscan2_df <- read.table(file = wgscan2, sep = "\t", header=1)

# calculate genome-wide iHS values for each population
cat("calculating iHS...\n")
wgs_ihs_pop1 <- ihh2ihs(wgscan1_df)
wgs_ihs_pop2 <- ihh2ihs(wgscan2_df)

pop1_ihs_nona <- na.omit(wgs_ihs_pop1$ihs)
pop2_ihs_nona <- na.omit(wgs_ihs_pop2$ihs)
fwrite(pop1_ihs_nona, file = paste0(outdir, "/", pop1, "_ihs_allsites.tsv"), sep = "\t", row.names = FALSE)
fwrite(pop2_ihs_nona, file = paste0(outdir, "/", pop2, "_ihs_allsites.tsv"), sep = "\t", row.names = FALSE)

# calculate rsb between two populations
cat("calculating RSB...\n")
rsb_pop1_pop2 <- ines2rsb(scan_pop1 = wgscan1_df,
                        scan_pop2 = wgscan2_df,
                        popname1 = pop1,
                        popname2 = pop2)

rsb_nona <- na.omit(rsb_pop1_pop2)
fwrite(rsb_nona, file = paste0(outdir, "/", pop1, "_", pop2, "_rsb_allsites.tsv"), sep = "\t", row.names = FALSE)

# calculate xp-ehh between two populations
cat("calculating XP-EHH...\n")
xpehh_pop1_pop2 <- ies2xpehh(scan_pop1 =  wgscan1_df,
                           scan_pop2 =  wgscan2_df,
                           popname1 = pop1,
                           popname2 = pop2)

xpehh_nona <- na.omit(xpehh_pop1_pop2)
fwrite(xpehh_nona, file = paste0(outdir, "/", pop1, "_", pop2, "_xpehh_allsites.tsv"), sep = "\t", row.names = FALSE)

# Plot pairwise statistics

cat("Plotting RSB vs XP-EHH...\n")
png("rsb_vs_xpehh.png", width = 800, height = 600, res = 100)
plot(rsb_pop1_pop2[, paste0("RSB_", pop1, "_", pop2)],
     xpehh_pop1_pop2[, paste0("XPEHH_", pop1, "_", pop2)],
     xlab = "Rsb",
     ylab = "XP-EHH",
     pch = ".",
     xlim = c(-7.5, 7.5),
     ylim = c(-7.5, 7.5))
# add dashed diagonal
abline(a = 0, b = 1, lty = 2)
dev.off()

cat("Manhattan Plotting iHS...\n")

png(paste0("ihs_manhattan_", pop1, ".png"), width = 800, height = 600, res = 100)
manhattanplot(wgs_ihs_pop1, main = paste0(pop1, " iHS"))
dev.off()
png(paste0("ihs_manhattan_", pop2, ".png"), width = 800, height = 600, res = 100)
manhattanplot(wgs_ihs_pop2, main = paste0(pop2,  " iHS"))
dev.off()
png(paste0("ihs_manhattan_pval_", pop1, ".png"), width = 800, height = 600, res = 100)
manhattanplot(wgs_ihs_pop1, main = paste0(pop1, " iHS P-Values"), pval=TRUE)
dev.off()
png(paste0("ihs_manhattan_pval_", pop2, ".png"), width = 800, height = 600, res = 100)
manhattanplot(wgs_ihs_pop2, main = paste0(pop2, " iHS P-Values"), pval=TRUE)
dev.off()


cat("Manhattan Plotting Rsb...\n")

png(paste0("rsb_manhattan.png"), width = 800, height = 600, res = 100)
manhattanplot(rsb_pop1_pop2, main = paste0("Pairwise Rsb "), pval=TRUE)
dev.off()
png(paste0("rsb_manhattan_pval.png"), width = 800, height = 600, res = 100)
manhattanplot(rsb_pop1_pop2, main = paste0("P-Value of Pairwise Rsb "), pval=TRUE)
dev.off()

cat("Manhattan Plotting XP-EHH...\n")

png(paste0("xpehh_manhattan.png"), width = 800, height = 600, res = 100)
manhattanplot(xpehh_pop1_pop2, main = paste0("Pairwise XP-EHH"), pval=TRUE)
dev.off()
png(paste0("xpehh_manhattan_pval.png"), width = 800, height = 600, res = 100)
manhattanplot(xpehh_pop1_pop2, main = paste0("P-Value of Pairwise XP-EHH"), pval=TRUE)
dev.off()

cat("DONE!...\n")
