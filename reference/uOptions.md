# Options for uPlot

Options for uPlot

## Usage

``` r
uOptions(uplot, ...)
```

## Arguments

- uplot:

  Chart created with
  [`uPlot()`](https://dreamrs.github.io/uPlot-r/reference/uPlot.md).

- ...:

  Options for the chart.

## Value

An `htmlwidget` object of class `"uPlot"`.

## Examples

``` r
uPlot(eco2mix[1:24, c(1, 2)]) |>
  uOptions(
    title = "Title for the chart"
  )

{"x":{"config":{"data":[[1735686000,1735689600,1735693200,1735696800,1735700400,1735704000,1735707600,1735711200,1735714800,1735718400,1735722000,1735725600,1735729200,1735732800,1735736400,1735740000,1735743600,1735747200,1735750800,1735754400,1735758000,1735761600,1735765200,1735768800],[65184,62493,61803,60417,58005,56503,56568,57383,57715,57880,58802,59750,61057,63200,60679,57924,56451,56641,60446,63078,63178,60916,59000,60741]],"options":{"series":[{"label":"datetime"},{"label":"consumption","stroke":"#4E79A7"}],"bands":[],"axes":[],"title":"Title for the chart"}},"encoding":"auto","stacked":false,"series_nms":["datetime","consumption"],"x_type":{"type":"POSIXct","tz":"UTC"},"x_time":null},"evals":[],"jsHooks":[]}
```
