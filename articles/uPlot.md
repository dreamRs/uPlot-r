# Introduction to uPlot

{uPlot} is an R interface to [µPlot](https://github.com/leeoniya/uPlot),
a small and fast JavaScript library to draw time series, lines, areas
and bars on a canvas. It can display hundreds of thousands of points
while staying responsive, which makes it well suited to long time series
(e.g. hourly data over several years) in R Markdown documents and Shiny
applications.

``` r

library(uPlot)
```

The package comes with two datasets used in the examples below:

- `eco2mix`: hourly electricity consumption and production by source in
  France (2025 - 2026, a complete version from 2012 is used in the
  [performance
  article](https://dreamrs.github.io/uPlot-r/articles/performance.html)).
- `temperatures`: daily temperatures in France in 2022, with lowest,
  highest and average temperatures observed from 2018 to 2021.

## Your first chart

Pass a `data.frame` to
[`uPlot()`](https://dreamrs.github.io/uPlot-r/reference/uPlot.md): the
first column is used for the x-axis and all other columns are plotted as
series.

``` r

uPlot(temperatures[, c("date", "temperature")])
```

The first column can be numeric, a `Date` or a `POSIXct`, the other ones
must be numeric (missing values create gaps in the lines). Dates and
date-times are converted to seconds since the epoch, and displayed in
the time zone of the browser (see
[`vignette("time-formatting")`](https://dreamrs.github.io/uPlot-r/articles/time-formatting.md)
to change it).

When the first column is numeric, the x-axis is a numeric scale:

``` r

uPlot(data.frame(x = seq(0, 10, by = 0.1), sin = sin(seq(0, 10, by = 0.1))))
```

If your numeric values are timestamps (in seconds), convert them to
`POSIXct` or use `uOptions(scales = list(x = list(time = TRUE)))`.

You can also pass data as a `list` of vectors, in the format expected by
µPlot (first element for the x-axis); in this case, the x-axis is a time
scale by default (use `time = FALSE` if it’s not a date), and you have
to set series options yourself with the `options` argument or with
[`uSeries()`](https://dreamrs.github.io/uPlot-r/reference/uSeries.md).

## Chart options

[`uOptions()`](https://dreamrs.github.io/uPlot-r/reference/uOptions.md)
sets any [µPlot
option](https://github.com/leeoniya/uPlot/tree/master/docs), use
[`JS()`](https://dreamrs.github.io/uPlot-r/reference/JS.md) to pass
JavaScript functions:

``` r

uPlot(eco2mix[1:168, c("datetime", "consumption")]) |>
  uOptions(
    title = "Electricity consumption in France - first week of 2025",
    legend = list(live = FALSE)
  )
```

Use `width` and `height` arguments in
[`uPlot()`](https://dreamrs.github.io/uPlot-r/reference/uPlot.md) to set
the size of the chart.

## Series

Customize a series with
[`uSeries()`](https://dreamrs.github.io/uPlot-r/reference/uSeries.md),
by its name (or position):

``` r

uPlot(eco2mix[1:168, c("datetime", "consumption", "nuclear")]) |>
  uSeries("consumption", label = "Consumption (MW)", stroke = "#2672b0", width = 2) |>
  uSeries("nuclear", label = "Nuclear (MW)", stroke = "#e4a701", dash = c(5, 5))
```

[`uColors()`](https://dreamrs.github.io/uPlot-r/reference/uColors.md)
sets colors of several series at once. Default colors come from a
palette that you can change with `options(uPlot.palette = c(...))`. See
[`vignette("series-options")`](https://dreamrs.github.io/uPlot-r/articles/series-options.md)
for more (points, fill, paths, bars, …).

## Axes

[`uAxesX()`](https://dreamrs.github.io/uPlot-r/reference/uAxesX.md) and
[`uAxesY()`](https://dreamrs.github.io/uPlot-r/reference/uAxesY.md)
configure axes. To use a second y-axis, give a new scale key to a series
and to an axis:

``` r

uPlot(eco2mix[1:168, c("datetime", "consumption", "wind")]) |>
  uSeries("wind", scale = "y2") |>
  uAxesY(label = "Consumption (MW)") |>
  uAxesY(scale = "y2", side = 1, label = "Wind (MW)", grid = list(show = FALSE))
```

Format values displayed on axes and in the legend with
[`vignette("value-formatting")`](https://dreamrs.github.io/uPlot-r/articles/value-formatting.md)
and
[`vignette("time-formatting")`](https://dreamrs.github.io/uPlot-r/articles/time-formatting.md).

## Bands

Fill the area between two series with
[`uBands()`](https://dreamrs.github.io/uPlot-r/reference/uBands.md):

``` r

uPlot(temperatures) |>
  uOptions(title = "Temperatures in 2022 compared to 2018 - 2021") |>
  uBands("low", "high", fill = "#8485854D") |>
  uSeries("temperature", label = "Temperature 2022 (°C)", stroke = "#E15759", width = 2) |>
  uSeries("low", label = "Low", stroke = "#848585", dash = c(8, 2)) |>
  uSeries("high", label = "High", stroke = "#848585", dash = c(8, 2)) |>
  uSeries("average", label = "Average", stroke = "#2672b0")
```

## Stacked series

Use `stacked = TRUE` to stack series, set a `fill` color to see areas:

``` r

uPlot(eco2mix[1:168, c("datetime", "nuclear", "hydraulic", "wind", "solar")], stacked = TRUE) |>
  uSeries("nuclear", stroke = "#e4a701", fill = "#e4a70180") |>
  uSeries("hydraulic", stroke = "#2672b0", fill = "#2672b080") |>
  uSeries("wind", stroke = "#72cbb7", fill = "#72cbb780") |>
  uSeries("solar", stroke = "#d66b0d", fill = "#d66b0d80")
```

Hiding a series from the legend restacks the others.

## Lines and rectangles

Highlight values or periods with
[`uHookHLine()`](https://dreamrs.github.io/uPlot-r/reference/draw-lines-rectangles.md),
[`uHookVLine()`](https://dreamrs.github.io/uPlot-r/reference/draw-lines-rectangles.md),
[`uHookHRect()`](https://dreamrs.github.io/uPlot-r/reference/draw-lines-rectangles.md)
and
[`uHookVRect()`](https://dreamrs.github.io/uPlot-r/reference/draw-lines-rectangles.md)
(each one accepts vectors to draw several elements):

``` r

uPlot(eco2mix[1:48, c("datetime", "consumption")]) |>
  uHookVRect(
    xmin = as.POSIXct(c("2025-01-01 18:00", "2025-01-02 18:00")),
    xmax = as.POSIXct(c("2025-01-01 21:00", "2025-01-02 21:00")),
    fill = "#E15759",
    alpha = 0.15
  ) |>
  uHookHLine(yintercept = 65000, color = "#59A14F", width = 2, dash = c(6, 4)) |>
  uHookVLine(xintercept = as.POSIXct("2025-01-02 00:00"), color = "#BAB0AC")
```

## Scatter plots

[`uScatter()`](https://dreamrs.github.io/uPlot-r/reference/uScatter.md)
draws points, `color` creates one series by group:

``` r

uScatter(
  x = iris$Sepal.Length,
  y = iris$Sepal.Width,
  color = iris$Species,
  label_x = "Sepal length",
  label_y = "Sepal width"
)
```

## Tooltip

[`uTooltip()`](https://dreamrs.github.io/uPlot-r/reference/uTooltip.md)
displays the values of all visible series at the cursor position, values
are formatted as in the legend:

``` r

uPlot(eco2mix[1:168, c("datetime", "consumption", "nuclear", "wind")]) |>
  uTooltip(date_format = "{DD}/{MM} at {HH}:{mm}", sort = "desc")
```

## Plugins

µPlot plugins add features to charts, the following ones are available
in the package and can be added with `uOptions(plugins = list(...))`.

Tooltip for the series closest to the cursor (`cursor.focus` must be set
to activate a series):

``` r

uPlot(temperatures[, c("date", "temperature")]) |>
  uOptions(plugins = list(JS("tooltipPlugin('{DD}/{MM}/{YYYY}', ' : ')"))) |>
  uCursor(focus = list(prox = 30))
```

Legend displayed as a tooltip, and highlight of the column under the
cursor:

``` r

uPlot(eco2mix[1:48, c("datetime", "nuclear", "wind", "hydraulic")]) |>
  uOptions(
    plugins = list(
      JS("legendAsTooltipPlugin()"),
      JS("columnHighlightPlugin()")
    )
  )
```

Candlestick chart, data must contain open, high, low and close values
(in this order):

``` r

consumption <- subset(eco2mix, datetime < as.POSIXct("2025-02-01", tz = "Europe/Paris"))
#> Warning in .check_tzones(e1, e2): 'tzone' attributes are inconsistent
consumption$day <- as.Date(format(consumption$datetime, "%Y-%m-%d", tz = "Europe/Paris"))
ohlc <- do.call(rbind, lapply(
  X = split(consumption, consumption$day),
  FUN = function(d) {
    data.frame(
      day = d$day[1],
      open = d$consumption[1],
      high = max(d$consumption),
      low = min(d$consumption),
      close = d$consumption[nrow(d)]
    )
  }
))

uPlot(ohlc) |>
  uOptions(
    title = "Daily electricity consumption (MW)",
    plugins = list(JS("candlestickPlugin()")),
    # add half a day on each side so that first and last candles are fully visible
    scales = list(x = list(range = JS("(u, min, max) => [min - 43200, max + 43200]")))
  )
```

Zoom with the mouse wheel and the range selector slider
([`uRangeSelector()`](https://dreamrs.github.io/uPlot-r/reference/uRangeSelector.md))
are presented in
[`vignette("zoom-options")`](https://dreamrs.github.io/uPlot-r/articles/zoom-options.md).

## Synchronized charts

Charts created with the same group in
[`uSync()`](https://dreamrs.github.io/uPlot-r/reference/uSync.md) have
their cursor and zoom synchronized:

``` r

uPlot(eco2mix[1:168, c("datetime", "consumption")], height = "250px") |>
  uSync(group = "eco2mix")
uPlot(eco2mix[1:168, c("datetime", "wind", "solar")], height = "250px") |>
  uSync(group = "eco2mix")
```

See
[`vignette("synchronization")`](https://dreamrs.github.io/uPlot-r/articles/synchronization.md)
to combine it with tooltips, range selector and Shiny.

## Large datasets

µPlot is designed to draw a large number of points quickly. For large
data (from 10,000 values), {uPlot} sends data to the browser in a
compact binary format instead of JSON: it’s much faster to create in R
and the page is lighter. This encoding is lossless: regularly spaced x
values (e.g. hourly data) are sent as a start and a step, and values
with few decimals are stored as small integers.

``` r

uPlot(eco2mix[, c("datetime", "consumption", "nuclear")]) |>
  uOptions(title = "2 years of hourly data") |>
  uRangeSelector(start = as.POSIXct("2026-11-01"))
```

With the complete version of the dataset (15 years, more than 1.3
million values), the chart remains fast and fluid. Use the `encoding`
argument of
[`uPlot()`](https://dreamrs.github.io/uPlot-r/reference/uPlot.md) to
choose the format (`"json"`, `"binary"` or `"gzip"`), see the
[performance
article](https://dreamrs.github.io/uPlot-r/articles/performance.html)
for more details.

## Shiny

Use
[`uPlotOutput()`](https://dreamrs.github.io/uPlot-r/reference/uPlot-shiny.md)
and
[`renderUPlot()`](https://dreamrs.github.io/uPlot-r/reference/uPlot-shiny.md)
in a Shiny application. To update a chart without redrawing it entirely,
use [`uProxy()`](https://dreamrs.github.io/uPlot-r/reference/uProxy.md)
with:

- [`uSetData()`](https://dreamrs.github.io/uPlot-r/reference/uSetData.md):
  replace data,
- [`uSetSeries()`](https://dreamrs.github.io/uPlot-r/reference/proxy-series.md):
  show/hide or focus a series,
- [`uAddSeries()`](https://dreamrs.github.io/uPlot-r/reference/proxy-series.md)
  /
  [`uDelSeries()`](https://dreamrs.github.io/uPlot-r/reference/proxy-series.md):
  add or remove series,
- [`uSetScale()`](https://dreamrs.github.io/uPlot-r/reference/uSetScale.md):
  zoom to a range,
- [`uRedraw()`](https://dreamrs.github.io/uPlot-r/reference/uRedraw.md):
  redraw the chart,
- [`uCall()`](https://dreamrs.github.io/uPlot-r/reference/uCall.md):
  call any other [µPlot
  method](https://github.com/leeoniya/uPlot/tree/master/docs#api).

``` r

library(shiny)
library(uPlot)

ui <- fluidPage(
  selectInput("source", "Energy source:", choices = names(eco2mix)[3:11]),
  uPlotOutput("chart")
)

server <- function(input, output, session) {
  output$chart <- renderUPlot({
    uPlot(eco2mix[, c("datetime", "nuclear")])
  })
  observeEvent(input$source, {
    uProxy("chart") |>
      uSetData(eco2mix[, c("datetime", input$source)])
  }, ignoreInit = TRUE)
}

shinyApp(ui, server)
```

## Going further

- [`vignette("series-options")`](https://dreamrs.github.io/uPlot-r/articles/series-options.md):
  colors, points, fill, paths, bars, bands and several y-axes.
- [`vignette("time-formatting")`](https://dreamrs.github.io/uPlot-r/articles/time-formatting.md):
  format dates on axes and in legend, time zones.
- [`vignette("value-formatting")`](https://dreamrs.github.io/uPlot-r/articles/value-formatting.md):
  format numbers on axes, in legend and tooltips.
- [`vignette("zoom-options")`](https://dreamrs.github.io/uPlot-r/articles/zoom-options.md):
  zoom behavior, wheel zoom and range selector.
- [`vignette("synchronization")`](https://dreamrs.github.io/uPlot-r/articles/synchronization.md):
  synchronize cursor and zoom of several charts, in documents and Shiny.
- [Performance](https://dreamrs.github.io/uPlot-r/articles/performance.html):
  how data are sent to the browser and tips for large datasets.
- [µPlot
  documentation](https://github.com/leeoniya/uPlot/tree/master/docs) and
  [demos](https://leeoniya.github.io/uPlot/demos/index.html): all
  options can be used from R with
  [`uOptions()`](https://dreamrs.github.io/uPlot-r/reference/uOptions.md)
  and [`JS()`](https://dreamrs.github.io/uPlot-r/reference/JS.md).
