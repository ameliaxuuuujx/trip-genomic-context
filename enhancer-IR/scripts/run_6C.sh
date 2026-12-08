#!/bin/bash

set -euo pipefail

cd /Users/cmdb/trip-genomic-context/enhancer-IR/

echo "Running Figure 6C..."

# Prepare intergenic IRs and gene TSS positions
python3 scripts/6C_prepare_inputs.py

# Exclude IRs within 50 kb of gene TSSs
bash scripts/6C_filter_IRs.sh

# Find the nearest enhancer for each retained IR
bash scripts/6C_find_nearest_enhancer.sh

# Create equal-count distance bins
python3 scripts/6C_make_distance_bins.py

# Generate full-distance and short-range plots
Rscript -e "rmarkdown::render('scripts/6C.Rmd')"

echo "Figure 6C completed."