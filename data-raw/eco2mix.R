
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

eco2mix <- fread(file = "data-raw/input/eco2mix-national-cons-def.csv")
eco2mix <- eco2mix[, c(5, 6, 9:17)]
setnames(eco2mix, c("datetime", "consumption", "fuel", "coal", "gas", "nuclear", "wind", "solar", "hydraulic", "pumping", "bioenergies"))

eco2mix_tr <- fread(file = "data-raw/input/eco2mix-national-tr.csv")
eco2mix_tr <- eco2mix_tr[, c(5, 6, 9:17)]
setnames(eco2mix_tr, c("datetime", "consumption", "fuel", "coal", "gas", "nuclear", "wind", "solar", "hydraulic", "pumping", "bioenergies"))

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

