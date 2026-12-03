# Heat Stress and HSFA1b Overexpression in Arabidopsis thaliana: RNA-seq Analysis

Course: BIOL 4324 Bioinformatics

Author: Syed Murtaza

## Biological question
Which genes in Arabidopsis thaliana leaves are expressed differently under heat
stress compared with non-stress conditions, and how does overexpression of the
transcription factor HSFA1b change that response?

## Data
- Source: NCBI BioProject PRJNA339001
- 12 SRA runs: SRR4033018 to SRR4033029, paired-end, Illumina HiSeq 2000
- 4 groups with 3 samples each:
  - wild type, heat stress (SRR4033018 to SRR4033020)
  - wild type, no stress (SRR4033021 to SRR4033023)
  - HSFA1b overexpressor, no stress (SRR4033024 to SRR4033026)
  - HSFA1b overexpressor, heat stress (SRR4033027 to SRR4033029)
- Read length is 2x101 for 7 runs and 2x51 for 5 runs
- See sample_table.tsv

## Reference
TAIR10.1 genome and annotation (NCBI RefSeq GCF_000001735.4)

## Software and versions
SRA Toolkit 3.4.1, FastQC v0.13.0, fastp 1.4.0, STAR 2.7.11b, HTSeq 2.1.2,
Conda 26.5.3 (environment for R, DESeq2, and ggplot2), OpenJDK 25.0.4, R 4.5.3, DESeq2 1.50.2, ggplot2 4.0.3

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
- Read length and genotype overlap, so they cannot be separated.

## Results
- 93.87% to 97.88% of reads mapped uniquely (results/mapping_rates.txt)
- Wild type, heat vs control: 238 genes up and 2 down (more than 4-fold, adjusted p < 0.05)
- Overexpressor, heat vs control: 56 genes up and 4 down
- Overexpressor vs wild type without stress: 142 genes up and 4 down
- 90 of those 142 genes are also raised by heat in wild type
- Figures: results/pca_all_samples.png and results/top5_WT_heat_genes.png
- Tables: results/results_*.csv
- DESeq2 output: results/project_output.txt
- Count table: results/gene.table.clean.tsv
