# Changelog

## uPlot v0.0.0.9600

### Breaking changes

- R \>= 4.1.0 is now required: {magrittr} is no longer a dependency and
  `%>%` is not re-exported anymore, use the native pipe `|>` (or load
  {magrittr} yourself).
- [`uAxesX()`](https://dreamrs.github.io/uPlot-r/reference/uAxesX.md),
  [`uAxesY()`](https://dreamrs.github.io/uPlot-r/reference/uAxesY.md)
  and
  [`uCursor()`](https://dreamrs.github.io/uPlot-r/reference/uCursor.md)
  now merge options with existing ones instead of replacing them.
- Default series colors now come from a fixed palette instead of
  [`grDevices::palette()`](https://rdrr.io/r/grDevices/palette.html),
  the palette can be changed with `options(uPlot.palette = c(...))`. The
  x series has no stroke anymore.
- Lines width and dash in `uHook*()` functions are now expressed in CSS
  pixels.
- `eco2mix` dataset now contains data from January 2025 to December 2026
  (to reduce the size of the package), a complete version from 2012 is
  available in the GitHub repository (see
  [`?eco2mix`](https://dreamrs.github.io/uPlot-r/reference/eco2mix.md)).

### New features

- [`uTooltip()`](https://dreamrs.github.io/uPlot-r/reference/uTooltip.md)
  displays a tooltip shared between series, with values of all visible
  series at the cursor position.
- [`uRangeSelector()`](https://dreamrs.github.io/uPlot-r/reference/uRangeSelector.md)
  adds a slider below the chart to select the range displayed on the
  x-axis.
- [`uCall()`](https://dreamrs.github.io/uPlot-r/reference/uCall.md) to
  call any uPlot method with a proxy.
- [`uAxesY()`](https://dreamrs.github.io/uPlot-r/reference/uAxesY.md)
  gains a `scale` argument to create several y-axes.
- [`uHookHLine()`](https://dreamrs.github.io/uPlot-r/reference/draw-lines-rectangles.md)
  and
  [`uHookHRect()`](https://dreamrs.github.io/uPlot-r/reference/draw-lines-rectangles.md)
  gain a `scale` argument, `uHook*()` functions accept vectors to draw
  several lines or rectangles.
- [`uScatter()`](https://dreamrs.github.io/uPlot-r/reference/uScatter.md):
  `color` argument is now implemented.
- [`uSetData()`](https://dreamrs.github.io/uPlot-r/reference/uSetData.md)
  accepts a list (with or without a proxy).
- Large data are now sent to the browser in a lossless binary format
  (new `encoding` argument in
  [`uPlot()`](https://dreamrs.github.io/uPlot-r/reference/uPlot.md) and
  [`uSetData()`](https://dreamrs.github.io/uPlot-r/reference/uSetData.md),
  `"auto"` by default): for 1 million points, the chart is created about
  10 times faster in R, the HTML page is 3 times lighter and is
  displayed 2 times faster. `use_gzipped_json = TRUE` is still available
  (same as `encoding = "gzip"`).
- Y-axes width now adapts to the length of the labels (unless `size` is
  set), so large values are no longer truncated.
- New article about performance on the package website.
- New vignette
  [`vignette("uPlot")`](https://dreamrs.github.io/uPlot-r/articles/uPlot.md)
  presenting the package, existing vignettes have been enriched (bands,
  several y-axes, time zones, numbers formatting, zoom).

### Bug fixes

- [`uSetData()`](https://dreamrs.github.io/uPlot-r/reference/uSetData.md)
  correctly stores series names and keeps data compressed when
  `use_gzipped_json = TRUE`.
- [`uAddSeries()`](https://dreamrs.github.io/uPlot-r/reference/proxy-series.md)
  works on
  [`uPlot()`](https://dreamrs.github.io/uPlot-r/reference/uPlot.md)
  objects.
- Gzipped data: `NA` are serialized as `null` and values are no longer
  rounded.
- `stacked = TRUE` in
  [`uPlot()`](https://dreamrs.github.io/uPlot-r/reference/uPlot.md) is
  correctly passed to the widget.
- Data with one row are serialized as arrays.
- Axes: setting only the x-axis no longer removes the y-axis.
- JS: fixed ResizeObserver leak when chart is re-rendered, proxy on an
  unknown output, tooltip and wheel zoom plugins.
- Updated uplot to 1.6.31.
