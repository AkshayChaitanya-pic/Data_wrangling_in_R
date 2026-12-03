# ============================================================
# MB5370 - R for Marine Science
# Estuary Fish Survey: Data Rescue Mission
# ============================================================

# Aim: Investigate fish abundance along the Ross River
# Estuary salinity gradient using integrated ecological data.

# Source: MB5370 R for Marine Science class repository
# https://github.com/MB-5370/R4MarineScience

library(tidyverse)
library(readxl)
library(lubridate)

# ============================================================
# PHASE 1: INGESTION AND DECONTAMINATION
# ============================================================

# Define relative data directory
data_dir <- "data/workshop2"

# Identify and combine all Excel worksheets
catch_path <- file.path(data_dir, "estuary_catch_log.xlsx")
catch_sheets <- excel_sheets(catch_path)

catch_raw <- map_dfr(
  catch_sheets,
  ~ read_excel(catch_path, sheet = .x)
)

# Import spatial metadata
metadata_raw <- read_csv(
  file.path(data_dir, "estuary_metadata.csv"),
  show_col_types = FALSE
)

# Import water quality data
sonde_raw <- read_csv(
  file.path(data_dir, "estuary_sonde_data.csv"),
  show_col_types = FALSE
)

# Import taxonomic dictionary
species_raw <- read_csv(
  file.path(data_dir, "species_dictionary.csv"),
  show_col_types = FALSE
)

# Inspect imported datasets
glimpse(catch_raw)
glimpse(metadata_raw)
glimpse(sonde_raw)
glimpse(species_raw)

# ============================================================
# PHASE 1: DATA CLEANING
# ============================================================

# AI prompt: Standardise site and species identifiers,
# reconcile date formats, order estuary zones and replace
# legacy sensor error values using tidyverse and lubridate.

# Reusable function for standardising text identifiers
standardise_text <- function(x) {
  x |>
    str_to_lower() |>
    str_trim() |>
    str_replace_all("\\s+", "_")
}

# Clean fish catch data
catch_clean <- catch_raw |>
  mutate(
    site = standardise_text(site),
    species = standardise_text(species),
    date = as_date(date)
  )

# Clean spatial metadata and order zones geographically
metadata_clean <- metadata_raw |>
  rename(site = site_name) |>
  mutate(
    site = standardise_text(site),
    zone = factor(
      zone,
      levels = c("Upstream", "Middle",
                 "Downstream", "Marine"),
      ordered = TRUE
    )
  )

# Standardise taxonomic lookup identifiers
species_clean <- species_raw |>
  mutate(
    common_name = standardise_text(common_name),
    scientific_name = str_squish(scientific_name)
  )

# Parse sensor timestamps and remove invalid measurements
sonde_clean <- sonde_raw |>
  mutate(
    site = standardise_text(site),
    timestamp = dmy_hm(
      timestamp,
      tz = "Australia/Brisbane"
    ),
    across(
      c(temperature, salinity, turbidity),
      ~ na_if(.x, -999)
    ),
    # Negative salinity is physically invalid
    salinity = if_else(
      salinity < 0,
      NA_real_,
      salinity
    )
  )

# ============================================================
# DATA QUALITY VALIDATION
# ============================================================

cleaning_audit <- tibble(
  check = c(
    "Missing catch dates",
    "Missing fish counts",
    "Negative fish counts",
    "Missing sensor timestamps",
    "Original turbidity errors",
    "Remaining sensor errors"
  ),
  result = c(
    sum(is.na(catch_clean$date)),
    sum(is.na(catch_clean$count)),
    sum(catch_clean$count < 0, na.rm = TRUE),
    sum(is.na(sonde_clean$timestamp)),
    sum(sonde_raw$turbidity == -999, na.rm = TRUE),
    sum(
      select(sonde_clean, temperature, salinity, turbidity) == -999,
      na.rm = TRUE
    )
  )
)

print(cleaning_audit)

# Check unmatched identifiers
print(setdiff(catch_clean$site, metadata_clean$site))
print(setdiff(catch_clean$species, species_clean$common_name))
print(setdiff(sonde_clean$site, metadata_clean$site))

