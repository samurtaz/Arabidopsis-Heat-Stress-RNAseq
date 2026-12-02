#!/bin/bash
#SBATCH --cpus-per-task=8
#SBATCH --mem=32G
#SBATCH -t 0-14:00:00
#SBATCH -o pipeline_%j.out
source /project/stuckert/samurtaz/project/config.sh
module load java/25.0.4
if ! command -v java > /dev/null; then echo "NO JAVA FOUND - stopping"; exit 1; fi
HTSEQ=/project/stuckert/samurtaz/.local/bin/htseq-count
cd $PROJ
mkdir -p reads qc_raw qc_trimmed trimmed align counts

for acc in $RUNS
do
  if [ -s counts/${acc}.sam.gene.counts ]; then echo "$acc already done, skipping"; continue; fi
  echo "=== $acc ==="
  rm -rf reads/${acc}* trimmed/${acc}* align/${acc}.*

  # download reads
  cd $PROJ/reads
  prefetch $acc
  fasterq-dump $acc
  rm -rf $acc
  cd $PROJ

  # QC of raw reads
  $FASTQC -t 4 --outdir qc_raw reads/${acc}_1.fastq reads/${acc}_2.fastq

  # trim reads
  $FASTP -i reads/${acc}_1.fastq -I reads/${acc}_2.fastq \
         -o trimmed/${acc}_1.trim.fastq -O trimmed/${acc}_2.trim.fastq \
         -h trimmed/${acc}.html -j trimmed/${acc}.json
  rm reads/${acc}_1.fastq reads/${acc}_2.fastq

  # QC of trimmed reads
  $FASTQC -t 4 --outdir qc_trimmed trimmed/${acc}_1.trim.fastq trimmed/${acc}_2.trim.fastq

  # align to the genome
  $STAR --runMode alignReads \
       --runThreadN 8 \
       --genomeDir $PROJ/star_index \
       --readFilesIn trimmed/${acc}_1.trim.fastq trimmed/${acc}_2.trim.fastq \
       --readFilesCommand cat \
       --outSAMtype BAM Unsorted \
       --outFileNamePrefix align/${acc}.
  rm trimmed/${acc}_1.trim.fastq trimmed/${acc}_2.trim.fastq

  # count reads per gene
  $HTSEQ -f bam \
     -t exon \
     -i Parent \
     -s no \
     -r name \
     align/${acc}.Aligned.out.bam \
     $PROJ/genome/exons.gff \
     > counts/${acc}.sam.gene.counts

  if [ ! -s counts/${acc}.sam.gene.counts ]; then echo "COUNT FAILED for $acc"; exit 1; fi
  # free up disk space
  rm align/${acc}.Aligned.out.bam
done
echo "ALL DONE"
