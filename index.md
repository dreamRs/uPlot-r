# uPlot

> R htmlwidget for [µPlot](https://github.com/leeoniya/uPlot) JavaScript
> library. μPlot is a fast, memory-efficient Canvas 2D-based chart for
> plotting time series, lines, areas, ohlc & bars.

## Installation

Install the released version from CRAN:

``` r

install.packages("uPlot")
```

Or the development version from
[GitHub](https://github.com/dreamRs/uPlot-r):

``` r

# install.packages("remotes")
remotes::install_github("dreamRs/uPlot-r")
```

## Features

- Pass a `data.frame`, the first column is the x-axis (dates, date-times
  or numbers) and the others are the series: lines, areas, bars, bands,
  stacked series and scatter plots.
- Fast with large data: values are sent to the browser in a compact
  binary format, see the [performance
  article](https://dreamrs.github.io/uPlot-r/articles/performance.html).
- [`uTooltip()`](https://dreamrs.github.io/uPlot-r/reference/uTooltip.md):
  tooltip with values of all series.
- [`uRangeSelector()`](https://dreamrs.github.io/uPlot-r/reference/uRangeSelector.md):
  slider below the chart to zoom on a period.
- [`uSync()`](https://dreamrs.github.io/uPlot-r/reference/uSync.md):
  synchronize cursor and zoom between charts.
- [`uHookVLine()`](https://dreamrs.github.io/uPlot-r/reference/draw-lines-rectangles.md),
  [`uHookHLine()`](https://dreamrs.github.io/uPlot-r/reference/draw-lines-rectangles.md),
  [`uHookVRect()`](https://dreamrs.github.io/uPlot-r/reference/draw-lines-rectangles.md),
  [`uHookHRect()`](https://dreamrs.github.io/uPlot-r/reference/draw-lines-rectangles.md):
  annotate charts with lines and rectangles.
- Shiny: update charts without redrawing them with
  [`uProxy()`](https://dreamrs.github.io/uPlot-r/reference/uProxy.md),
  and retrieve the range displayed on the x-axis.

## Getting started

Hourly electricity production in January 2025, with a tooltip and a
range selector:

``` r

library(uPlot)
uPlot(eco2mix[1:744, c("datetime", "nuclear", "hydraulic", "wind", "solar")]) |>
  uColors(nuclear = "#e4a701", hydraulic = "#2672b0", wind = "#72cbb7", solar = "#d66b0d") |>
  uAxesY(label = "Production (MW)") |>
  uTooltip(sort = "desc") |>
  uRangeSelector()
```

![Chart with a tooltip and a range
selector](reference/figures/tooltip-range.png)

Chart with a tooltip and a range selector

## Large data

Here’s a time series in hourly steps over 15 years, representing a total
of 1,181,421 points (9 series of 131,269). The package contains a light
version of the `eco2mix` dataset (2025 - 2026), the complete version can
be downloaded from the GitHub repository.

``` r

library(uPlot)
# Complete dataset (2012 - 2026)
url <- "https://github.com/dreamRs/uPlot-r/raw/main/data-raw/eco2mix-full.rds"
path <- tempfile(fileext = ".rds")
download.file(url, path, mode = "wb")
eco2mix_full <- readRDS(path)

uPlot(data = eco2mix_full[, c(1, 3:11)]) |> 
  uOptions(
    title = "Electricity production by sources in France (2012 - 2026)"
  ) |> 
  uColors(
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
```

![uPlot example](reference/figures/uplot.png)

uPlot example

## Bands

Fill the area between two series:

``` r

uPlot(data = temperatures) |> 
  uOptions(
    title = "Temperatures in 2022 with range from 2018 to 2021"
  ) |> 
  uAxesY(
    label = "Temperature in degree celsius",
    values = JS("function(u, vals) {return vals.map(v => v + '°C');}")
  ) |> 
  uBands("low", "high", fill = "#8485854D") |> 
  uSeries("temperature", label = "Temperature (°C)", stroke = "red", width = 2) |> 
  uSeries("low", label = "Low", stroke = "#848585", dash = c(8, 2)) |> 
  uSeries("high", label = "High", stroke = "#848585", dash = c(8, 2)) |> 
  uSeries("average", label = "Average", show = FALSE, stroke = "#111")
```

![temperature 1 example](reference/figures/temperature1.png)

temperature 1 example

``` r

uPlot(data = temperatures[, c(1, 2, 5)]) |> 
  uOptions(
    title = "Temperatures in 2022 compared to average from previous years"
  ) |> 
  uAxesY(
    label = "Temperature in degree celsius",
    values = JS("function(u, vals) {return vals.map(v => v + '°C');}")
  ) |> 
  uBands("temperature", "average", fill = "#F681804D") |>
  uBands("average", "temperature", fill = "#2F64FF4D") |> 
  uSeries(
    series = "temperature",
    label = "Temperature 2022", 
    stroke = "red", 
    width = 2,
    value = JS("function(u, v) {return v === null ? '--' : uPlot.fmtNum(v) + '°C';}")
  ) |> 
  uSeries(
    series = "average",
    label = "Average 2018-2021",
    stroke = "black",
    width = 2,
    value = JS("function(u, v) {return v === null ? '--' : uPlot.fmtNum(v) + '°C';}")
  )
```

![temperature 2 example](reference/figures/temperature2.png)

temperature 2 example

## Synchronized charts

Charts in the same group share the cursor and the zoom:

``` r

uPlot(eco2mix[1:744, c("datetime", "consumption")], height = 230) |>
  uTooltip(synced = TRUE) |>
  uSync("electricity")

uPlot(eco2mix[1:744, c("datetime", "wind", "solar")], height = 230) |>
  uTooltip(synced = TRUE) |>
  uSync("electricity")
```

![Two synchronized charts](reference/figures/sync.png)

Two synchronized charts

## Shiny

Use
[`uPlotOutput()`](https://dreamrs.github.io/uPlot-r/reference/uPlot-shiny.md)
and
[`renderUPlot()`](https://dreamrs.github.io/uPlot-r/reference/uPlot-shiny.md)
to include a chart in an application,
[`uProxy()`](https://dreamrs.github.io/uPlot-r/reference/uProxy.md) to
update it without redrawing it, and `input$<outputId>_range` to get the
range displayed on the x-axis:

``` r

library(shiny)
library(uPlot)

ui <- fluidPage(
  selectInput("source", "Source:", c("nuclear", "hydraulic", "wind", "solar")),
  uPlotOutput("chart"),
  verbatimTextOutput("range")
)

server <- function(input, output, session) {

  output$chart <- renderUPlot({
    uPlot(eco2mix[, c("datetime", "nuclear")]) |>
      uSeries("nuclear", label = "Production (MW)") |>
      uRangeSelector()
  })

  observeEvent(input$source, {
    uProxy("chart") |>
      uSetData(eco2mix[, c("datetime", input$source)])
  }, ignoreInit = TRUE)

  output$range <- renderPrint(input$chart_range)
}

shinyApp(ui, server)
```

## Learn more

- [Get started](https://dreamrs.github.io/uPlot-r/articles/uPlot.html)
- [Series
  options](https://dreamrs.github.io/uPlot-r/articles/series-options.html)
- [Time
  formatting](https://dreamrs.github.io/uPlot-r/articles/time-formatting.html)
  and [value
  formatting](https://dreamrs.github.io/uPlot-r/articles/value-formatting.html)
- [Zoom
  options](https://dreamrs.github.io/uPlot-r/articles/zoom-options.html)
- [Synchronize
  charts](https://dreamrs.github.io/uPlot-r/articles/synchronization.html)
- [Performance](https://dreamrs.github.io/uPlot-r/articles/performance.html)
