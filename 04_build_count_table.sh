#!/bin/bash
cd /project/stuckert/samurtaz/project/counts
count=1
for counts in *.sam.gene.counts
do
if [ $count -eq 1 ]
then
printf "gene\t$(echo $counts)\n" > gene.table.tsv
cat $counts >> gene.table.tsv
((count++))
else
printf "\t$(echo $counts)\n" > tmp
awk '{print $2}' $counts >> tmp
paste gene.table.tsv tmp > tmp2
mv tmp2 gene.table.tsv
fi
done
grep -v "^__" gene.table.tsv > gene.table.clean.tsv
cp gene.table.clean.tsv /project/stuckert/samurtaz/project/
