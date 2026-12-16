#!/bin/bash
#SBATCH --job-name=chimp_human_snps
#SBATCH --mem=50G
#SBATCH --time=2:00:00
#SBATCH --cpus-per-task=1
#SBATCH --ntasks=1
#SBATCH --nodes=1
#SBATCH --partition=compute
#SBATCH --array=1-22%22
#SBATCH --account=rohlfslab
#SBATCH --output=logs/%x_%A.out
#SBATCH --error=logs/%x_%A.err

# have this run through 1-22

module load bcftools
module load bedtools
LIFTOVER=/gpfs/projects/rohlfslab/software/liftover/liftOver

CHRN=$SLURM_ARRAY_TASK_ID

TEMP_DIR="/scratch/rohlfslab/abierly2/chimp_no_mask/tmp"
MODERN_SNP_DIR="/scratch/rohlfslab/abierly2/hmmix_files/snp_files"
MODERN_SNP_BCF="${MODERN_SNP_DIR}/chr${CHRN}.bcf"
REF_DIR="/projects/rohlfslab/abierly2/Rohlfs_Lab/references"
REF_CHIMP_FILE="${REF_DIR}/chimp/mPanTro3.pri.cur.20231122.fasta"
REF_MODERN_FILE="${REF_DIR}/1kgenome/chr${CHRN}.fa"
MODERN_SNP_BED="${TEMP_DIR}/chr${CHRN}.bed"
CHAIN_FILE="/scratch/rohlfslab/chm13_to_pantro.chain"
CHIMP_MAPPED="${TEMP_DIR}/chimp_mapped_chr${CHRN}.bed"
CHIMP_UNMAPPED="${TEMP_DIR}/chimp_unmapped_chr${CHRN}.bed"
SUMMARY_BAD_MAPPED="${TEMP_DIR}/map_summary.txt"
CHR_CONVERSION_TXT="${TEMP_DIR}/mPanTro3_v2.0.alias.txt"
GENOME_MASK="/scratch/rohlfslab/abierly2/hmmix_files/genome_masks/combined_mask.bed"
SPECIES_BASE_LOJ_BED="${TEMP_DIR}/chimp_chr${CHRN}_snps_loj.bed"

mkdir -p $TEMP_DIR
# make bed file with modern snp information to convert to chimp coordinates
# only query in regions within mask
# bcftools query -f "%CHROM\t%POS0\t%POS\t%ID" -R $GENOME_MASK $MODERN_SNP_BCF > $MODERN_SNP_BED
bcftools query -f "%CHROM\t%POS0\t%POS\t%ID" $MODERN_SNP_BCF > $MODERN_SNP_BED
awk -F'\t' '!seen[$1 FS $2 FS $3]++' "$MODERN_SNP_BED" > "${MODERN_SNP_BED}.tmp" && mv "${MODERN_SNP_BED}.tmp" "$MODERN_SNP_BED"

# liftover modern snps to chimp genome
$LIFTOVER -minMatch=1 $MODERN_SNP_BED $CHAIN_FILE $CHIMP_MAPPED $CHIMP_UNMAPPED

# change name convention of fasta file
# parallel problem
#sed -i 's/^>chr12_.*/>chr12a/; s/^>chr13_.*/>chr13b/; s/^\(>chr[0-9XY]*\)_.*/\1/' $REF_CHIMP_FILE
#samtools faidx $REF_CHIMP_FILE

#rm $MODERN_SNP_BED

# this is going to have a parallel problem
#awk -v chrn="${CHRN}" '{print $1}' $CHIMP_MAPPED \
#    | sort | uniq -c \
#    | awk -v chrn="$CHRN" '{print "chr" chrn, $0}' >> $SUMMARY_BAD_MAPPED

# i suspect this has to do with the name of the chr in the chimp vs
# for chimp data

# filter the chimp mapped SNPs to only include SNPs that match the higher structure
# if working on human chr2, this maps to both chr12a and chr13b in chimp genome
if [[ "$CHRN" == 2 ]]; then
    grep -E 'chr12a|chr13b' $CHIMP_MAPPED > "${CHIMP_MAPPED}.tmp"

else
    CHR_CHIMP=$(awk -v chrn="$CHRN" '$NF == "hsa"chrn {print $(NF-1)}' "/scratch/rohlfslab/abierly/mPanTro3_v2.0.alias.txt")
    grep -w "${CHR_CHIMP}" $CHIMP_MAPPED > "${CHIMP_MAPPED}.tmp"
fi
sort -k1,1 "${CHIMP_MAPPED}.tmp" > $CHIMP_MAPPED
rm "${CHIMP_MAPPED}.tmp"

bedtools getfasta -fi $REF_CHIMP_FILE -bed $CHIMP_MAPPED -name -tab \
    -fo "${TEMP_DIR}/chr${CHRN}_chimp_snps.fa.out"

# for modern data
#bedtools getfasta -fi $REF_MODERN_FILE -bed $MODERN_SNP_BED -name -tab \
#    -fo "${TEMP_DIR}/chr${CHRN}_modern_snps.fa.out"
awk -F'\t' 'BEGIN {OFS="\t"} split($1, a, "_") {print a[1],a[2]-1,a[2],$2}' "${TEMP_DIR}/chr${CHRN}_chimp_snps.fa.out" | \
    sort -k 1,1 -k2,2n > "${TEMP_DIR}/chr${CHRN}_intersect.bed.sorted"

bedtools intersect -a $MODERN_SNP_BED -b "${TEMP_DIR}/chr${CHRN}_intersect.bed.sorted" -loj > $SPECIES_BASE_LOJ_BED

# rm "${TEMP_DIR}/chr${CHRN}_chimp_snps.fa.out" "${TEMP_DIR}/chr${CHRN}_modern_snps.fa.out"
