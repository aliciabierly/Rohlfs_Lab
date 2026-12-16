#!/bin/bash
#SBATCH --job-name=create_outgroup
#SBATCH --mem=5G
#SBATCH --time=5:00:00
#SBATCH --cpus-per-task=1
#SBATCH --ntasks=1
#SBATCH --nodes=1
#SBATCH --partition=compute
#SBATCH --array=1-11
#SBATCH --account=rohlfslab
#SBATCH --output=logs/%x_%a.out
#SBATCH --error=logs/%x_%a.err

module load bcftools
module load miniconda3
module load bedtools
module load parallel
module load vcftools

OUTDIR=$1
cd "${OUTDIR}/tmp"

HMMIX_INFODIR="/scratch/rohlfslab/abierly2/hmmix_files"
SAMPLE_JSON="${HMMIX_INFODIR}/sample_info/individuals.json"
GENOME_BED="${HMMIX_INFODIR}/genome_masks/combined_mask.bed"

CHR_N1=$((SLURM_ARRAY_TASK_ID*2-1))
CHR_N2=$((SLURM_ARRAY_TASK_ID*2))

echo "${CHR_N1} and ${CHR_N2}"
SNPDIR="${HMMIX_INFODIR}/snp_files"
CHR_FILE1="${SNPDIR}/chr${CHR_N1}.bcf"
CHR_FILE2="${SNPDIR}/chr${CHR_N2}.bcf"
OUTGROUP="${OUTDIR}/tmp/outgroup_chr${CHR_N1}_chr${CHR_N2}.txt"
MUTATIONRATE="${OUTDIR}/tmp/mutationrate_chr${CHR_N1}_chr${CHR_N2}.bed"

echo $CHR_FILE1

hmmix create_outgroup -ind=$SAMPLE_JSON -vcf=$CHR_FILE1,$CHR_FILE2 -weights=$GENOME_BED -out=$OUTGROUP
hmmix mutation_rate -outgroup=$OUTGROUP -weights=$GENOME_BED -window=1000000 -out=$MUTATIONRATE
hmmix create_ingroup  -ind=$SAMPLE_JSON -vcf=$CHR_FILE1,$CHR_FILE2 -weights=$GENOME_BED -out="obs_chr${CHR_N1}_chr${CHR_N2}" -outgroup=$OUTGROUP
