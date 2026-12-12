#' @title eco2mix data
#'
#' @description Hourly electricity consumption and production by source in France,
#'  from January 2025 to December 2026. Time steps are regular: hours missing in the source are filled with `NA`.
#'
#'  A complete version of the dataset, from January 2012, is available in the GitHub repository
#'  of the package (not included in the package because of its size):
#'  ```
#'  url <- "https://github.com/dreamRs/uPlot-r/raw/main/data-raw/eco2mix-full.rds"
#'  path <- tempfile(fileext = ".rds")
#'  download.file(url, path, mode = "wb")
#'  eco2mix_full <- readRDS(path)
#'  ```
#'
#' @format A data frame with 17,055 observations and 11 variables:
#' \describe{
#'   \item{datetime}{Date and time (`POSIXct`).}
#'   \item{consumption}{Electricity consumption (MW).}
#'   \item{fuel,coal,gas,nuclear,wind,solar,hydraulic,pumping,bioenergies}{Electricity production by source (MW).}
#' }
#'
#' @source Rte (Réseau et transport d'électricité) (\url{https://www.rte-france.com/eco2mix/} and \url{https://opendata.reseaux-energies.fr/})
"eco2mix"


#' @title Temperature data
#'
#' @description Daily temperatures in France in 2022, compared to
#'  temperatures observed from 2018 to 2021.
#'
#' @format A data frame with 365 observations and 5 variables:
#' \describe{
#'   \item{date}{Date (`Date`).}
#'   \item{temperature}{Temperature in 2022 (°C).}
#'   \item{low,high,average}{Lowest, highest and average temperature for the same day from 2018 to 2021 (°C).}
#' }
#'
#' @source Enedis (\url{https://data.enedis.fr/explore/dataset/donnees-de-temperature-et-de-pseudo-rayonnement/})
"temperatures"
