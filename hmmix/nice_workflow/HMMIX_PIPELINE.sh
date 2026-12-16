#!/bin/bash
OUTDIR="/scratch/rohlfslab/abierly2/hmmix_with_mask"
mkdir -p $OUTDIR
echo "one"
jobid_snps_file=$(sbatch --parsable snps_file.sh $OUTDIR)
echo "two"
jobid_download_ancestry_files=$(sbatch --parsable --depend=afterok:$jobid_snps_file download_ancestry_files.sh)
# make sure mask is downloaded
echo "three"
jobid_create_run_outgroup=$(sbatch --parsable --depend=afterok:$jobid_download_ancestry_files create_run_outgroup.sh $OUTDIR)
echo "four"
jobid_train_decode_hmmix=$(sbatch --parsable --depend=afterok:$jobid_create_run_outgroup train_decode_hmmix_with_ancestrial.sh $OUTDIR)
echo "five"
jobid_merge_final_table=$(sbatch --depend=afterok:$jobid_train_decode_hmmix merge_final_table.sh $OUTDIR)
echo "six"
