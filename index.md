---
layout: default
title: "The R Chronicles — The Estuary Data Rescue"
---

# The R Chronicles: The Estuary Data Rescue

*Transforming fragmented ecological observations into reproducible marine science.*

**MB5370 | Techniques in Marine Science | R for Marine Science**

---

## 01 — The Challenge

Ecological datasets are seldom prepared for immediate analysis. In this keystone exercise, four independent datasets—fish catches, sampling metadata, environmental measurements, and taxonomic information—were integrated into a unified analytical dataset.

The objective was to develop a reproducible R workflow for investigating fish abundance patterns across an estuarine environmental gradient.

## 02 — The Datasets

| Dataset | Purpose |
|---|---|
| Estuary catch log | Fish abundance observations |
| Estuary metadata | Sampling locations and estuarine zones |
| Sonde data | Temperature, salinity and turbidity |
| Species dictionary | Taxonomic standardisation |

## 03 — From Chaos to Clarity

The analytical workflow comprised five stages:

1. Data ingestion and standardisation.
2. Environmental sensor quality control.
3. Reconstruction of implicit zero catches.
4. Integration of biological and environmental datasets.
5. Statistical summarisation and scientific visualisation.

### Tools and Libraries

- R and RStudio
- tidyverse
- readxl
- lubridate
- ggplot2
- Git and GitHub

## 04 Data Integrity

| Validation metric | Result |
|---|---:|
| Original catch records | 427 |
| Environmental sensor records | 11,520 |
| Integrated observations | 480 |
| Total fish abundance | 1,161 |
| Reconstructed zero catches | 53 |
| Estuarine zones | 4 |
| Taxonomic groups | 4 |
| Statistical summaries | 16 |

Negative salinity measurements and sentinel values were classified as missing observations prior to calculating daily environmental averages.

Explicit zero catches were reconstructed to differentiate between true absences and missing data.

## 05 Ecological Insights

### Spatial patterns in fish abundance

![Fish abundance across estuarine zones](outputs/estuary/fish_abundance_by_zone.png)

**Figure 1.** Fish abundance across four estuarine zones. Individual observations, mean abundance, and standard errors are shown to illustrate spatial variation among the four taxonomic groups.

### Fish abundance along the salinity gradient

![Fish abundance along the salinity gradient](outputs/estuary/fish_abundance_by_salinity.png)

**Figure 2.** Relationship between fish abundance and daily mean salinity, with observations differentiated by estuarine zone.

Barramundi (*Lates calcarifer*) exhibited its highest mean abundance upstream, whereas *Platycephalus* spp. exhibited its highest mean abundance in the marine zone.

These contrasting distributions indicate taxon-specific spatial patterns along the estuarine gradient. However, the descriptive analysis does not establish a causal relationship between salinity and abundance.

## 06 Critical Reflection

This analysis demonstrated that reliable ecological interpretation depends on the quality of the underlying data.

Reconstructing implicit zero catches, validating dataset integration, and identifying invalid sensor measurements constituted critical methodological decisions.

The workflow also revealed limitations associated with repeated temporal observations, environmental variability, and reliance on descriptive statistical analysis.

These methodological skills are directly applicable to fisheries monitoring, marine biodiversity assessments, and conservation research involving heterogeneous ecological datasets.

## 07 Reproducibility

The complete analytical workflow, source datasets, validation outputs, and scientific figures are available in the accompanying GitHub repository.

[Explore the complete repository](https://github.com/AkshayChaitanya-pic/Data_wrangling_in_R)

[View the R analysis script](code/estuary_data_rescue.R)

---

**Akshay Chaitanya**

Master of Marine Biology | James Cook University

BOGGLE — Marine Science Portfolio
