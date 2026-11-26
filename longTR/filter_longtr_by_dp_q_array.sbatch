#!/bin/bash
#SBATCH --job-name=filter_longtr
#SBATCH --mem=10G
#SBATCH --cpus-per-task=1
#SBATCH --time=5:00:00
#SBATCH --array=1-467%100
#SBATCH --ntasks=1
#SBATCH --partition=compute
#SBATCH --account=rohlfslab
#SBATCH --output=logs/filter_longtr_%A_%a.out
#SBATCH --error=logs/filter_longtr_%A_%a.err

module load miniconda3/20240410
# source $(conda info --base)/etc/profile.d/conda.sh
# virtual env I created that has longtr installed on it
# instructions for longTR installation are on longTR github
conda activate longtr_venv
module load samtools
module load parallel/20241222
module load bcftools

SCRATCH="/scratch/rohlfslab/abierly2"
INDIR_MAIN="${SCRATCH}/LongTR_fgneg1_haplotagged"
IN_DIR="${INDIR_MAIN}/merged_vcfs"
FILTERED_DIR="${INDIR_MAIN}/filtered_vcfs"
SORTED_DIR="${INDIR_MAIN}/sorted_vcfs"
R_DIR="${INDIR_MAIN}/repeats"

mkdir -p "$FILTERED_DIR"
mkdir -p "$SORTED_DIR"
mkdir -p "$R_DIR"

# FILTER SETTINGS
DP_MIN=10
Q_MIN=0.90

SAMPLE=$(sed -n "${SLURM_ARRAY_TASK_ID}p" /projects/rohlfslab/abierly2/Rohlfs_Lab/data/filtered_samples_min_dp_14.txt)
echo "Processing sample: $SAMPLE"


FILTERED_VCF="${FILTERED_DIR}/${SAMPLE}.filtered.vcf.gz"
SORTED_VCF="${SORTED_DIR}/${SAMPLE}.sorted.vcf.gz"
SAMPLE_R_FILE="${R_DIR}/${SAMPLE}.r.vcf.gz"

# skip samples that have already been processed
if [[ -f "$SORTED_VCF" && -f "${SORTED_VCF}.tbi" ]]; then
    echo "Skipping $base (already processed)"
    exit 0
fi

# Use -Oz to ensure BGZF output
# filter VCF file:
# DP >= 10, Q >= 0.9, PQ >= 0.9
# only autosomes
# remove deletions

bcftools view \
    -i "FMT/DP>=${DP_MIN} && FMT/Q>=${Q_MIN} && FMT/PQ>=${Q_MIN} && ALT!='<DEL>'" \
    -r chr1,chr2,chr3,chr4,chr5,chr6,chr7,chr8,chr9,chr10,chr11,chr12,chr13,chr14,chr15,chr16,chr17,chr18,chr19,chr20,chr21,chr22 \
    -Oz \
    -o "$FILTERED_VCF" \
    "${IN_DIR}/${SAMPLE}.merged.vcf.gz"

# index the file
bcftools index -t "$FILTERED_VCF"

# sort output file, needed for future merge
bcftools sort "$FILTERED_VCF" -Oz -o "$SORTED_VCF"
bcftools index -t "$SORTED_VCF"

conda deactivate
conda activate ds_env

./calculate_tr_repeat_lengths.py "$SORTED_VCF" "$SAMPLE_R_FILE" "$SAMPLE" "False"
bcftools index -t "$SAMPLE_R_FILE"

conda deactivate

echo "DONE. Filtered files are complete!"

echo "Remove intermediate files." ### has not been tested
#rm "$FILTERED_VCF" "${IN_DIR}/${SAMPLE}.merged.vcf.gz"
