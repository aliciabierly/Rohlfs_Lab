#!/bin/bash
#SBATCH --job-name=fix_ancestry_files
#SBATCH --mem=5G
#SBATCH --time=5:00:00
#SBATCH --cpus-per-task=1
#SBATCH --ntasks=1
#SBATCH --nodes=1
#SBATCH --partition=compute
#SBATCH --account=rohlfslab
#SBATCH --array=1-22
#SBATCH --output=logs/%x.out
#SBATCH --error=logs/%x.err

module load bcftools

MAIN_DIR="/scratch/rohlfslab/abierly2/archaic_vcf"
DEN_DIR="${MAIN_DIR}/altai_Denisovan/chm13"
NEAN_DIR="${MAIN_DIR}/altai_Neanderthal/chm13"

CHR_N=${SLURM_ARRAY_TASK_ID}
DENISOVAN="${DEN_DIR}/denisovan.chm13.chr${CHR_N}.vcf.gz"
NEANDERTHAL="${NEAN_DIR}/neanderthal.chm13.chr${CHR_N}.vcf.gz"

bcftools view -v snps -Oz -o "${DENISOVAN%.vcf.gz}.snps.vcf.gz" "$DENISOVAN"
bcftools index -f "${DENISOVAN%.vcf.gz}.snps.vcf.gz"

bcftools view -v snps -Oz -o "${NEANDERTHAL%.vcf.gz}.snps.vcf.gz" "$NEANDERTHAL"
bcftools index -f "${NEANDERTHAL%.vcf.gz}.snps.vcf.gz"

vcf-merge "${DENISOVAN%.vcf.gz}.snps.vcf.gz" "${NEANDERTHAL%.vcf.gz}.snps.vcf.gz" | gzip -c > "${MAIN_DIR}/archaic_merged_chr{CHR_N}.vcf.gz"
