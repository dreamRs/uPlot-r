# uPlot 0.1.0

## Breaking changes

* R >= 4.1.0 is now required: {magrittr} is no longer a dependency and `%>%` is not re-exported anymore, use the native pipe `|>` (or load {magrittr} yourself).
* `uAxesX()`, `uAxesY()` and `uCursor()` now merge options with existing ones instead of replacing them.
* `uPlot()` with a `data.frame`: the x-axis is no longer a time scale if the first column is not a `Date` or a `POSIXct`. For numeric timestamps, use `uOptions(scales = list(x = list(time = TRUE)))`.
* Default series colors now come from a fixed palette instead of `grDevices::palette()`, the palette can be changed with `options(uPlot.palette = c(...))`. The x series has no stroke anymore.
* Lines width and dash in `uHook*()` functions are now expressed in CSS pixels.
* Arguments renamed in snake_case for consistency: `uSeries(serie)` -> `series`, `uSetSeries(seriesIdx)` and `uDelSeries(seriesIdx)` -> `series` (which now accepts a name or an index), `uAddSeries(seriesIdx)` -> `index`, `uSetScale(scaleKey)` -> `scale`, `uRedraw(rebuildPaths, recalcAxes)` -> `rebuild_paths`, `recalc_axes`.
* `uPlot()`: `stacked` is now an explicit argument, other arguments passed in `...` are ignored.
* `use_gzipped_json` argument has been removed from `uPlot()` and `uScatter()`, use `encoding = "gzip"` instead.
* `eco2mix` dataset now contains data from January 2025 to December 2026 (to reduce the size of the package), a complete version from 2012 is available in the GitHub repository (see `?eco2mix`).

## New features

* `uTooltip()` displays a tooltip shared between series, with values of all visible series at the cursor position.
* `uSync()` synchronizes the cursor, the zoom (whatever how it's changed: mouse selection, range selector, wheel, proxy) and optionally the series of several charts. `uTooltip()` gains a `synced` argument to display the tooltip on all synchronized charts.
* In Shiny, the range of the x-axis displayed is available with `input$<outputId>_range` (with the same class as the x values: `POSIXct`, `Date` or `numeric`), updated after each zoom.
* `uRangeSelector()` adds a slider below the chart to select the range displayed on the x-axis.
* `uCall()` to call any uPlot method with a proxy.
* `uAxesY()` gains a `scale` argument to create several y-axes.
* `uHookHLine()` and `uHookHRect()` gain a `scale` argument, `uHook*()` functions accept vectors to draw several lines or rectangles.
* `uScatter()`: `color` argument is now implemented.
* `uSetData()` accepts a list (with or without a proxy).
* `uScatter()` gains an `encoding` argument.
* Large data are now sent to the browser in a lossless binary format (new `encoding` argument in `uPlot()` and `uSetData()`, `"auto"` by default): for 1 million points, the chart is created about 10 times faster in R, the HTML page is 3 times lighter and is displayed 2 times faster.
* Y-axes width now adapts to the length of the labels (unless `size` is set), so large values are no longer truncated.
* New article about performance on the package website.
* New vignette `vignette("synchronization")`.
* New vignette `vignette("uPlot")` presenting the package, existing vignettes have been enriched (bands, several y-axes, time zones, numbers formatting, zoom).

## Bug fixes

* `uSetData()` correctly stores series names and keeps data compressed with gzip encoding.
* `uAddSeries()` works on `uPlot()` objects.
* Gzipped data: `NA` are serialized as `null` and values are no longer rounded.
* `stacked = TRUE` in `uPlot()` is correctly passed to the widget.
* Data with one row are serialized as arrays.
* Axes: setting only the x-axis no longer removes the y-axis.
* Charts keep their size when their container is hidden then displayed again (e.g. tabs in Shiny).
* `stacked = TRUE`: the y-axis always includes 0, series hidden with `show = FALSE` are not stacked at first display, and the x value is correctly formatted in the legend and in the tooltip.
* `stacked = TRUE`: values are formatted in the legend and in the tooltip (option `value` in `uSeries()` is no longer ignored), and `uTooltip(sort = )` uses the values of the series instead of cumulative ones.
* `uSetData()` with a proxy stacks the new data for charts created with `stacked = TRUE`.
* JS: fixed ResizeObserver leak when chart is re-rendered, proxy on an unknown output, tooltip and wheel zoom plugins.
* Updated uplot to 1.6.31.
