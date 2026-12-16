#!/bin/bash
#SBATCH --job-name=add_aa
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

module load bcftools
module load miniconda3
conda activate ds_env

CHRN=$SLURM_ARRAY_TASK_ID
ARCHAIC_TRACTS="/scratch/rohlfslab/abierly2/hmmix_with_mask/archaic_segments/merged_archaic_segments_atleast10neanordensnps_posterior8cutoff.tsv"
OUTPUT_FILE="/scratch/rohlfslab/abierly2/hmmix_with_mask/archaic_segments/merged_archaic_segments_atleast10neanordensnps_posterior8cutoff_aa_info_chr${CHRN}.tsv"
BCF_FILE="/scratch/rohlfslab/abierly2/hmmix_files/snp_files/chr${CHRN}_with_aa.bcf"

export CHRN ARCHAIC_TRACTS OUTPUT_FILE BCF_FILE

python3 <<'PY'
import os
import subprocess

CHRN = os.environ["CHRN"]
ARCHAIC_TRACTS = os.environ["ARCHAIC_TRACTS"]
OUTPUT_FILE = os.environ["OUTPUT_FILE"]
BCF_FILE = os.environ["BCF_FILE"]


with open(ARCHAIC_TRACTS, "r") as infile, open(OUTPUT_FILE, "w") as outfile:
    for tract in infile:
        tract_line = tract.strip().split("\t")
        chrom, start, end, hap, sample = tract_line[0:3] + tract_line[-2:]
        chrom_n = chrom[3:]
        hapn = int(hap[-1])
        # Only process this array task's chromosome
        if chrom != f"chr{CHRN}":
            continue
        cmd = [
            "bash",
            "./calculate_number_derived_ancestral_per_t2t_tract.sh",
            chrom, start, end, str(hapn), sample, BCF_FILE
            ]

        result = subprocess.run(cmd, capture_output=True, text=True)

        print("COMMAND:", cmd)
        print("STDOUT:", result.stdout)
        print("STDERR:", result.stderr)

        output = result.stdout.strip()

        outfile.write("\t".join(tract_line) + "\t" + output + "\n")

PY
