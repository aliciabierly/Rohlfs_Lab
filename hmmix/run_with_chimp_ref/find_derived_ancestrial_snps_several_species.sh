#!/bin/bash
#SBATCH --job-name=species_snps
#SBATCH --mem=80G
#SBATCH --time=2:00:00
#SBATCH --cpus-per-task=1
#SBATCH --ntasks=1
#SBATCH --nodes=1
#SBATCH --array=1-22%22
#SBATCH --partition=compute
#SBATCH --account=rohlfslab
#SBATCH --output=logs/%x_%A.out
#SBATCH --error=logs/%x_%A.err

OUTDIR_MAIN=$1
SPECIES=$2
SPECIES_REF=$3
CHAIN_FILE=$4

module load bcftools
module load bedtools
LIFTOVER=/gpfs/projects/rohlfslab/software/liftover/liftOver
CHRN=$SLURM_ARRAY_TASK_ID

TEMP_DIR="${OUTDIR_MAIN}/${SPECIES}/tmp"
MODERN_SNP_DIR="/scratch/rohlfslab/abierly2/hmmix_files/snp_files"
MODERN_SNP_BCF="${MODERN_SNP_DIR}/chr${CHRN}.bcf"
MODERN_SNP_BED="${TEMP_DIR}/modern_chr${CHRN}_snps.bed"
SPECIES_MAPPED="${TEMP_DIR}/${SPECIES}_chr${CHRN}_mapped.bed"
SPECIES_UNMAPPED="${TEMP_DIR}/${SPECIES}_chr${CHRN}_unmapped.bed"
GENOME_MASK="/scratch/rohlfslab/abierly2/hmmix_files/genome_masks/combined_mask.bed"
SPECIES_BASE_BED="${TEMP_DIR}/${SPECIES}_chr${CHRN}_snps.bed"
SPECIES_BASE_LOJ_BED="${OUTDIR_MAIN}/${SPECIES}_chr${CHRN}_snps_loj.bed"
mkdir -p "${TEMP_DIR}"

# only filter within the mask -- this is because hmmix only considers snps within these
# regions. also filter for only SNPs at different positions. We do not need repeats of the same SNP pos
# bcftools query -f "%CHROM\t%POS0\t%POS\t%ID" $MODERN_SNP_BCF -R $GENOME_MASK > $MODERN_SNP_BED
bcftools query -f "%CHROM\t%POS0\t%POS\t%ID" $MODERN_SNP_BCF > $MODERN_SNP_BED
awk -F'\t' '!seen[$1 FS $2 FS $3]++' "$MODERN_SNP_BED" > "${MODERN_SNP_BED}.tmp" && mv "${MODERN_SNP_BED}.tmp" "$MODERN_SNP_BED"

# run liftover + filter mapped regions: we only want where we are confident in the liftover
# to do this look at each line and find where the human chromosome matches the mapped
# regions we would expect to see. exception for chr2 where it maps to chr12a/chr2a and chr13b/chr2b
$LIFTOVER -minMatch=1 $MODERN_SNP_BED $CHAIN_FILE $SPECIES_MAPPED $SPECIES_UNMAPPED
if [[ ("$CHRN" == 5 || "$CHRN" == 17) && "$SPECIES" == "gorilla" ]]; then
    # human chr5 and chr17 map to chr19 in gorillas
    awk -F'\t' '
        { split($1, a, "_")
          if (a[3] == "hsa5x17" || a[3] == "hsa17x5") print $0
        }
    ' "$SPECIES_MAPPED" > "${SPECIES_MAPPED}.filtered"
elif [[ "$CHRN" != 2 ]]; then
    # human chromsomes that are not 2 map to one chromosome
    awk -F'\t' -v chr="hsa${CHRN}" '
        { split($1, a, "_")
          if (a[3] == chr) print $0
        }
    ' "$SPECIES_MAPPED" > "${SPECIES_MAPPED}.filtered"
else
    awk -F'\t' '
        { split($1, a, "_")
          if (a[3] == "hsa2a" || a[3] == "hsa2b") print $0
        }
    ' "$SPECIES_MAPPED" > "${SPECIES_MAPPED}.filtered"
fi

bedtools getfasta -fi $SPECIES_REF -bed "${SPECIES_MAPPED}.filtered" -name -tab \
    -fo $SPECIES_BASE_BED

sort -k1,1 $SPECIES_BASE_BED > "${SPECIES_BASE_BED}.sorted"

awk -F'\t' 'BEGIN {OFS="\t"} split($1, a, "_") {print a[1],a[2]-1,a[2],$2}' "${SPECIES_BASE_BED}.sorted" > "${TEMP_DIR}/chr${CHRN}_intersect.bed"
sort -k 1,1 -k2,2n "${TEMP_DIR}/chr${CHRN}_intersect.bed" > "${TEMP_DIR}/chr${CHRN}_intersect.bed.sorted"

bedtools intersect -a $MODERN_SNP_BED -b "${TEMP_DIR}/chr${CHRN}_intersect.bed.sorted" -loj > $SPECIES_BASE_LOJ_BED

# make a file to run through each of the species like this

# sbatch ./find_derived_ancestrial_chimp_modern_ref_all_at_once.sh 
# /scratch/rohlfslab/abierly2/species_bases 
# chimp 
# /projects/rohlfslab/abierly2/Rohlfs_Lab/references/chimp/mPanTro3.pri.cur.20231122.fasta 
# /scratch/rohlfslab/chm13_to_pantro.chain
