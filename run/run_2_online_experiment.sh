#!/bin/bash

# Exit immediately if a command exits with a non-zero status
set -e

echo "=========================================="
echo "Running Online Experiment Analysis Scripts"
echo "=========================================="

# Run all R scripts in order
echo "Running: 21_process_data.R"
Rscript main/2_online_experiment/21_process_data.R

echo "Running: 22_create_descriptives_stats.R"
Rscript main/2_online_experiment/22_create_descriptives_stats.R

echo "Running: 23_regress_questionnaire.R"
Rscript main/2_online_experiment/23_regress_questionnaire.R

echo "=========================================="
echo "Online Experiment Analysis Complete"
echo "=========================================="
