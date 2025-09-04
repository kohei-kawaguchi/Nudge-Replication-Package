# Nudge Research Project

This repository contains the code and analysis for a research project examining nudging effects across three studies: a pilot study, an online experiment, and an fMRI study.

## Overview

The project investigates nudging effects through:
- **Pilot Study**: Initial data collection and behavioral analysis
- **Online Experiment**: Large-scale online study with broader participant pool
- **fMRI Study**: Neuroimaging analysis to understand neural mechanisms

## Prerequisites

### Required Software
- R (version 4.3 or higher)
- RStudio (recommended for development)
- MATLAB (for fMRI data preprocessing)
- Git
- LaTeX distribution (for generating tables and reports)

### R Package Management
This project uses `renv` for reproducible package management.

## Installation

1. Clone the repository:
```bash
git clone https://github.com/[username]/nudge-research.git
cd nudge-research
```

2. Open R/RStudio in the project directory

3. Restore the R environment:
```R
# This will automatically install all required packages
renv::restore()
```

4. If you encounter any issues with package installation, you can manually install packages:
```bash
Rscript R/install_packages.R
```

## Project Structure

```
├── R/                          # Utility functions and setup scripts
│   ├── utils.R                 # Core analysis functions
│   ├── load_packages.R         # Package loading script
│   └── install_packages.R      # Package installation script
├── main/                       # Main analysis scripts
│   ├── 1_pilot/               # Pilot study analysis
│   ├── 2_online_experiment/   # Online experiment analysis
│   └── 3_fmri/                # fMRI study analysis
├── input/                      # Raw data files (not included in repo)
├── cleaned/                    # Processed data files
├── output/                     # Generated results (tables, figures)
├── output_original/            # Backup of original outputs
├── docs/                       # LaTeX documentation and papers
├── run/                        # Shell scripts for running analyses
└── renv/                       # R environment configuration
```

## Data Setup

1. Create the required input directories:
```bash
mkdir -p input/pilot
mkdir -p input/online_experiment
mkdir -p input/fmri
```

1. Place the following files in their respective directories:
- `input/pilot/answer.xlsx` - Pilot study response data
- `input/online_experiment/answer.xlsx` - Online experiment response data
- `input/fmri/characteristics.xlsx` - fMRI participant characteristics
- `input/fmri/Nudge_trial_type.xlsx` - fMRI trial information
- Additional fMRI data in `input/fmri/log/` and other subdirectories

## Running the Analysis

### fMRI Data Preprocessing (MATLAB)
Before running the R analysis for the fMRI study, preprocess the raw fMRI data:
```matlab
% In MATLAB, navigate to the project directory
cd main/3_fmri/
% Run the preprocessing script
run('31_process_data.m')
```

This MATLAB script processes raw fMRI imaging data and generates the input files needed for the R analysis pipeline.

### Run All Analyses
To run the complete analysis pipeline for all three studies:
```bash
bash run/run_all.sh
```

### Run Individual Studies
To run analyses for specific studies:
```bash
# Pilot study
bash run/run_1_pilot.sh

# Online experiment
bash run/run_2_online_experiment.sh

# fMRI study (requires MATLAB preprocessing first)
bash run/run_3_fmri.sh
```

## Analysis Workflow

Each study follows a consistent analysis pipeline:

1. **Data Processing** 
   - For fMRI: `31_process_data.m` (MATLAB) - Preprocesses neuroimaging data
   - For all studies: `X1_process_data.R` - Cleans and prepares data
   - Handles missing values and outliers
   - Creates analysis-ready datasets

2. **Descriptive Statistics** (`X2_create_descriptives_stats.R`)
   - Generates summary statistics
   - Creates descriptive tables
   - Produces initial visualizations

3. **Regression Analysis** (`X3_regress_questionnaire.R`)
   - Runs regression models
   - Tests hypotheses
   - Generates result tables

## Output Files

Results are saved in the `docs/figuretable` directory:
- LaTeX tables (`.tex` files) for inclusion in papers
- Figures and plots (`.png`, `.pdf` files)
- Summary statistics (`.csv` files)

## Draft Paper

The draft manuscript is available in `docs/main.tex`. This LaTeX document contains:
- Full methodology and experimental design
- Detailed results and statistical analyses
- Discussion of nudging effects and neural mechanisms
- All figures and tables generated from the analysis pipeline

To compile the paper:
```bash
cd docs
pdflatex main.tex
bibtex main
pdflatex main.tex
pdflatex main.tex
```

## Citation

If you use this code or data in your research, please cite:
```
Chikazoe, Kawaguchi, Suzuki, Uetake, Watanabe, and Yamada (2025) "Why Default Nudges Work: Identifying Cognitive Mechanism with fMRI".
```

## License

CC-BY Attribution-NonCommercial 4.0 International 

## Contact

For questions or issues, please open an issue on GitHub or contact Kanji Suzuki, Rady School of Management, University of California San Diego, kanji.suzuki.0321@gmail.com.
