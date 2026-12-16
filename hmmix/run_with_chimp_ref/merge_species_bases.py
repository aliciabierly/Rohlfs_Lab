import sys
import csv
import numpy as np

chr_num = sys.argv[1]

species = [
    "bonobo",
    "chimp",
    "gorilla",
    "bornean_orangutan",
    "sumatran_orangutan"
]

filenames = [
    f"{sp}_chr{chr_num}_snps_loj.bed"
    for sp in species
]

with open(f"chr{chr_num}_species_merged.tsv", "w") as out:

    writer = csv.writer(out, delimiter="\t")
    writer.writerow(["SNP_ID"] + species + ["consensus_base", "n_base_match", "n_total_bases"])

    with open(filenames[0]) as f1, \
         open(filenames[1]) as f2, \
         open(filenames[2]) as f3, \
         open(filenames[3]) as f4, \
         open(filenames[4]) as f5:

        for rows in zip(f1, f2, f3, f4, f5):

            fields = [line.rstrip("\n").split("\t") for line in rows]

            snp_ids = [row[3] for row in fields]

            if len(set(snp_ids)) != 1:
                print(f"Mismatch: {snp_ids}")
                break

            bases = np.array([row[-1] for row in fields])
            valid_bases = bases[bases != "."]

            if len(valid_bases) > 0:
                unique_bases, counts = np.unique(valid_bases, return_counts=True)
                consensus_base = unique_bases[np.argmax(counts)]
                n_base_match = np.max(counts)
            else:
                consensus_base = "."
                n_base_match = 0

            n_total_bases = len(valid_bases)
            writer.writerow([snp_ids[0]] + list(bases) + [consensus_base, n_base_match, n_total_bases])

print(f"Finished chromosome {chr_num}")
