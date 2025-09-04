#!/bin/bash

# Exit immediately if a command exits with a non-zero status
set -e

echo "=========================================="
echo "Running Docs Scripts"
echo "=========================================="

# # Run matlab script
# echo "Running: MATLAB process_data script"
# # the path of matlab depends on the local environment
# matlab.exe -batch "cd('main/3_fmri'); process_data"

# Run all R scripts in order
echo "Running: 41_tex_table_1"
Rscript main/4_docs/41_tex_table_1.R

echo "Running: 42_tex_table_2"
Rscript main/4_docs/42_tex_table_2.R

echo "Running: 43_tex_table_3"
Rscript main/4_docs/43_tex_table_3.R

echo "=========================================="
echo "Docs Complete"
echo "=========================================="
