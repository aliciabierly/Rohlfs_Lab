#!/bin/bash

CHROM=$1
START=$2
END=$3
HAPN=$4
SAMPLE=$5
BCF_FILE=$6

bcftools query -r $CHROM:$START-$END -s $SAMPLE -f "[%TGT]\t[%AA]" $BCF_FILE | \
awk -F'\t' -v hapn="$HAPN" '
    $2 != "N" && $2 != "." {total++; split($1, arr, "|");
    if (arr[hapn] == $2) matches++}
    END {print matches, "\t", total}
'
