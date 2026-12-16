#!/usr/bin/env python3

import sys
from cyvcf2 import VCF, Writer

snp_vcf_file = sys.argv[1]

# This should just be chr, pos, base
# High quality bases only (>= 4/5 for consensus base between primates)
ancestral_base_file = sys.argv[2]

output_file = sys.argv[3]

vcf = VCF(snp_vcf_file)

# Add ancestral base INFO field to header
vcf.add_info_to_header({
    "ID": "AA",
    "Description": "Ancestral base",
    "Type": "String",
    "Number": "1"
})

out = Writer(output_file, vcf, mode="wb")

with open(ancestral_base_file) as merged:

    merged_line = merged.readline().strip().split("\t")
    previous_pos = None
    ancestral_base = "N"

    for record in vcf:

        chrom = record.CHROM
        pos = int(record.POS)

        # Only update merged pointer for a new VCF position
        if pos != previous_pos:
            # Advance merged file until it catches up
            while merged_line and int(merged_line[1]) < int(pos):

                line = merged.readline()

                if not line:
                    merged_line = None
                    break

                merged_line = line.strip().split("\t")

            # Check for matching position
            if merged_line and int(merged_line[1]) == int(pos):

                ancestral_base = merged_line[2]

            else:
                ancestral_base = "N"

            previous_pos = pos

        # Add ancestral base
        record.INFO["AA"] = ancestral_base

        out.write_record(record)

vcf.close()
out.close()

print("yaya this somewhat worked")
print(chrom, pos, ancestral_base)
