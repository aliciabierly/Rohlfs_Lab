#!/bin/bash
#SBATCH --job-name=chimp_human_snps
#SBATCH --mem=1G
#SBATCH --time=2:00:00
#SBATCH --cpus-per-task=1
#SBATCH --ntasks=1
#SBATCH --nodes=1
#SBATCH --partition=compute
#SBATCH --array=1-1
#SBATCH --account=rohlfslab
#SBATCH --output=logs/%x_%A.out
#SBATCH --error=logs/%x_%A.err

# have this run through 1-22

module load bcftools
module load bedtools
LIFTOVER=/gpfs/projects/rohlfslab/software/liftover/liftOver

CHRN=$SLURM_ARRAY_TASK_ID

TEMP_DIR="/scratch/rohlfslab/abierly2/hmmix_files/tmp"
MODERN_SNP_DIR="/scratch/rohlfslab/abierly2/hmmix_files/snp_files"
MODERN_SNP_BCF="${MODERN_SNP_DIR}/chr${CHRN}.bcf"
REF_DIR="/projects/rohlfslab/abierly2/Rohlfs_Lab/references"
REF_CHIMP_FILE="${REF_DIR}/chimp/chimp_file.fasta"
REF_MODERN_FILE="${REF_DIR}/1kgenome/chr${CHRN}.fa"
MODERN_SNP_BED="${TEMP_DIR}/chr${CHRN}.bed"
CHAIN_FILE="/scratch/rohlfslab/chm13_to_pantro.chain"
CHIMP_MAPPED="${TEMP_DIR}/chimp_mapped_chr${CHRN}.bed"
CHIMP_UNMAPPED="${TEMP_DIR}/chimp_unmapped_chr${CHRN}.bed"

mkdir -p $TEMP_DIR
# make temp bed file with modern snp information to convert to chimp coordinates
bcftools query -f "%CHROM\t%POS0\t%POS\t%ID" $MODERN_SNP_BCF > $MODERN_SNP_BED

$LIFTOVER -minMatch=1 $MODERN_SNP_BED $CHAIN_FILE $CHIMP_MAPPED $CHIMP_UNMAPPED

bedtools getfasta -fi $REF_CHIMP_FILE -bed $CHIMP_MAPPED -s -name \
    -fo "${TEMP_DIR}/chr${CHRN}_chimp_snps.fa.out"
