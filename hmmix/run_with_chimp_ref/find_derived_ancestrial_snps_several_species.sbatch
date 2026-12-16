#!/bin/bash
module load bcftools
module load bedtools
LIFTOVER=/gpfs/projects/rohlfslab/software/liftover/liftOver

OUTDIR_MAIN="/scratch/rohlfslab/abierly2/species_snps_no_mask"
METADATA_FILE="${HOME}/species_metadata.txt"
mkdir -p $OUTDIR_MAIN

CHRN=$SLURM_ARRAY_TASK_ID

# read headers
IFS=$'\t' read -r -a headers < $METADATA_FILE

# loop through rows + run extracting snp codes
while IFS=$'\t' read -r -a values; do

    declare -A row

    for i in "${!headers[@]}"; do
        row["${headers[$i]}"]="${values[$i]}"
    done

    SPECIES="${row[species]}"
    CHAIN_FILE="${row[chain_file]}"
    SPECIES_REF="${row[ref_file]}"
    echo "Processing $SPECIES"
    #TEMP_DIR="${OUTDIR_MAIN}/${SPECIES}_bases/tmp"
    sbatch ./find_derived_ancestrial_snps_several_species.sh $OUTDIR_MAIN $SPECIES $SPECIES_REF $CHAIN_FILE
done < <(tail -n +2 $METADATA_FILE)
