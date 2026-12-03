library(DESeq2)
library(ggplot2)

counts_matrix <- read.table("gene.table.clean.tsv", header = TRUE, sep = "", row.names = 1)
counts_matrix <- counts_matrix[!grepl("^__", rownames(counts_matrix)), ]
dim(counts_matrix)
print(colnames(counts_matrix))

colData <- data.frame(
  genotype = factor(c("WT","WT","WT","WT","WT","WT","OE","OE","OE","OE","OE","OE")),
  treatment = factor(c("heat","heat","heat","control","control","control","control","control","control","heat","heat","heat")),
  row.names = colnames(counts_matrix)
)
colData$group <- factor(paste(colData$genotype, colData$treatment, sep = "_"))
print(colData)

dds <- DESeqDataSetFromMatrix(countData = counts_matrix, colData = colData, design = ~ group)
dds <- DESeq(dds)

vsd <- varianceStabilizingTransformation(dds, blind = FALSE)
pca_plot <- plotPCA(vsd, intgroup = c("genotype", "treatment"))
print(pca_plot)
ggsave("pca_all_samples.png", pca_plot, width = 7, height = 5, dpi = 300)
pcaData <- plotPCA(vsd, intgroup = c("genotype", "treatment"), returnData = TRUE)
print(pcaData)
print(attr(pcaData, "percentVar"))

res_WT <- results(dds, contrast = c("group", "WT_heat", "WT_control"), alpha = 0.05, lfcThreshold = 2)
summary(res_WT)
res_OE <- results(dds, contrast = c("group", "OE_heat", "OE_control"), alpha = 0.05, lfcThreshold = 2)
summary(res_OE)
res_heat <- results(dds, contrast = c("group", "OE_heat", "WT_heat"), alpha = 0.05, lfcThreshold = 1)
summary(res_heat)
res_ctrl <- results(dds, contrast = c("group", "OE_control", "WT_control"), alpha = 0.05, lfcThreshold = 1)
summary(res_ctrl)

sigWT <- rownames(subset(res_WT, padj < 0.05))
sigOE <- rownames(subset(res_OE, padj < 0.05))
length(sigWT)
length(sigOE)
length(intersect(sigWT, sigOE))

res_WT_sort <- res_WT[order(res_WT$padj), ]
head(res_WT_sort, 10)
res_OE_sort <- res_OE[order(res_OE$padj), ]
head(res_OE_sort, 10)

write.csv(as.data.frame(res_WT_sort), "results_WT_heat_vs_control.csv")
write.csv(as.data.frame(res_OE_sort), "results_OE_heat_vs_control.csv")
write.csv(as.data.frame(res_heat[order(res_heat$padj), ]), "results_OE_vs_WT_heat.csv")
write.csv(as.data.frame(res_ctrl[order(res_ctrl$padj), ]), "results_OE_vs_WT_control.csv")

top5 <- rownames(head(res_WT_sort, 5))
top5
png("top5_WT_heat_genes.png", width = 2400, height = 1600, res = 300)
par(mfrow = c(2, 3))
for (g in top5) plotCounts(dds, gene = g, intgroup = "group", main = g)
dev.off()
