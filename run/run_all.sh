#!/bin/bash

# Exit immediately if a command exits with a non-zero status
set -e

echo "=========================================="
echo "Starting Complete Analysis Pipeline"
echo "=========================================="

# Function to run a script and check its status
run_script() {
    local script=$1
    echo "Running $script..."
    if ! bash "$script"; then
        echo "Error: $script failed with exit code $?"
        exit 1
    fi
}

Rscript R/install_packages.R
R CMD INSTALL --preclean .

run_script "run/run_1_pilot.sh"
run_script "run/run_2_online_experiment.sh"
run_script "run/run_3_fmri.sh"
run_script "run/run_4_docs.sh"

echo "=========================================="
echo "Complete Analysis Pipeline Finished"
echo "=========================================="
