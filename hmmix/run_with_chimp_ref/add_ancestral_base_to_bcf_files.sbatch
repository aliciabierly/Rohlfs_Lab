#!/bin/bash
#SBATCH --job-name=add_aa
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

module load miniconda3
module load bcftools
conda activate ds_env

CHRN=$SLURM_ARRAY_TASK_ID
OUTDIR="/scratch/rohlfslab/abierly2/species_snps_3"
ANCESTRAL_BASES="${OUTDIR}/chr${CHRN}_species_merged.tsv"
SNP_VCF_FILE="/scratch/rohlfslab/abierly2/hmmix_files/snp_files/chr${CHRN}.bcf"
FILTERED_ANCESTRAL_BASES="${OUTDIR}/tmp/filtered_chr${CHRN}_ancestral_bases.bed" # only include chr, pos, and base
OUTPUT_VCF="/scratch/rohlfslab/abierly2/hmmix_files/snp_files/chr${CHRN}_with_aa.bcf"
mkdir -p "${OUTDIR}/tmp"

# NF-1 = how many primates agree on the ancestral base
awk -F'\t' '
NR == 1 {
    for (i = 1; i <= NF; i++) col[$i] = i
    next
}
{
    if ($(col["n_base_match"]) >= 4) {
        split($(col["SNP_ID"]), id, "_")
        print id[1] "\t" id[2] "\t" $(col["consensus_base"])
    }
}
' $ANCESTRAL_BASES > $FILTERED_ANCESTRAL_BASES

# snp_vcf_file, ancestral_base_file, output_file
python3 add_ancestral_base_to_bcf_files.py $SNP_VCF_FILE $FILTERED_ANCESTRAL_BASES $OUTPUT_VCF
bcftools index $OUTPUT_VCF
rm $FILTERED_ANCESTRAL_BASES