# Check sampling coverage
catch_clean |>
  group_by(site) |>
  summarise(
    sampling_days = n_distinct(date),
    first_date = min(date),
    last_date = max(date),
    .groups = "drop"
  ) |>
  print()

# Check duplicate records
catch_clean |>
  count(site, date, species) |>
  filter(n > 1) |>
  print()

# ============================================================
# PHASE 2: RELATIONAL ARCHITECTURE
# ============================================================

# Aggregate high-frequency sensor measurements into
# daily environmental averages for each sampling site.

sonde_daily <- sonde_clean |>
  mutate(date = as_date(timestamp)) |>
  group_by(site, date) |>
  summarise(
    mean_temperature = mean(temperature, na.rm = TRUE),
    mean_salinity = mean(salinity, na.rm = TRUE),
    mean_turbidity = mean(turbidity, na.rm = TRUE),
    .groups = "drop"
  ) |>
  mutate(
    across(
      starts_with("mean_"),
      ~ replace(.x, is.nan(.x), NA_real_)
    )
  )

glimpse(sonde_daily)

# ============================================================
# PHASE 3: ZERO-CATCH FRAMEWORK
# ============================================================

# Complete all species combinations for observed sampling
# site-date combinations. Missing species records represent
# zero catches under the exercise's sampling assumptions.

catch_complete <- catch_clean |>
  complete(
    nesting(site, date),
    species = species_clean$common_name
  ) |>
  mutate(
    count = coalesce(count, 0)
  )

# Reattach taxonomic, spatial and environmental information
# so that newly created zero-catch rows retain all covariates.

estuary_master <- catch_complete |>
  left_join(
    species_clean,
    by = c("species" = "common_name"),
    relationship = "many-to-one"
  ) |>
  left_join(
    metadata_clean,
    by = "site",
    relationship = "many-to-one"
  ) |>
  left_join(
    sonde_daily,
    by = c("site", "date"),
    relationship = "many-to-one"
  ) |>
  arrange(zone, date, species)

# Validate completeness and conservation of fish counts

master_audit <- tibble(
  original_records = nrow(catch_clean),
  completed_records = nrow(estuary_master),
  recovered_records = nrow(estuary_master) -
    nrow(catch_clean),
  total_zero_catches = sum(estuary_master$count == 0),
  original_total_catch = sum(catch_clean$count),
  final_total_catch = sum(estuary_master$count),
  missing_counts = sum(is.na(estuary_master$count)),
  missing_salinity = sum(is.na(estuary_master$mean_salinity)),
  missing_taxonomy = sum(is.na(estuary_master$scientific_name)),
  missing_zones = sum(is.na(estuary_master$zone))
)

print(master_audit, width = Inf)

glimpse(estuary_master)

# Ensure the completion process preserves observed abundance
stopifnot(
  nrow(estuary_master) == 480,
  sum(estuary_master$count) == sum(catch_clean$count),
  !anyNA(estuary_master$count)
)

# ============================================================
# PHASE 4: STATISTICAL EXTRACTION
# ============================================================

# Summarise daily abundance by taxon and spatial zone,
# including zero catches.

estuary_summary <- estuary_master |>
  group_by(scientific_name, zone) |>
  summarise(
    n = n(),
    total_abundance = sum(count),
    mean_abundance = mean(count),
    sd_abundance = sd(count),
    se_abundance = sd(count) / sqrt(n()),
    mean_salinity = mean(mean_salinity),
    .groups = "drop"
  ) |>
  arrange(zone, scientific_name)

print(estuary_summary, n = Inf, width = Inf)

stopifnot(
  nrow(estuary_summary) == 16,
  all(estuary_summary$n == 30),
  sum(estuary_summary$total_abundance) == 1161
)

# ============================================================
# PHASE 5: VISUAL COMMUNICATION
# ============================================================

# Colourblind-friendly palette for estuarine zones
zone_colours <- c(
  "Upstream" = "#0072B2",
  "Middle" = "#009E73",
  "Downstream" = "#E69F00",
  "Marine" = "#CC79A7"
)

# Scientific name formatting
taxon_labels <- c(
  "Lates calcarifer" = "italic('Lates calcarifer')",
  "Lutjanus argentimaculatus" = "italic('Lutjanus argentimaculatus')",
  "Acanthopagrus spp." = "italic('Acanthopagrus')~spp.",
  "Platycephalus spp." = "italic('Platycephalus')~spp."
)

