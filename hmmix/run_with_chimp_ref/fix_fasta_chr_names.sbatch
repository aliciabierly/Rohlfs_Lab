#!/bin/bash
#SBATCH --job-name=rename_fasta
#SBATCH --mem=4G
#SBATCH --time=01:00:00
#SBATCH --cpus-per-task=1
#SBATCH --ntasks=1
#SBATCH --nodes=1
#SBATCH --partition=compute
#SBATCH --account=rohlfs

python rename_chimp_fasta.py
