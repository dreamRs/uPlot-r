# eco2mix data

Hourly electricity consumption and production by source in France, from
January 2012 to January 2023.

## Usage

``` r
eco2mix
```

## Format

A data frame with 97,176 observations and 11 variables:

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
