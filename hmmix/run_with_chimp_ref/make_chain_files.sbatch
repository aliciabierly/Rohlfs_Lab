#!/bin/bash
#SBATCH --job-name=make_chain_files
#SBATCH --mem=1G
#SBATCH --time=2:00:00
#SBATCH --cpus-per-task=1
#SBATCH --ntasks=1
#SBATCH --nodes=1
#SBATCH --partition=compute
#SBATCH --account=rohlfslab
#SBATCH --output=logs/%x_%A.out
#SBATCH --error=logs/%x_%A.err

module load miniconda3
conda activate hmmix_env # contains paf2chain software

# minimap2 --cs --eqx -cx asm20 --.fa --.fa

OUTDIR="/scratch/rohlfslab/abierly2/species_chains"
mkdir -p "${OUTDIR}/tmp"

METADATA_FILE="${HOME}/species_metadata.txt"
PAF_PATHS="${OUTDIR}/tmp/paf_file_headers.txt"

# extract the paf file pathways; in column 5, skip header
awk -F'\t' 'NR > 1 {print $5}' $METADATA_FILE > $PAF_PATHS
sed -i 's/\r$//' $PAF_PATHS # weird character at the end of the file names
# fix later but this will do for now

while IFS= read -r f; do
    file_name=$(basename "$f" .paf)
    echo $file_name
    paf2chain -i "$f" > "${OUTDIR}/${file_name}.chain"
done < $PAF_PATHS
