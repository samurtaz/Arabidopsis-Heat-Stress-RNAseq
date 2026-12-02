#!/bin/bash
# Record of setup commands typed by hand. Not meant to be run as one script.
# Reads are downloaded inside 02_pipeline.sh with prefetch and fasterq-dump.

# 1. SRA Toolkit
# wget https://ftp-trace.ncbi.nlm.nih.gov/sra/sdk/current/sratoolkit.current-ubuntu64.tar.gz
# tar -xzf sratoolkit.current-ubuntu64.tar.gz

# 2. Reference genome and annotation (TAIR10.1, GCF_000001735.4)
# mkdir -p genome
# cd genome
# wget https://ftp.ncbi.nlm.nih.gov/genomes/all/GCF/000/001/735/GCF_000001735.4_TAIR10.1/GCF_000001735.4_TAIR10.1_genomic.fna.gz
# wget https://ftp.ncbi.nlm.nih.gov/genomes/all/GCF/000/001/735/GCF_000001735.4_TAIR10.1/GCF_000001735.4_TAIR10.1_genomic.gff.gz
# gunzip -f *.gz
# cd ..

# 3. Keep only exon lines that have a Parent attribute
# (htseq-count stopped at an exon line with no Parent)
# awk -F'\t' '$3=="exon" && $9 ~ /Parent=/' genome/GCF_000001735.4_TAIR10.1_genomic.gff > genome/exons.gff
