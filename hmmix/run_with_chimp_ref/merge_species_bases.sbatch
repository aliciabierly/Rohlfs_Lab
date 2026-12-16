#!/bin/bash
#SBATCH --job-name=merge_snps
#SBATCH --mem=30G
#SBATCH --time=2:00:00
#SBATCH --cpus-per-task=1
#SBATCH --ntasks=1
#SBATCH --nodes=1
#SBATCH --partition=compute
#SBATCH --array=1-22%22
#SBATCH --account=rohlfslab
#SBATCH --output=logs/%x_%A.out
#SBATCH --error=logs/%x_%A.err

cd /scratch/rohlfslab/abierly2/species_snps_3/

module load miniconda3
conda activate ds_env

CHRN=$SLURM_ARRAY_TASK_ID
python3 /projects/rohlfslab/abierly2/Rohlfs_Lab/hmmix/run_with_chimp_ref/merge_species_bases.py $CHRN
