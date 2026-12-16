#!/bin/bash
#SBATCH --job-name=index_file
#SBATCH --mem=50G
#SBATCH --time=5:00:00
#SBATCH --cpus-per-task=1
#SBATCH --ntasks=1
#SBATCH --nodes=1
#SBATCH --partition=compute
#SBATCH --array=1-11%11
#SBATCH --account=rohlfslab
#SBATCH --output=logs/index_%A_%a.out
#SBATCH --error=logs/index_%A_%a.err

module load bcftools
module load miniconda3
module load bedtools
module load parallel
module load vcftools

OUTDIR="/scratch/rohlfslab/abierly2/hmmix_chimp"
INDIR="/scratch/rohlfslab/abierly2/hmmix"
SAMPLE_JSON="${INDIR}/individuals.json"
GENOME_BED="${INDIR}/all_genome.bed"
REF_DIR="/projects/rohlfslab/abierly2/Rohlfs_Lab/references"
REDUE_REF="${OUTDIR}/tmp/converted_arachaic.fasta"

CHR_N1=$((SLURM_ARRAY_TASK_ID*2-1))
CHR_N2=$((SLURM_ARRAY_TASK_ID*2))

echo "${CHR_N1} and ${CHR_N2}"
CHR_FILE1="${INDIR}/chr${CHR_N1}.bcf"
CHR_FILE2="${INDIR}/chr${CHR_N2}.bcf"
ARCHAIC_REF1="${REF_DIR}/chimp/chr${CHR_N1}.fa"
ARCHAIC_REF2="${REF_DIR}/chimp/chr${CHR_N2}.fa"
MODERN_REF1="${REF_DIR}/1kgenome/chr${CHR_N1}.fa"
MODERN_REF2="${REF_DIR}/1kgenome/chr${CHR_N2}.fa"

OUTGROUP="${OUTDIR}/tmp/outgroup_chr${CHR_N1}_chr${CHR_N2}.txt"
MUTATIONRATE="${OUTDIR}/tmp/mutationrate_chr${CHR_N1}_chr${CHR_N2}.bed"

mkdir -p "${OUTDIR}/tmp"
# make subset of genome because I don't know the edge cases to this software
GENOME_SUB="${OUTDIR}/tmp/genome_chr${CHR_N1}_chr${CHR_N2}.bed"
awk -F '\t' -v chr1="chr${CHR_N1}" -v chr2="chr${CHR_N2}" \
    '$1 == chr1 || $1 == chr2 {print}' \
    "$GENOME_BED" > "$GENOME_SUB"

# fix ancestrial to match
# want the chr[0-9] markers to match between modern and chimp references
#sed -E 's/^>(chr[0-9]+)_.*/>\1/' $ARCHAIC_REF > $REDUE_REF

echo "${ARCHAIC_REF1} and ${ARCHAIC_REF2}"
hmmix create_outgroup \
    -ind=$SAMPLE_JSON \
    -vcf=$CHR_FILE1,$CHR_FILE2 \
    -weights=$GENOME_SUB \
    -out=$OUTGROUP \
    -ancestral=$ARCHAIC_REF1,$ARCHAIC_REF2 \
    -refgenome=$MODERN_REF1,$MODERN_REF2

#hmmix mutation_rate -outgroup=$OUTGROUP -weights=$GENOME_SUB -window=1000000 -out=$MUTATIONRATE
#cd "${OUTDIR}/tmp"
#hmmix create_ingroup  -ind=$SAMPLE_JSON -vcf=$CHR_FILE1,$CHR_FILE2 -weights=$GENOME_SUB -out="obs_chr${CHR_N1}_chr${CHR_N2}" -outgroup=$OUTGROUP
