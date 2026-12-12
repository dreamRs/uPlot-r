# Series options

``` r

library(uPlot)
```

## Series Colors

To color a series, use `stroke` argument in
[`uSeries()`](https://dreamrs.github.io/uPlot-r/reference/uSeries.md):

``` r

uPlot(eco2mix[1:50, c("datetime", "wind", "hydraulic")]) |> 
  uSeries("wind", stroke = "#72cbb7") |> 
  uSeries("hydraulic", stroke = "#2672b0")
```

Or use
[`uColors()`](https://dreamrs.github.io/uPlot-r/reference/uColors.md):

``` r

uPlot(eco2mix[1:50, c("datetime", "wind", "hydraulic")]) |> 
  uColors(
    "wind" = "#72cbb7",
    "hydraulic" = "#2672b0"
  )
```

Default colors come from a palette, which can be changed globally with
the `uPlot.palette` option:

``` r

old <- options(uPlot.palette = c("#1b9e77", "#d95f02", "#7570b3"))
uPlot(eco2mix[1:50, c("datetime", "wind", "hydraulic", "solar")])
```

``` r

options(old)
```

## Label and visibility

Change the label displayed in the legend, and hide a series when the
chart is created (click on the legend to display it):

``` r

uPlot(eco2mix[1:50, c("datetime", "wind", "hydraulic")]) |> 
  uSeries("wind", label = "Wind production (MW)") |> 
  uSeries("hydraulic", label = "Hydraulic production (MW)", show = FALSE)
```

## Points

Hide points with:

``` r

uPlot(eco2mix[1:50, c("datetime", "hydraulic")]) |> 
  uSeries("hydraulic", points = list(show = FALSE))
```

Or customize them with:

``` r

uPlot(eco2mix[1:50, c("datetime", "hydraulic")]) |> 
  uSeries(
    series = "hydraulic",
    points = list(size = 15, fill = "red", stroke = "blue", width = 3)
  )
```

## Fill colors

Fill in the area underneath the series and customize the alpha value for
the filling:

``` r

uPlot(eco2mix[1:50, c("datetime", "hydraulic")]) |> 
  uSeries("hydraulic", stroke = "#2672b0", fill = "#2672b0", alpha = 0.5)
```

## Paths

Use `paths` argument to modify series appearance. Default is linear
path:

``` r

uPlot(eco2mix[1:50, c("datetime", "hydraulic")]) |> 
  uSeries("hydraulic", paths = JS("uPlot.paths.linear()"))
```

Draw a spline:

``` r

uPlot(eco2mix[1:50, c("datetime", "hydraulic")]) |> 
  uSeries("hydraulic", paths = JS("uPlot.paths.spline()"))
```

Use a function that return `null` to only draw points:

``` r

uPlot(eco2mix[1:50, c("datetime", "hydraulic")]) |> 
  uSeries("hydraulic", paths = JS("function() {return null;}"))
```

Stepped line with points before:

``` r

uPlot(eco2mix[1:50, c("datetime", "hydraulic")]) |> 
  uSeries("hydraulic", paths = JS("uPlot.paths.stepped({align: 1})"))
```

Stepped line with points after:

``` r

uPlot(eco2mix[1:50, c("datetime", "hydraulic")]) |> 
  uSeries("hydraulic", paths = JS("uPlot.paths.stepped({align: -1})"))
```

Draw bars:

``` r

uPlot(eco2mix[1:50, c("datetime", "hydraulic")]) |> 
  uSeries("hydraulic", paths = JS("uPlot.paths.bars()"))
```

Align bars after points and set bars size:

``` r

uPlot(eco2mix[1:50, c("datetime", "hydraulic")]) |> 
  uSeries("hydraulic", paths = JS("uPlot.paths.bars({align: 1, size: [1]})"))
```

Multiple options in the same time:

``` r

uPlot(eco2mix[1:50, c("datetime", "hydraulic")]) |> 
  uSeries(
    series = "hydraulic", 
    paths = JS("uPlot.paths.bars({align: 1, size: [1]})"),
    stroke = "#FFF", 
    fill = "#2672b0",
    points = list(show = FALSE)
  )
```

## Line stroke and width

Change the width of the line and use a stroke pattern:

``` r

uPlot(eco2mix[1:50, c("datetime", "hydraulic")]) |> 
  uSeries("hydraulic", dash = c(5, 5), width = 2)
```

## Bands

Fill the area between two series with
[`uBands()`](https://dreamrs.github.io/uPlot-r/reference/uBands.md),
first series is the lower one:

``` r

uPlot(temperatures) |> 
  uBands("low", "high", fill = "#8485854D") |> 
  uSeries("low", stroke = "#848585") |> 
  uSeries("high", stroke = "#848585")
```

## Several y-axes

Set a scale key on a series with
[`uSeries()`](https://dreamrs.github.io/uPlot-r/reference/uSeries.md),
and create the corresponding axis with
[`uAxesY()`](https://dreamrs.github.io/uPlot-r/reference/uAxesY.md):

``` r

uPlot(eco2mix[1:168, c("datetime", "consumption", "solar")]) |> 
  uSeries("consumption", stroke = "#2672b0") |> 
  uSeries("solar", stroke = "#d66b0d", scale = "y2") |> 
  uAxesY(label = "Consumption (MW)") |> 
  uAxesY(scale = "y2", side = 1, label = "Solar (MW)", grid = list(show = FALSE))
```

## Focus

Emphasize the series closest to the cursor, other series are faded:

``` r

uPlot(eco2mix[1:168, c("datetime", "nuclear", "gas", "wind", "hydraulic")]) |> 
  uOptions(focus = list(alpha = 0.3)) |> 
  uCursor(focus = list(prox = 30))
```
