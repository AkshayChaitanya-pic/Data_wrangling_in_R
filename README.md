
# Data Wrangling in R | Marine Science

**MB5370 – Techniques in Marine Science 1**  
James Cook University | Master of Marine Biology | 2026

## Overview

This repository documents the development and application of R programming skills for marine ecological data analysis as part of the R for Marine Science module at James Cook University.

The module focuses on transforming complex and inconsistent ecological datasets into structured, reproducible and scientifically interpretable outputs using R and the tidyverse framework.

## Technical Skills

- Data ingestion and structural inspection
- Automated Excel worksheet integration
- Data cleaning and standardisation
- Missing-value management
- Temporal aggregation of environmental measurements
- Relational data integration
- Reconstruction of implicit zero catches
- Descriptive ecological statistics
- Scientific visualisation using ggplot2
- Reproducible workflows and Git version control

---

## Estuary Fish Survey: Data Rescue Mission

### Scientific Background

Estuarine ecosystems are characterised by dynamic environmental gradients that influence the distribution and abundance of marine and freshwater organisms.

This workshop investigates spatial patterns in fish abundance across the Ross River Estuary, Townsville, Queensland, using catch records and environmental measurements collected across four sampling sites during May 2026.

The primary objective was to reconstruct a complete ecological dataset from multiple inconsistent data sources and explore fish abundance along an estuarine salinity gradient.

### Dataset Description

| Dataset | Description |
|---|---|
| `estuary_catch_log.xlsx` | 427 fish catch records distributed across four Excel worksheets |
| `estuary_metadata.csv` | Geographic coordinates and spatial classifications of four sampling sites |
| `estuary_sonde_data.csv` | 11,520 environmental observations collected at 15-minute intervals |
| `species_dictionary.csv` | Taxonomic reference linking common and scientific names |

The datasets were provided through the MB5370 R for Marine Science teaching repository.

### Analytical Workflow

The analysis was developed as a reproducible R script consisting of six stages:

1. **Data ingestion:** Automated import and integration of multiple Excel worksheets and CSV datasets.
2. **Data cleaning:** Standardisation of identifiers, date conversion and removal of invalid environmental measurements.
3. **Relational integration:** Aggregation of sensor measurements into daily means and integration of spatial, environmental and taxonomic information.
4. **Zero-catch reconstruction:** Recovery of missing taxon records within confirmed sampling events using `complete()` and `coalesce()`.
5. **Statistical extraction:** Calculation of mean abundance, standard deviation and standard error across estuarine zones.
6. **Visualisation and export:** Production of scientific figures, validated datasets and reproducibility records.

### Data Quality and Validation

| Validation metric | Result |
|-------------------|--------|
| Sampling sites | 4 |
| Sampling days | 30 |
| Taxonomic groups | 4 |
| Original catch records | 427 |
| Invalid turbidity measurements identified | 567 |
| Reconstructed zero catches | 53 |
| Final master dataset | 480 records |
| Total individuals recorded | 1,161 |
| Unmatched identifiers | 0 |
| Duplicate catch records | 0 |
| Missing salinity values in master dataset | 0 |

Zero-catch reconstruction was performed before the final relational joins to ensure that newly generated observations retained their corresponding spatial, environmental and taxonomic information.

Validation checks confirmed that the reconstruction preserved the original total abundance.

### Scientific Visualisations

#### Spatial Patterns in Estuarine Fish Abundance

![Spatial patterns in fish abundance](outputs/estuary/fish_abundance_by_zone.png)

**Figure 1.** Daily fish abundance across four estuarine zones. Small points represent individual daily catch observations, while larger points represent mean abundance with standard error bars.

#### Fish Abundance Along a Salinity Gradient

![Fish abundance along a salinity gradient](outputs/estuary/fish_abundance_by_salinity.png)

**Figure 2.** Distribution of daily fish abundance against mean daily salinity across the Ross River Estuary during May 2026.

### Key Ecological Findings

- Barramundi (*Lates calcarifer*) exhibited the highest mean abundance in the upstream zone, with 4.80 individuals per day.
- Flathead (*Platycephalus* spp.) exhibited the highest mean abundance in the marine zone, with 5.67 individuals per day.
- Bream (*Acanthopagrus* spp.) showed relatively consistent abundance across the estuarine gradient.
- Mangrove jack (*Lutjanus argentimaculatus*) displayed relatively stable abundance, with a slight reduction in the marine zone.

Mean daily salinity increased from approximately 4.95 ppt upstream to 34.0 ppt in the marine zone.

### Limitations

The analysis is descriptive and does not establish causal relationships between salinity and fish abundance. Other environmental variables, including temperature, turbidity and habitat characteristics, may influence the observed spatial patterns.

Temporal dependence between consecutive sampling days may also affect the interpretation of standard errors.

---

## Repository Structure

Key files associated with the Estuary Data Rescue exercise:

```text
Data_wrangling_in_R/
├── code/
│   └── estuary_data_rescue.R
├── data/
│   └── workshop2/
│       ├── estuary_catch_log.xlsx
│       ├── estuary_metadata.csv
│       ├── estuary_sonde_data.csv
│       └── species_dictionary.csv
├── outputs/
│   └── estuary/
│       ├── estuary_master.csv
│       ├── estuary_summary.csv
│       ├── cleaning_audit.csv
│       ├── master_audit.csv
│       ├── fish_abundance_by_zone.png
│       ├── fish_abundance_by_salinity.png
│       └── session_info.txt
└── README.md
```

Additional teaching scripts and workshop resources are retained from the original module repository.

## Reproducibility

### Required R Packages

- tidyverse
- readxl
- lubridate

Install the required packages:

```r
install.packages(c("tidyverse", "readxl", "lubridate"))
```

Open the RStudio project and execute the following command from the project root:

```r
source("code/estuary_data_rescue.R")
```

The script generates the cleaned master dataset, statistical summaries, validation records and scientific figures within `outputs/estuary/`.

Software and package versions are documented in `session_info.txt`.

## Acknowledgements

The teaching datasets, workshop materials and reference workflows were provided by Ben Cresswell through MB5370 at James Cook University.

Generative AI (OpenAI ChatGPT) was used to assist with R code development, debugging, workflow optimisation. Analytical outputs were executed and inspected by the author.

## References

- [MB5370 – R for Marine Science Teaching Repository](https://github.com/MB-5370/R4MarineScience)
- [R Project for Statistical Computing](https://www.r-project.org/)
- [Tidyverse](https://www.tidyverse.org/)
- [ggplot2](https://ggplot2.tidyverse.org/)

---

**Author:** Akshay Chaitanya  
Master of Marine Biology  
James Cook University, Australia

