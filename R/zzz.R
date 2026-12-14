.onLoad <- function(libname, pkgname) {
  shiny::registerInputHandler(
    type = "uPlot.range",
    fun = function(data, shinysession, name) {
      convert_range(data)
    },
    force = TRUE
  )
}
