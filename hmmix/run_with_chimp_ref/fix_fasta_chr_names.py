dir = "/projects/rohlfslab/abierly2/Rohlfs_Lab/references/chimp"
input_fasta = f"{dir}/mPanTro3.pri.cur.20231122.fasta"
output_fasta = f"{dir}/mPanTro3.pri.cur.20231122.renamed.fasta"

mapping = {
    f"chr{i}_hap1_hsa{hsa}": (
        "chr12a" if i == 12 else
        "chr13b" if i == 13 else
        f"chr{i}"
    )
    for i, hsa in [
        (1, "1"), (2, "3"), (3, "4"), (4, "5"),
        (5, "6"), (6, "7"), (7, "8"), (8, "10"),
        (9, "11"), (10, "12"), (11, "9"),
        (12, "2a"), (13, "2b"), (14, "13"),
        (15, "14"), (16, "15"), (17, "18"),
        (18, "16"), (19, "17"), (20, "19"),
        (21, "20"), (22, "21"), (23, "22")
    ]
}

mapping["chrX_hap1_hsaX"] = "chrX"
mapping["chrY_hap2_hsaY"] = "chrY"

with open(input_fasta) as infile, open(output_fasta, "w") as outfile:
    for line in infile:
        if line.startswith(">"):
            header = line[1:].strip().split()[0]
            outfile.write(f">{mapping.get(header, header)}\n")
        else:
            outfile.write(line)
