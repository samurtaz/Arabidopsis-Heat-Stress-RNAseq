#!/bin/bash
#SBATCH --cpus-per-task=8
#SBATCH --mem=32G
#SBATCH -t 0-04:00:00
#SBATCH -o index_%j.out
source /project/stuckert/samurtaz/project/config.sh
cd $PROJ
mkdir -p star_index
$STAR --runMode genomeGenerate \
     --runThreadN 8 \
     --genomeDir $PROJ/star_index \
     --genomeFastaFiles $GENOME \
     --sjdbGTFfile $GFF \
     --sjdbGTFtagExonParentTranscript Parent \
     --sjdbGTFfeatureExon exon \
     --sjdbOverhang 100 \
     --genomeSAindexNbases 12
