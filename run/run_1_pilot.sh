#!/bin/bash

# Exit immediately if a command exits with a non-zero status
set -e

echo "=========================================="
echo "Running Pilot Study Analysis Scripts"
echo "=========================================="

# Run all R scripts in order
echo "Running: 11_process_data.R"
Rscript main/1_pilot/11_process_data.R

echo "Running: 12_create_descriptives_stats.R"
Rscript main/1_pilot/12_create_descriptives_stats.R

echo "Running: 13_regress_questionnaire.R"
Rscript main/1_pilot/13_regress_questionnaire.R

echo "=========================================="
echo "Pilot Study Analysis Complete"
echo "=========================================="
