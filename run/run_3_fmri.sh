#!/bin/bash

# Exit immediately if a command exits with a non-zero status
set -e

echo "=========================================="
echo "Running fMRI Analysis Scripts"
echo "=========================================="

# # Run matlab script
# echo "Running: MATLAB process_data script"
# # the path of matlab depends on the local environment
# matlab.exe -batch "cd('main/3_fmri'); process_data"

# Run all R scripts in order
echo "Running: 32_process_data.R"
Rscript main/3_fmri/32_process_data.R

echo "Running: 33_create_descriptives_stats.R"
Rscript main/3_fmri/33_create_descriptives_stats.R

echo "Running: 34_validation.R"
Rscript main/3_fmri/34_validation.R

echo "Running: 35_regression.R"
Rscript main/3_fmri/35_regression.R

echo "=========================================="
echo "fMRI Analysis Complete"
echo "=========================================="