# Shared theme for consistent scientific communication
estuary_theme <- theme_bw(base_size = 12) +
  theme(
    plot.title = element_text(face = "bold", size = 14),
    plot.subtitle = element_text(colour = "grey40"),
    strip.background = element_rect(
      fill = "grey95", colour = NA
    ),
    strip.text = element_text(size = 11),
    panel.grid.minor = element_blank(),
    legend.position = "bottom",
    plot.caption = element_text(hjust = 0, colour = "grey40")
  )

# Visualise mean abundance, standard error and daily catches
# across the four spatial zones.

plot_abundance <- ggplot(
  estuary_summary,
  aes(x = zone, y = mean_abundance)
) +
  geom_point(
    data = estuary_master,
    aes(x = zone, y = count, colour = zone),
    position = position_jitter(
      width = 0.15, height = 0, seed = 42
    ),
    alpha = 0.25,
    size = 1.5,
    inherit.aes = FALSE
  ) +
  geom_line(aes(group = 1), colour = "grey35") +
  geom_errorbar(
    aes(
      ymin = mean_abundance - se_abundance,
      ymax = mean_abundance + se_abundance
    ),
    width = 0.12
  ) +
  geom_point(
    aes(fill = zone),
    shape = 21,
    size = 3.5,
    colour = "black"
  ) +
  facet_wrap(
    ~ scientific_name,
    ncol = 2,
    labeller = labeller(
      scientific_name = as_labeller(
        taxon_labels, default = label_parsed
      )
    )
  ) +
  scale_colour_manual(values = zone_colours) +
  scale_fill_manual(values = zone_colours) +
  labs(
    title = "Spatial patterns in estuarine fish abundance",
    subtitle = "Ross River Estuary | May 2026",
    x = "Estuarine zone",
    y = "Daily catch (individuals)",
    caption = "Small points: daily catches. Large points: mean with SE error bars."
  ) +
  estuary_theme +
  theme(legend.position = "none")

print(plot_abundance)

# Visualise the relationship between daily salinity
# and fish abundance, including zero catches.

plot_salinity <- ggplot(
  estuary_master,
  aes(
    x = mean_salinity,
    y = count,
    colour = zone
  )
) +
  geom_point(size = 2, alpha = 0.6) +
  facet_wrap(
    ~ scientific_name,
    ncol = 2,
    labeller = labeller(
      scientific_name = as_labeller(
        taxon_labels, default = label_parsed
      )
    )
  ) +
  scale_colour_manual(values = zone_colours) +
  labs(
    title = "Fish abundance along a salinity gradient",
    subtitle = "Ross River Estuary | May 2026",
    x = "Mean daily salinity (ppt)",
    y = "Daily catch (individuals)",
    colour = "Estuarine zone",
    caption = "Four sampling sites over 30 days. Zero catches included."
  ) +
  estuary_theme

print(plot_salinity)

# ============================================================
# PHASE 6: EXPORT FINAL OUTPUTS
# ============================================================

# Create output directory
dir.create(
  "outputs/estuary",
  recursive = TRUE,
  showWarnings = FALSE
)

# Export master dataset and statistical summary
write_csv(
  estuary_master,
  "outputs/estuary/estuary_master.csv"
)

write_csv(
  estuary_summary,
  "outputs/estuary/estuary_summary.csv"
)

# Export validation records
write_csv(
  cleaning_audit,
  "outputs/estuary/cleaning_audit.csv"
)

write_csv(
  master_audit,
  "outputs/estuary/master_audit.csv"
)

# Export high-resolution scientific figures
ggsave(
  "outputs/estuary/fish_abundance_by_zone.png",
  plot = plot_abundance,
  width = 10,
  height = 7,
  dpi = 300,
  bg = "white"
)

ggsave(
  "outputs/estuary/fish_abundance_by_salinity.png",
  plot = plot_salinity,
  width = 10,
  height = 7,
  dpi = 300,
  bg = "white"
)

# Record software environment for reproducibility
capture.output(
  sessionInfo(),
  file = "outputs/estuary/session_info.txt"
)

# Confirm exported files
list.files("outputs/estuary")