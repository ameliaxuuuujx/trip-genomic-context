#!/bin/bash

set -euo pipefail

cd /Users/cmdb/trip-genomic-context/enhancer-IR/

echo "Running Figure 6B..."

# Select enhancer-like elements from ENCODE annotations
python3 scripts/6B_filter_enhancers.py

# Identify intergenic enhancers
bash scripts/6B_find_intergenic_enhancers.sh

# Prepare enhancer midpoints and gene boundaries
python3 scripts/6B_prepare_distances.py

# Find the nearest gene boundary
bash scripts/6B_find_nearest_boundary.sh

# Generate genome-wide and intergenic random backgrounds
bash scripts/6B_random_background.sh

# Calculate relative enhancer frequencies
python3 scripts/6B_calculate_relative_frequency.py

# Generate Figure 6B
Rscript -e "rmarkdown::render('scripts/6B.Rmd')"

echo "Figure 6B completed."