#!/bin/bash
#SBATCH --job-name=download_files
#SBATCH --mem=10G
#SBATCH --time=3:00:00
#SBATCH --cpus-per-task=1
#SBATCH --ntasks=1
#SBATCH --nodes=1
#SBATCH --partition=compute
#SBATCH --account=rohlfslab
#SBATCH --output=logs/%x.out
#SBATCH --error=logs/%x.err

module load samtools
OUTDIR="/scratch/rohlfslab/abierly2/species_genomes"
mkdir -p $OUTDIR

### 1. download species files + atlas
# gorilla
wget "https://genomeark.s3.amazonaws.com/species/Gorilla_gorilla/mGorGor1/assembly_curated/mGorGor1.pri.cur.20231122.fasta.gz" \
    -O "${OUTDIR}/mGorGor1.pri.cur.20231122.fasta.gz"
# no atlas

# bonobo
wget "https://genomeark.s3.amazonaws.com/species/Pan_paniscus/mPanPan1/assembly_curated/mPanPan1.pri.cur.20231122.fasta.gz" \
    -O "${OUTDIR}/mPanPan1.pri.cur.20231122.fasta.gz"
wget "https://genomeark.s3.amazonaws.com/species/Pan_paniscus/mPanPan1/assembly_curated/mPanPan1_v2.0.alias.txt" \
    -O "${OUTDIR}/mPanPan1_v2.0.alias.txt"

# chimp
wget "https://genomeark.s3.amazonaws.com/species/Pan_troglodytes/mPanTro3/assembly_curated/mPanTro3.pri.cur.20231122.fasta.gz" \
    -O "${OUTDIR}/mPanTro3.pri.cur.20231122.fasta.gz"
wget "https://genomeark.s3.amazonaws.com/species/Pan_troglodytes/mPanTro3/assembly_curated/mPanTro3_v2.0.alias.txt" \
    -O "${OUTDIR}/mPanTro3_v2.0.alias.txt"

# sumatran orangutan
wget "https://genomeark.s3.amazonaws.com/species/Pongo_abelii/mPonAbe1/assembly_curated/mPonAbe1.pri.cur.20231205.fasta.gz" \
    -O "${OUTDIR}/mPonAbe1.pri.cur.20231205.fasta.gz"
# no atlas

# bornean orangutan
wget "https://genomeark.s3.amazonaws.com/species/Pongo_pygmaeus/mPonPyg2/assembly_curated/mPonPyg2.pri.cur.20231122.fasta.gz" \
    -O "${OUTDIR}/mPonPyg2.pri.cur.20231122.fasta.gz"
# no atlas

# siamang gibbon
wget "https://genomeark.s3.amazonaws.com/species/Symphalangus_syndactylus/mSymSyn1/assembly_curated/mSymSyn1.pri.cur.20240514.fasta.gz" \
    -O "${OUTDIR}/mSymSyn1.pri.cur.20240514.fasta.gz"
# no atlas

### 2. unzip files
for f in "${OUTDIR}"*.".gz"; do gunzip "$f"; done

### 3. index fasta files
for f in "${OUTDIR}"*.".fasta"; do samtools faidx "$f"; done

# mat and pat = materinal and paternal

# need to fix the names of chr in fasta
