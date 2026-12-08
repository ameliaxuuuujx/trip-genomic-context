#!/bin/bash

set -euo pipefail

cd /Users/cmdb/trip-genomic-context/enhancer-IR/

echo "Running Figure 6D..."

# Exclude IRs within 50 kb of intergenic enhancers
bash scripts/6D_filter_IRs.sh

# Find the nearest gene using the full gene annotation
bash scripts/6D_find_nearest_gene.sh

# Assign gene Start and End sides
python3 scripts/6D_assign_gene_side.py

# Create equal-count distance bins
python3 scripts/6D_make_distance_bins.py

# Generate full-distance and short-range plots
Rscript -e "rmarkdown::render('scripts/6D.Rmd')"

echo "Figure 6D completed."