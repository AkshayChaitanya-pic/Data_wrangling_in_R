# Data Wrangling in R | Marine Science

**MB5370 – Techniques in Marine Science 1**  
James Cook University | Master of Marine Biology | 2026

## Overview

This repository contains workshop exercises and analytical workflows developed during the R for Marine Science module, focusing on ecological data processing, integration, statistical analysis and scientific visualisation using R.

## Estuary Fish Survey – Data Rescue Mission

This exercise explores fish abundance across the Ross River Estuary, Townsville, using fish catch records and environmental measurements from four sampling sites over 30 days in May 2026.

### Datasets

| Dataset | Description |
|---|---|
| `estuary_catch_log.xlsx` | Fish catch records |
| `estuary_metadata.csv` | Sampling site coordinates and spatial zones |
| `estuary_sonde_data.csv` | Temperature, salinity and turbidity measurements |
| `species_dictionary.csv` | Common and scientific names |

All datasets were sourced from the [MB5370 teaching repository](https://github.com/MB-5370/R4MarineScience).

### Analytical Workflow

- Automated data ingestion and standardisation.
- Environmental data cleaning and daily aggregation.
- Relational integration of ecological datasets.
- Reconstruction of implicit zero catches.
- Descriptive statistics and scientific visualisation.
- Data validation and reproducible output generation.

### Key Results

- 567 invalid turbidity measurements converted to NA.
- 53 implicit zero catches reconstructed.
- 480 complete observations generated.
- All 1,161 recorded individuals preserved.
- Two scientific figures produced to explore spatial abundance and salinity gradients.

## Repository Structure

| Directory | Contents |
| :--- | :--- |
| `code/` | R scripts and analytical workflows |
| `data/` | Original workshop datasets |
| `outputs/estuary/` | Cleaned datasets, statistical summaries, figures and validation records |
| `docs/` | Supporting portfolio documentation |
| `assets/css/` | Portfolio website styling |
| `index.md` | GitHub Pages portfolio landing page |
| `_config.yml` | Website configuration |

## Reproducibility

Required R packages: `tidyverse`, `readxl` and `lubridate`.

Run `source("code/estuary_data_rescue.R")` from the RStudio project root to reproduce the estuary analysis.

Software and package versions are documented in `outputs/estuary/session_info.txt`.

## Acknowledgements

Teaching materials and datasets were provided by Ben Cresswell, James Cook University. OpenAI was used to assist with code development, debugging .

---

**Akshay Chaitanya**  
Master of Marine Biology | James Cook University

[View the Estuary Data Rescue Portfolio](https://akshaychaitanya-pic.github.io/Data_wrangling_in_R/)
