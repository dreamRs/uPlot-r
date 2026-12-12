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

{"x":{"config":{"data":[[1325372400,1325376000,1325379600,1325383200,1325386800,1325390400,1325394000,1325397600,1325401200,1325404800,1325408400,1325412000,1325415600,1325419200,1325422800,1325426400,1325430000,1325433600,1325437200,1325440800,1325444400,1325448000,1325451600,1325455200],[58315,56231,55532,52496,49161,46656,45827,45580,45770,45730,47421,49114,50975,53651,51025,49148,48335,49256,54425,57333,57752,56054,53890,56577]],"options":{"series":[{"label":"datetime"},{"label":"consumption","stroke":"#4E79A7"}],"bands":[],"axes":[],"title":"Title for the chart"}},"use_gzipped_json":false,"encoding":"auto","stacked":false,"series_nms":["datetime","consumption"]},"evals":[],"jsHooks":[]}
```
