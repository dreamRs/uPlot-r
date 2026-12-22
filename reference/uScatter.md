# Create a scatter chart

Create a scatter chart

## Usage

``` r
uScatter(
  x,
  y,
  color = NULL,
  default_stroke = "black",
  label_x = NULL,
  label_y = NULL,
  options = list(),
  encoding = c("auto", "json", "gzip"),
  width = NULL,
  height = NULL,
  elementId = NULL
)
```

## Arguments

- x:

  Numeric vector to use on x-axis.

- y:

  Numeric vector to use on y-axis.

- color:

  A vector (same length as `x`) used to split points into several
  series, each one with its own color.

- default_stroke:

  Default stroke color to use if `color` is `NULL`.

- label_x, label_y:

  Labels for x and y axes.

- options:

  Options to generate the plot. If no series options are provided,
  series are colored using the palette defined with
  `options(uPlot.palette = c(...))` (a default palette is used
  otherwise).

- encoding:

  How data are sent to the browser: `"auto"` and `"json"` use JSON,
  `"gzip"` gzipped JSON (binary encoding is not available for scatter
  charts).

- width, height:

  A numeric input in pixels.

- elementId:

  Use an explicit element ID for the widget.

## Value

An `htmlwidget` object of class `"uPlot"`.

## Details

Scatter charts use uPlot "mode 2" (each series has its own x values), so
some features are not available:
[`uTooltip()`](https://dreamrs.github.io/uPlot-r/reference/uTooltip.md),
[`uRangeSelector()`](https://dreamrs.github.io/uPlot-r/reference/uRangeSelector.md)
and stacked series.

## Examples

``` r

library(uPlot)

uScatter(cars$speed, cars$dist)

{"x":{"config":{"data":[null,[[4,4,7,7,8,9,10,10,10,11,11,12,12,12,12,13,13,13,13,14,14,14,14,15,15,15,16,16,17,17,17,18,18,18,18,19,19,19,20,20,20,20,20,22,23,24,24,24,24,25],[2,10,4,22,16,10,18,26,34,17,28,14,20,24,28,26,34,34,46,26,36,60,80,20,26,54,32,40,32,40,50,42,56,76,84,36,46,68,32,48,52,56,64,66,54,70,92,93,120,85]]],"options":{"axes":[{"label":"cars$speed"},{"label":"cars$dist"}],"mode":2,"legend":{"show":false,"live":false},"scales":{"x":{"time":false},"y":[]},"series":[[],{"label":"cars$dist","stroke":"black","paths":"drawPoints"}],"bands":[]}},"encoding":"auto","stacked":false,"series_nms":null,"x_type":{"type":"numeric"},"x_time":null},"evals":["config.options.series.1.paths"],"jsHooks":[]}
```
