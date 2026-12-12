# Value formatting

``` r

library(uPlot)
```

Values displayed on axes and in the legend can be formatted with
JavaScript functions passed with
[`JS()`](https://dreamrs.github.io/uPlot-r/reference/JS.md):

- on axes, `values` option receives the chart and an array of values,
  and must return an array of labels,
- in legend, `value` option of a series receives the chart and a single
  value (`null` if missing), and must return a label.

`uPlot.fmtNum()` formats numbers with thousands separators, the
[`Intl.NumberFormat`](https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Global_Objects/Intl/NumberFormat)
JavaScript object provides more options (locale, units, currencies, …).

## On Y axis

``` r

uPlot(temperatures[, c(1, 2)]) |> 
  uAxesY(
    label = "Temperature in degree celsius",
    values = htmlwidgets::JS("function(u, vals) {return vals.map(v => v + '°C');}")
  )
```

With a locale and a unit (the width of the axis adapts to the labels,
use `size` to set it):

``` r

uPlot(eco2mix[1:168, c("datetime", "consumption")]) |> 
  uAxesY(
    values = JS(
      "function(u, vals) {
        const fmt = new Intl.NumberFormat('fr-FR');
        return vals.map(v => fmt.format(v) + ' MW');
      }"
    )
  )
```

Abbreviate large numbers (e.g. 60K):

``` r

uPlot(eco2mix[1:168, c("datetime", "consumption")]) |> 
  uAxesY(
    values = JS(
      "function(u, vals) {
        const fmt = new Intl.NumberFormat('en-US', {notation: 'compact'});
        return vals.map(v => fmt.format(v));
      }"
    )
  )
```

Format a secondary axis independently (see
[`uAxesY()`](https://dreamrs.github.io/uPlot-r/reference/uAxesY.md)
`scale` argument):

``` r

uPlot(temperatures[, c("date", "temperature", "average")]) |> 
  uSeries("average", scale = "y2") |> 
  uAxesY(values = JS("(u, vals) => vals.map(v => v + '°C')")) |> 
  uAxesY(
    scale = "y2",
    side = 1,
    values = JS("(u, vals) => vals.map(v => v.toFixed(1) + '°C')"),
    grid = list(show = FALSE)
  )
```

## In legend

``` r

uPlot(temperatures[, c(1, 2)]) |> 
  uSeries(
    series = "temperature",
    label = "Temperature 2022", 
    value = JS("function(u, v) {return v === null ? '--' : uPlot.fmtNum(v) + '°C';}")
  )
```

Format all series in the same way:

``` r

fmt_mw <- JS(
  "function(u, v) {
    return v === null ? '--' : new Intl.NumberFormat('fr-FR').format(v) + ' MW';
  }"
)
uPlot(eco2mix[1:168, c("datetime", "nuclear", "wind", "hydraulic")]) |> 
  uSeries("nuclear", value = fmt_mw) |> 
  uSeries("wind", value = fmt_mw) |> 
  uSeries("hydraulic", value = fmt_mw)
```

## In tooltip

[`uTooltip()`](https://dreamrs.github.io/uPlot-r/reference/uTooltip.md)
displays a tooltip with all visible series, values are formatted with
the same functions as in the legend:

``` r

fmt_mwh <- JS(
  "(u, v) => v == null ? '--' : new Intl.NumberFormat('fr-FR').format(v) + ' MWh'"
)
uPlot(eco2mix[1:168, c("datetime", "consumption", "nuclear", "gas", "wind")]) |> 
  uSeries("consumption", label = "Consumption", value = fmt_mwh) |> 
  uSeries("nuclear", label = "Nuclear", value = fmt_mwh) |> 
  uSeries("gas", label = "Gas", value = fmt_mwh) |> 
  uSeries("wind", label = "Wind", value = fmt_mwh) |> 
  uTooltip(date_format = "{DD}/{MM} at {HH}:{mm}", hide_legend = TRUE)
```

The tooltip can be styled with CSS, see
[`?uTooltip`](https://dreamrs.github.io/uPlot-r/reference/uTooltip.md)
for the classes to use.

To display only the series closest to the cursor, use the
`tooltipPlugin()`:

``` r

uPlot(temperatures[, c(1, 2)]) |> 
  uOptions(
    plugins = list(
      JS("tooltipPlugin()")
    )
  ) |> 
  uCursor(focus = list(prox = 100)) |> 
  uSeries(
    series = "temperature",
    label = "Temperature 2022", 
    value = JS("function(u, v) {return v === null ? '--' : uPlot.fmtNum(v) + '°C';}")
  )
```

The tooltip uses the `value` function of the series. The cursor `focus`
option is required: the tooltip is displayed for the series closest to
the cursor (within `prox` pixels).

`tooltipPlugin()` accepts the format of the date, the separator between
date and value, and the offset of the tooltip from the cursor (in
pixels):

``` r

uPlot(temperatures[, c(1, 2)]) |> 
  uOptions(
    plugins = list(
      JS("tooltipPlugin('{DD}/{MM}/{YYYY}', ' : ', 15, 15)")
    )
  ) |> 
  uCursor(focus = list(prox = 100))
```
