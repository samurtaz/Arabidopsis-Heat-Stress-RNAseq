#!/bin/bash
#SBATCH --cpus-per-task=4
#SBATCH --mem=16G
#SBATCH -t 0-04:00:00
#SBATCH -o fastqc_%j.out
source /project/stuckert/samurtaz/project/config.sh
module load java/25.0.4
if ! command -v java > /dev/null; then echo "NO JAVA FOUND - stopping"; exit 1; fi
java -version

# runs that still need FastQC reports (add more run IDs here if needed)
QCRUNS="SRR4033018"

cd $PROJ
mkdir -p reads_qc qc_raw qc_trimmed trimmed_qc

for acc in $QCRUNS
do
  if [ -s qc_trimmed/${acc}_2.trim_fastqc.html ]; then echo "$acc QC already done, skipping"; continue; fi
  echo "=== $acc ==="
  rm -rf reads_qc/${acc}* trimmed_qc/${acc}*

  # download reads
  cd $PROJ/reads_qc
  prefetch $acc
  fasterq-dump $acc
  rm -rf $acc
  cd $PROJ

  # FastQC of raw reads
  $FASTQC -t 4 --outdir qc_raw reads_qc/${acc}_1.fastq reads_qc/${acc}_2.fastq

  # trim reads (same fastp command as the pipeline; the report goes to trimmed_qc)
  $FASTP -i reads_qc/${acc}_1.fastq -I reads_qc/${acc}_2.fastq \
         -o trimmed_qc/${acc}_1.trim.fastq -O trimmed_qc/${acc}_2.trim.fastq \
         -h trimmed_qc/${acc}.html -j trimmed_qc/${acc}.json
  rm reads_qc/${acc}_1.fastq reads_qc/${acc}_2.fastq

  # FastQC of trimmed reads
  $FASTQC -t 4 --outdir qc_trimmed trimmed_qc/${acc}_1.trim.fastq trimmed_qc/${acc}_2.trim.fastq
  rm trimmed_qc/${acc}_1.trim.fastq trimmed_qc/${acc}_2.trim.fastq
done
echo "ALL DONE"
