# Why Does Default Nudge Work?

This repository contains the replication materials for **"Why Does Default Nudge Work?: Identifying Cognitive Channels by Choice Experiments with fMRI Measurement"** by JUNICHI CHIKAZOE, KOHEI KAWAGUCHI, KANJI SUZUKI, KOSUKE UETAKE, YASUTORA WATANABE, AND KATSUNORI YAMADA.

## Overview
This package reproduces all main results presented in the paper, including tables and figures. 
There are three parts in our analyses:
1. Pilot analysis of the online choice experiment
2. Main online choice experiment
3. Congnition analysis using functional Magnetic Resonance Imaging (fMRI) method

## 📁 Directory Structure
The directories named `pilot`, `online_experiment`, and `fmri` correspond to Analyses 1, 2, and 3, respectively.

```text
├── nudge.Rproj
├── input # input data
│   ├── fmri
│   ├── online_experiment
│   └── pilot
├── cleaned # cleaned data
│   ├── fmri
│   ├── online_experiment
│   └── pilot
├── output # output data
│   ├── fmri
│   ├── online_experiment
│   └── pilot
├── main # Main scripts for three parts in our analyses
│   ├── 1_pilot
│   ├── 2_online_experiment
│   └── 3_fmri
├── R # Functions used in the main scripts
│   ├── utils_pool.R
│   └── utils.R
└── run # Shell scripts to run the three analyses consecutively
    ├── run_1_pilot.ssh
    ├── run_2_online_experiment.ssh
    ├── run_3_fmri.ssh
    └── run_all.ssh
```

## 🚀 Run the Replication

Make sure the following software is installed:
- R (version ≥ 4.5.0)
- MATLAB

Run the files in the following order.
The files unzip data and create directories if necessary.
```bash
# Analysis 1. Pilot Analysis of the Online Experiment
Rscript main/1_pilot/11_process_data.R
Rscript main/1_pilot/12_create_descriptives_stats.R
Rscript main/1_pilot/13_regress_questionnaire.R

# Analysis 2. Online Experiment
Rscript main/2_online_experiment/21_process_data.R
Rscript main/2_online_experiment/22_create_descriptives_stats.R
Rscript main/2_online_experiment/23_regress_questionnaire.R

# Analysis 3. fMRI Analysis
/Applications/MATLAB_R2024b.app/bin/maci64/MATLAB -nodisplay -nosplash -r "process_data; exit" # the path of MATLAB depends on the local environment
Rscript 32_process_data.R
Rscript 33_create_descriptives_stats.R
Rscript 34_regression.R
```

**Notes**:

We prepared shell scripts to run the codes in the correct order by a single line.
```bash
bash run/run_all.sh
```

We also prepared shell scripts for each analysis. Each analysis is independent, so you can run them individually.
```bash
# Analysis 1. Pilot Analysis of the Online Experiment
bash run/run_1_pilot.sh

# Analysis 2. Online Experiment
bash run_2_online_experiment.sh

# Analysis 3. fMRI Analysis
bash run_3_fmri.sh
```
