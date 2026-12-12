# eco2mix data

Hourly electricity consumption and production by source in France, from
January 2025 to December 2026. Time steps are regular: hours missing in
the source are filled with `NA`.

A complete version of the dataset, from January 2012, is available in
the GitHub repository of the package (not included in the package
because of its size):

    url <- "https://github.com/dreamRs/uPlot-r/raw/main/data-raw/eco2mix-full.rds"
    path <- tempfile(fileext = ".rds")
    download.file(url, path, mode = "wb")
    eco2mix_full <- readRDS(path)

## Usage

``` r
eco2mix
```

## Format

A data frame with 17,055 observations and 11 variables:

- datetime:

  Date and time (`POSIXct`).

- consumption:

  Electricity consumption (MW).

- fuel,coal,gas,nuclear,wind,solar,hydraulic,pumping,bioenergies:

  Electricity production by source (MW).

## Source

Rte (Réseau et transport d'électricité)
(<https://www.rte-france.com/eco2mix/> and
<https://opendata.reseaux-energies.fr/>)
