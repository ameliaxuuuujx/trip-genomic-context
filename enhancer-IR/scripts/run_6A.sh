#!/bin/bash

set -euo pipefail

cd /Users/cmdb/trip-genomic-context/enhancer-IR/

echo "Running Figure 6A..."

# Prepare gene annotations and expression status
python3 scripts/6A_gtf-to-genebed.py
python3 scripts/6A_make_gene_expression_status.py

# Identify intergenic IRs
bash scripts/6A_find_intergenic_IRs.sh

# Filter genes with available RNA-seq data
python3 scripts/6A_filter_genes.py

# Find the nearest gene for each IR
bash scripts/6A_find_nearest_gene.sh

# Assign expression status and gene side
python3 scripts/6A_add_gene_expression_status.py
python3 scripts/6A_assign_gene_side.py

# Create equal-count distance bins
python3 scripts/6A_make_distance_bins.py

# Generate Figure 6A
Rscript -e "rmarkdown::render('scripts/6A.Rmd')"

echo "Figure 6A completed."