# Heat Stress RNA-seq in Arabidopsis thaliana

Course: BIOL 4324 Bioinformatics

Author: Syed Murtaza

## Biological question
Which genes in wild-type Arabidopsis thaliana leaves change their
expression after heat stress?

## Data
- Source: NCBI BioProject PRJNA339001
- 12 SRA runs: SRR4033018 to SRR4033029
- Wild-type Col-0 leaves, paired-end, Illumina HiSeq 2000
- 6 heat stress samples and 6 no stress samples
- Read length is 2x101 for 7 runs and 2x51 for 5 runs
- See sample_table.tsv

## Reference
TAIR10.1 genome and annotation (NCBI RefSeq GCF_000001735.4)

## Software and versions
SRA Toolkit 3.4.1, FastQC v0.13.0, fastp 1.4.0, STAR 2.7.11b,
HTSeq 2.1.2, OpenJDK 25.0.4, R 4.5.3, DESeq2 1.50.2, ggplot2 4.0.3

## Workbook: how to run the project
All steps ran on the Sabine cluster. Edit the paths in config.sh first.

1. Run the commands in 00_setup_and_download.sh by hand.
2. sbatch 01_index.sh (builds the STAR index)
3. sbatch 02_pipeline.sh (downloads reads, runs QC, trims, aligns, counts)
4. bash 04_build_count_table.sh (joins the 12 count files into gene.table.clean.tsv)
5. Rscript project_deseq2.R > project_output.txt 2>&1

03_fastqc.sh makes FastQC reports for a single sample.

## Notes
- Reads are downloaded inside 02_pipeline.sh with prefetch and fasterq-dump.
- Large files (reads, BAM files, genome, index) are not in this repository.
- Gene IDs are transcript IDs because HTSeq counted by the Parent attribute.
- Library strandedness was unknown, so HTSeq used -s no.
- Read length may be a batch effect. The PCA plot is colored by read length.

## Results
- 93.87% to 97.88% of reads mapped uniquely (results/mapping_rates.txt)
- 44 genes up and 1 gene down in heat (more than 4-fold, adjusted p < 0.05)
- Top gene: HSFA7B (AT3G63350)
- Figures: results/pca_heat_vs_control.png and results/top5_heat_genes.png
- DESeq2 output: results/project_output.txt
- Count table: results/gene.table.clean.tsv

## Paper
To be added.
