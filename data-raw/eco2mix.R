
#  ------------------------------------------------------------------------
#
# eCO2mix data
# https://www.rte-france.com/eco2mix
#
#  ------------------------------------------------------------------------



# Packages ----------------------------------------------------------------

library(data.table)



# Download data -----------------------------------------------------------

# Source: https://odre.opendatasoft.com/explore/dataset/eco2mix-national-cons-def/
# and https://odre.opendatasoft.com/explore/dataset/eco2mix-national-tr



# Read & transform data ---------------------------------------------------

# Select columns by name: the two files don't have the same columns
# (e.g. onshore and offshore wind are only in real-time data)
read_eco2mix <- function(file) {
  data <- fread(file = file, encoding = "UTF-8")
  # "Date et Heure" or "Date - Heure" depending on the file
  datetime <- grep("^Date.+Heure$", names(data), value = TRUE)
  stopifnot(length(datetime) == 1)
  columns <- c(
    datetime = datetime,
    consumption = "Consommation (MW)",
    fuel = "Fioul (MW)",
    coal = "Charbon (MW)",
    gas = "Gaz (MW)",
    nuclear = "Nucl\u00e9aire (MW)",
    wind = "Eolien (MW)",
    solar = "Solaire (MW)",
    hydraulic = "Hydraulique (MW)",
    pumping = "Pompage (MW)",
    bioenergies = "Bio\u00e9nergies (MW)"
  )
  data <- data[, columns, with = FALSE]
  setnames(data, names(columns))
  data[]
}

# Consolidated and definitive data
eco2mix <- read_eco2mix("data-raw/input/eco2mix-national-cons-def.csv")
# Real-time data, for the last weeks
eco2mix_tr <- read_eco2mix("data-raw/input/eco2mix-national-tr.csv")

eco2mix <- rbind(eco2mix, eco2mix_tr)

eco2mix <- eco2mix[!is.na(consumption)]
eco2mix <- eco2mix[minute(datetime) != 15]
eco2mix <- eco2mix[minute(datetime) != 45]
eco2mix <- eco2mix[minute(datetime) != 15]
eco2mix <- eco2mix[minute(datetime) == 0]
# eco2mix <- melt(data = eco2mix, id.vars = 1, variable.name = "source", value.name = "conso", na.rm = TRUE)

# supprimer les doublons du passage à l'heure d'été (copies exactes)
eco2mix <- unique(eco2mix, by = "datetime")
# compléter les heures manquantes avec des NA pour avoir un pas horaire régulier
hours <- data.table(datetime = seq(min(eco2mix$datetime), max(eco2mix$datetime), by = "hour"))
eco2mix <- eco2mix[hours, on = "datetime"]

setorder(eco2mix, datetime)
setDF(eco2mix)



# Use data ----------------------------------------------------------------

# Full version (2012 - today): not included in the package,
# used in README and performance article, available at:
# https://github.com/dreamRs/uPlot-r/raw/main/data-raw/eco2mix-full.rds
saveRDS(eco2mix, file = "data-raw/eco2mix-full.rds", compress = "xz")

# Light version (from 2025) included in the package for examples
eco2mix <- eco2mix[eco2mix$datetime >= as.POSIXct("2025-01-01", tz = "Europe/Paris"), ]
rownames(eco2mix) <- NULL
usethis::use_data(eco2mix, internal = FALSE, overwrite = TRUE, compress = "xz")



# Colors mapping ----------------------------------------------------------

list(
  "bioenergies" = "#156956",
  "fuel" = "#80549f",
  "coal" = "#a68832",
  "solar" = "#d66b0d",
  "gas" = "#f20809",
  "wind" = "#72cbb7",
  "hydraulic" = "#2672b0",
  "nuclear" = "#e4a701",
  "pumping" = "#0e4269"
)

