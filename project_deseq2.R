library(DESeq2)
library(ggplot2)

counts_matrix <- read.table("gene.table.clean.tsv", header = TRUE, sep = "", row.names = 1)
counts_matrix <- counts_matrix[!grepl("^__", rownames(counts_matrix)), ]
dim(counts_matrix)
print(colnames(counts_matrix))

colData <- data.frame(
  treatment = factor(c("heat", "heat", "heat", "control", "control", "control", "control", "control", "control", "heat", "heat", "heat")),
  readlength = factor(c("101", "101", "101", "101", "101", "101", "51", "51", "101", "51", "51", "51")),
  row.names = colnames(counts_matrix)
)

dds <- DESeqDataSetFromMatrix(countData = counts_matrix, colData = colData, design = ~ treatment)
dds <- DESeq(dds)
res <- results(dds)
res

vsd <- varianceStabilizingTransformation(dds, blind = FALSE)
pca_plot <- plotPCA(vsd, intgroup = c("treatment", "readlength"))
print(pca_plot)
ggsave("pca_heat_vs_control.png", pca_plot, width = 7, height = 5, dpi = 300)
pcaData <- plotPCA(vsd, intgroup = c("treatment", "readlength"), returnData = TRUE)
print(pcaData)
print(attr(pcaData, "percentVar"))

filt.res <- results(dds, alpha = 0.05, lfcThreshold = 2)
summary(filt.res)

filt.res.sort <- filt.res[order(filt.res$log2FoldChange, decreasing = TRUE), ]
head(filt.res.sort)

top5 <- rownames(head(filt.res.sort, 5))
top5
png("top5_heat_genes.png", width = 2400, height = 1600, res = 300)
par(mfrow = c(2, 3))
for (g in top5) plotCounts(dds, gene = g, intgroup = "treatment", main = g)
dev.off()

